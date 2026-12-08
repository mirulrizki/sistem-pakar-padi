import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:app_pakar_padi/models/vision_models.dart';
import 'package:app_pakar_padi/services/vision_service.dart';

void main() {
  group('Vision Models Test', () {
    test('VisionSymptomCandidate parses valid JSON cleanly', () {
      final json = {'code': 'g01', 'reason': 'Bercak belah ketupat di daun'};
      final candidate = VisionSymptomCandidate.fromJson(json);

      expect(candidate.code, 'G01');
      expect(candidate.reason, 'Bercak belah ketupat di daun');
      expect(candidate.toJson(), {'code': 'G01', 'reason': 'Bercak belah ketupat di daun'});
    });

    test('VisionDiagnosisResponse parses complete valid response', () {
      final json = {
        'success': true,
        'isPlantValid': true,
        'qualityNote': 'Foto jelas dan fokus',
        'detectedSymptoms': [
          {'code': 'G01', 'reason': 'Bercak belah ketupat'},
          {'code': 'G09', 'reason': 'Bercak biji wijen'},
        ],
      };

      final res = VisionDiagnosisResponse.fromJson(json);
      expect(res.success, isTrue);
      expect(res.isPlantValid, isTrue);
      expect(res.qualityNote, 'Foto jelas dan fokus');
      expect(res.detectedSymptoms.length, 2);
      expect(res.detectedSymptoms[0].code, 'G01');
      expect(res.detectedSymptoms[1].code, 'G09');
    });

    test('VisionDiagnosisResponse handles invalid plant response cleanly', () {
      final json = {
        'success': true,
        'isPlantValid': false,
        'qualityNote': 'Bukan tanaman padi',
        'detectedSymptoms': [],
      };

      final res = VisionDiagnosisResponse.fromJson(json);
      expect(res.success, isTrue);
      expect(res.isPlantValid, isFalse);
      expect(res.detectedSymptoms, isEmpty);
    });

    test('VisionDiagnosisResponse handles empty or malformed detectedSymptoms gracefully', () {
      final json = {
        'success': true,
        'isPlantValid': true,
        'qualityNote': '',
        'detectedSymptoms': [
          {'code': '', 'reason': 'invalid'},
          null,
          'not a map',
        ],
      };

      final res = VisionDiagnosisResponse.fromJson(json);
      expect(res.success, isTrue);
      expect(res.detectedSymptoms, isEmpty);
    });
  });

  group('VisionService Test', () {
    final validTestJpegBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
    final sampleSymptoms = [
      {'code': 'G01', 'description': 'Bercak coklat di daun mirip belah ketupat.'},
      {'id': 'G04', 'description': 'Pinggiran daun menguning dan mengering.'},
      {'id': 'G09', 'description': 'Bercak coklat kecil bulat seperti biji wijen.'},
    ];

    test('buildSymptomCatalogJson extracts only code and description', () {
      final input = [
        {
          'id': 'G01',
          'description': 'Bercak coklat',
          'disease': 'Blas',
          'weight': 0.8,
        },
        {
          'code': 'G02',
          'description': 'Leher malai membusuk',
          'rules': ['R01'],
        },
      ];

      final jsonStr = VisionService.buildSymptomCatalogJson(input);
      final decoded = jsonDecode(jsonStr) as List;

      expect(decoded.length, 2);
      expect(decoded[0], {'code': 'G01', 'description': 'Bercak coklat'});
      expect(decoded[1], {'code': 'G02', 'description': 'Leher malai membusuk'});
      expect(decoded[0].containsKey('disease'), isFalse);
      expect(decoded[0].containsKey('weight'), isFalse);
    });

    test('diagnoseImage rejects empty symptom catalog', () async {
      final service = VisionService();
      expect(
        () => service.diagnoseImage(
          imageBytes: Uint8List.fromList([1, 2, 3]),
          symptoms: [],
        ),
        throwsA(isA<VisionValidationException>()),
      );
    });

    test('diagnoseImage rejects files exceeding 2 MB', () async {
      final service = VisionService();
      final oversizedBytes = Uint8List(2 * 1024 * 1024 + 10);

      expect(
        () => service.diagnoseImage(
          imageBytes: oversizedBytes,
          symptoms: sampleSymptoms,
        ),
        throwsA(isA<VisionValidationException>()),
      );
    });

    test('diagnoseImage handles successful HTTP 200 response with candidate symptoms', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/diagnose-image');

        final responsePayload = {
          'success': true,
          'isPlantValid': true,
          'qualityNote': 'Foto tajam dan jelas',
          'detectedSymptoms': [
            {'code': 'G01', 'reason': 'Bercak memanjang di daun'},
            {'code': 'G09', 'reason': 'Bercak kecil bulat merata'},
          ],
        };

        return http.Response(jsonEncode(responsePayload), 200, headers: {
          'content-type': 'application/json',
        });
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      final result = await service.diagnoseImage(
        imageBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        filename: 'leaf.jpg',
        symptoms: sampleSymptoms,
      );

      expect(result.success, isTrue);
      expect(result.isPlantValid, isTrue);
      expect(result.qualityNote, 'Foto tajam dan jelas');
      expect(result.detectedSymptoms.length, 2);
      expect(result.detectedSymptoms[0].code, 'G01');
      expect(result.detectedSymptoms[1].code, 'G09');
    });

    test('diagnoseImage handles HTTP 504 server timeout distinctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': {'code': 'AI_TIMEOUT', 'message': 'AI Vision request timed out'},
          }),
          504,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      expect(
        () => service.diagnoseImage(
          imageBytes: validTestJpegBytes,
          filename: 'leaf.jpg',
          symptoms: sampleSymptoms,
        ),
        throwsA(isA<VisionServerTimeoutException>()),
      );
    });

    test('diagnoseImage handles HTTP 413 payload too large', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'success': false, 'error': {'code': 'PAYLOAD_TOO_LARGE'}}),
          413,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      expect(
        () => service.diagnoseImage(
          imageBytes: validTestJpegBytes,
          filename: 'leaf.jpg',
          symptoms: sampleSymptoms,
        ),
        throwsA(isA<VisionValidationException>()),
      );
    });

    test('diagnoseImage handles HTTP 500 server config error gracefully', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': {
              'code': 'CONFIG_ERROR',
              'message': 'AI Vision service configuration error: BANDEL_VISION_MODEL is not configured',
            },
          }),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      expect(
        () => service.diagnoseImage(
          imageBytes: validTestJpegBytes,
          filename: 'leaf.jpg',
          symptoms: sampleSymptoms,
        ),
        throwsA(
          predicate<VisionServerException>(
            (e) => e.code == 'CONFIG_ERROR' && e.message.contains('BANDEL_VISION_MODEL'),
          ),
        ),
      );
    });

    test('diagnoseImage handles non-JSON malformed response from server', () async {
      final mockClient = MockClient((request) async {
        return http.Response('<html><body>502 Bad Gateway</body></html>', 502);
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      expect(
        () => service.diagnoseImage(
          imageBytes: validTestJpegBytes,
          filename: 'leaf.jpg',
          symptoms: sampleSymptoms,
        ),
        throwsA(isA<VisionServerException>()),
      );
    });

    test('resolveImageMimeType resolves valid .jpg and .jpeg (lowercase)', () {
      expect(VisionService.resolveImageMimeType(filename: 'photo.jpg'), 'image/jpeg');
      expect(VisionService.resolveImageMimeType(filename: 'photo.jpeg'), 'image/jpeg');
    });

    test('resolveImageMimeType resolves uppercase .JPG and .JPEG', () {
      expect(VisionService.resolveImageMimeType(filename: 'CAMERA_SHOT.JPG'), 'image/jpeg');
      expect(VisionService.resolveImageMimeType(filename: 'CAMERA_SHOT.JPEG'), 'image/jpeg');
    });

    test('resolveImageMimeType resolves PNG (.png and .PNG)', () {
      expect(VisionService.resolveImageMimeType(filename: 'diagram.png'), 'image/png');
      expect(VisionService.resolveImageMimeType(filename: 'DIAGRAM.PNG'), 'image/png');
    });

    test('resolveImageMimeType resolves WebP (.webp and .WEBP)', () {
      expect(VisionService.resolveImageMimeType(filename: 'image.webp'), 'image/webp');
      expect(VisionService.resolveImageMimeType(filename: 'IMAGE.WEBP'), 'image/webp');
    });

    test('resolveImageMimeType handles mimeType null + .jpg / .jpeg cleanly', () {
      expect(
        VisionService.resolveImageMimeType(declaredMimeType: null, filename: 'padi.jpg'),
        'image/jpeg',
      );
      expect(
        VisionService.resolveImageMimeType(declaredMimeType: null, filename: 'padi.jpeg'),
        'image/jpeg',
      );
    });

    test('resolveImageMimeType rejects unsupported .gif and .pdf', () {
      expect(VisionService.resolveImageMimeType(filename: 'anim.gif'), isNull);
      expect(VisionService.resolveImageMimeType(filename: 'document.pdf'), isNull);
    });

    test('resolveImageMimeType rejects unsupported random file without image magic bytes', () {
      final randomBytes = Uint8List.fromList([0x00, 0x11, 0x22, 0x33, 0x44]);
      expect(
        VisionService.resolveImageMimeType(
          filename: 'unknown_file',
          bytes: randomBytes,
        ),
        isNull,
      );
    });

    test('resolveImageMimeType detects JPEG magic bytes even with no extension', () {
      final jpegBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
      expect(
        VisionService.resolveImageMimeType(
          filename: 'temp_photo_no_ext',
          bytes: jpegBytes,
        ),
        'image/jpeg',
      );
    });

    test('resolveImageMimeType detects PNG magic bytes even with no extension', () {
      final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      expect(
        VisionService.resolveImageMimeType(
          filename: 'temp_photo_no_ext',
          bytes: pngBytes,
        ),
        'image/png',
      );
    });

    test('diagnoseImage rejects unsupported .gif with VisionValidationException', () async {
      final service = VisionService();
      expect(
        () => service.diagnoseImage(
          imageBytes: Uint8List.fromList([1, 2, 3]),
          filename: 'animation.gif',
          symptoms: sampleSymptoms,
        ),
        throwsA(
          predicate<VisionValidationException>(
            (e) => e.code == 'UNSUPPORTED_FORMAT' && e.message.contains('Format berkas tidak didukung'),
          ),
        ),
      );
    });

    test('diagnoseImage attaches explicit image/jpeg contentType in multipart request', () async {
      bool hasJpegContentType = false;

      final mockClient = MockClient((request) async {
        final bodyText = latin1.decode(request.bodyBytes).toLowerCase();
        hasJpegContentType = bodyText.contains('content-type: image/jpeg');

        return http.Response(
          jsonEncode({
            'success': true,
            'isPlantValid': true,
            'qualityNote': 'OK',
            'detectedSymptoms': [],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      // Simulates real device: mimeType is null, filename is uppercase .JPG
      await service.diagnoseImage(
        imageBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        filename: 'CAMERA_IMAGE.JPG',
        mimeType: null,
        symptoms: sampleSymptoms,
      );

      expect(hasJpegContentType, isTrue);
    });

    test('diagnoseImage attaches explicit image/png contentType in multipart request', () async {
      bool hasPngContentType = false;

      final mockClient = MockClient((request) async {
        final bodyText = latin1.decode(request.bodyBytes).toLowerCase();
        hasPngContentType = bodyText.contains('content-type: image/png');

        return http.Response(
          jsonEncode({
            'success': true,
            'isPlantValid': true,
            'qualityNote': 'OK',
            'detectedSymptoms': [],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      await service.diagnoseImage(
        imageBytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        filename: 'leaf_screenshot.PNG',
        symptoms: sampleSymptoms,
      );

      expect(hasPngContentType, isTrue);
    });

    test('diagnoseImage maps AI internal failure codes to friendly user-facing message', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': false,
            'error': {
              'code': 'AI_RESPONSE_TRUNCATED',
              'message': 'AI Vision response truncated before completion',
            },
          }),
          502,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
      );

      try {
        await service.diagnoseImage(
          imageBytes: validTestJpegBytes,
          filename: 'leaf.jpg',
          symptoms: sampleSymptoms,
        );
        fail('Should throw VisionServerException');
      } on VisionServerException catch (e) {
        expect(e.code, 'AI_RESPONSE_TRUNCATED');
        expect(e.message, 'Analisis foto belum berhasil. Silakan coba lagi.');
      }
    });

    test('diagnoseImage times out if response body stream hangs (full roundtrip timeout test)', () async {
      final streamController = StreamController<List<int>>();
      final mockClient = MockClient.streaming((request, bodyStream) async {
        // Headers are sent immediately, but stream body never completes or emits data
        return http.StreamedResponse(
          streamController.stream,
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
        timeout: const Duration(milliseconds: 50),
      );

      try {
        await service.diagnoseImage(
          imageBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00]),
          filename: 'test.jpg',
          symptoms: sampleSymptoms,
        );
        fail('Should have thrown VisionClientTimeoutException');
      } on VisionClientTimeoutException catch (e) {
        expect(e.message, contains('Waktu tunggu analisis foto habis'));
      } finally {
        await streamController.close();
      }
    });

    test('diagnoseImage succeeds when normal response body completes within timeout', () async {
      final mockClient = MockClient.streaming((request, bodyStream) async {
        final responseBytes = utf8.encode(jsonEncode({
          'success': true,
          'isPlantValid': true,
          'qualityNote': 'Foto jelas',
          'detectedSymptoms': [
            {'code': 'G01', 'reason': 'Bercak belah ketupat'},
          ],
        }));
        return http.StreamedResponse(
          Stream.value(responseBytes),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = VisionService(
        client: mockClient,
        customEndpoint: 'https://test-api.com/api/diagnose-image',
        timeout: const Duration(milliseconds: 500),
      );

      final result = await service.diagnoseImage(
        imageBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00]),
        filename: 'test.jpg',
        symptoms: sampleSymptoms,
      );

      expect(result.success, isTrue);
      expect(result.isPlantValid, isTrue);
      expect(result.detectedSymptoms.length, 1);
      expect(result.detectedSymptoms.first.code, 'G01');
    });
  });
}

