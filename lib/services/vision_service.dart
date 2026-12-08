import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../config/backend_config.dart';
import '../models/vision_models.dart';

/// Base class for all Vision Service domain exceptions
abstract class VisionException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  const VisionException(this.message, {this.code, this.statusCode});

  @override
  String toString() => message;
}

/// Client-side validation failure (e.g. file missing, > 2 MB, invalid catalog)
class VisionValidationException extends VisionException {
  const VisionValidationException(super.message, {super.code = 'CLIENT_VALIDATION_ERROR'});
}

/// Network connectivity failure (no internet, socket closed)
class VisionNetworkException extends VisionException {
  const VisionNetworkException(super.message, {super.code = 'NETWORK_ERROR'});
}

/// Client-side HTTP timeout (~30s elapsed before response)
class VisionClientTimeoutException extends VisionException {
  const VisionClientTimeoutException(super.message, {super.code = 'CLIENT_TIMEOUT'});
}

/// Server-side processing timeout (Backend returned HTTP 504 ~15s)
class VisionServerTimeoutException extends VisionException {
  const VisionServerTimeoutException(super.message, {super.code = 'SERVER_TIMEOUT', super.statusCode = 504});
}

/// Response parsing failure (non-JSON or malformed payload)
class VisionParseException extends VisionException {
  const VisionParseException(super.message, {super.code = 'PARSE_ERROR'});
}

/// Server-side error (HTTP 500, 502, 503, configuration error, or service unavailable)
class VisionServerException extends VisionException {
  const VisionServerException(super.message, {super.code = 'SERVER_ERROR', super.statusCode});
}

/// Production Service for Visual Symptom Extraction via POST /api/diagnose-image
class VisionService {
  final http.Client? _client;
  final String? _customEndpoint;
  final Duration? _timeout;

  VisionService({
    http.Client? client,
    String? customEndpoint,
    Duration? timeout,
  })  : _client = client,
        _customEndpoint = customEndpoint,
        _timeout = timeout;

  String get endpointUrl => _customEndpoint ?? BackendConfig.buildUrl('/api/diagnose-image');

  static const int maxFileSizeBytes = 2 * 1024 * 1024; // 2 MB
  static const Duration defaultClientTimeout = Duration(seconds: 40);
  Duration get clientTimeout => _timeout ?? defaultClientTimeout;

  /// Resolves the canonical MIME type ('image/jpeg', 'image/png', 'image/webp')
  /// from declared MIME type, file name, file path, and magic bytes.
  /// Returns null if the format is explicitly unsupported or unrecognizable.
  static String? resolveImageMimeType({
    String? declaredMimeType,
    String? filename,
    String? filePath,
    Uint8List? bytes,
  }) {
    // 1. Check declared mimeType if provided
    if (declaredMimeType != null && declaredMimeType.trim().isNotEmpty) {
      final clean = declaredMimeType.trim().toLowerCase();
      if (clean == 'image/jpeg' || clean == 'image/jpg') return 'image/jpeg';
      if (clean == 'image/png') return 'image/png';
      if (clean == 'image/webp') return 'image/webp';
      // If declared MIME is an explicit unsupported type (e.g. image/gif, application/pdf, text/plain)
      if (clean.contains('/') && !clean.contains('octet-stream')) {
        return null;
      }
    }

    // 2. Check filename or filePath extension (case-insensitive)
    final candidateName = (filename != null && filename.isNotEmpty)
        ? filename
        : (filePath ?? '');
    if (candidateName.isNotEmpty) {
      final lower = candidateName.toLowerCase();
      if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
      if (lower.endsWith('.png')) return 'image/png';
      if (lower.endsWith('.webp')) return 'image/webp';

      // Explicitly reject known unsupported media extensions
      if (lower.endsWith('.gif') ||
          lower.endsWith('.bmp') ||
          lower.endsWith('.heic') ||
          lower.endsWith('.svg') ||
          lower.endsWith('.pdf') ||
          lower.endsWith('.txt')) {
        return null;
      }
    }

    // 3. Fallback: inspect binary magic-bytes
    if (bytes != null && bytes.length >= 3) {
      // JPEG: FF D8 FF
      if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
        return 'image/jpeg';
      }
      // PNG: 89 50 4E 47 0D 0A 1A 0A
      if (bytes.length >= 8 &&
          bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47 &&
          bytes[4] == 0x0D &&
          bytes[5] == 0x0A &&
          bytes[6] == 0x1A &&
          bytes[7] == 0x0A) {
        return 'image/png';
      }
      // WebP: RIFF .... WEBP
      if (bytes.length >= 12 &&
          bytes[0] == 0x52 && // R
          bytes[1] == 0x49 && // I
          bytes[2] == 0x46 && // F
          bytes[3] == 0x46 && // F
          bytes[8] == 0x57 && // W
          bytes[9] == 0x45 && // E
          bytes[10] == 0x42 && // B
          bytes[11] == 0x50) { // P
        return 'image/webp';
      }
    }

    return null;
  }

  /// Serializes symptom catalog to JSON string containing only 'code' and 'description'.
  /// Strictly drops diseases, rules, weights, and medicines.
  static String buildSymptomCatalogJson(List<dynamic> symptoms) {
    final catalogList = symptoms.map((s) {
      String code = '';
      String description = '';

      if (s is Map) {
        code = s['code']?.toString().trim().toUpperCase() ??
            s['id']?.toString().trim().toUpperCase() ??
            '';
        description = s['description']?.toString().trim() ?? '';
      } else {
        // Model object with .id / .code and .description
        try {
          code = (s.id as String?)?.trim().toUpperCase() ?? '';
        } catch (_) {
          try {
            code = (s.code as String?)?.trim().toUpperCase() ?? '';
          } catch (_) {}
        }
        try {
          description = (s.description as String?)?.trim() ?? '';
        } catch (_) {}
      }

      return {
        'code': code,
        'description': description,
      };
    }).where((item) => item['code']!.isNotEmpty).toList();

    return jsonEncode(catalogList);
  }

  /// Sends the plant image and symptom catalog to POST /api/diagnose-image
  Future<VisionDiagnosisResponse> diagnoseImage({
    File? imageFile,
    Uint8List? imageBytes,
    String filename = 'plant_image.jpg',
    String? mimeType,
    required List<dynamic> symptoms,
    Duration? timeout,
  }) async {
    final catalogJson = buildSymptomCatalogJson(symptoms);
    if (catalogJson == '[]') {
      throw const VisionValidationException(
        'Katalog gejala tidak boleh kosong.',
        code: 'EMPTY_CATALOG',
      );
    }

    Uint8List finalBytes;
    String finalFilename = filename.isNotEmpty ? filename : 'plant_image.jpg';

    if (imageFile != null) {
      if (!await imageFile.exists()) {
        throw const VisionValidationException(
          'Berkas gambar tidak ditemukan di penyimpanan.',
          code: 'FILE_NOT_FOUND',
        );
      }
      try {
        finalBytes = await imageFile.readAsBytes();
      } catch (e) {
        throw VisionValidationException(
          'Gagal membaca berkas gambar: $e',
          code: 'FILE_READ_ERROR',
        );
      }
      final pathParts = imageFile.path.split(Platform.pathSeparator);
      if (pathParts.isNotEmpty && pathParts.last.isNotEmpty) {
        finalFilename = pathParts.last;
      }
    } else if (imageBytes != null) {
      finalBytes = imageBytes;
    } else {
      throw const VisionValidationException(
        'Gambar tanaman wajib disediakan.',
        code: 'MISSING_IMAGE',
      );
    }

    // Client-side file size validation (max 2 MB)
    if (finalBytes.length > maxFileSizeBytes) {
      final mb = (finalBytes.length / (1024 * 1024)).toStringAsFixed(1);
      throw VisionValidationException(
        'Ukuran foto ($mb MB) melebihi batas maksimal 2 MB. Silakan pilih foto dengan resolusi lebih optimal.',
        code: 'FILE_TOO_LARGE',
      );
    }

    if (finalBytes.isEmpty) {
      throw const VisionValidationException(
        'Data gambar kosong (0 bytes).',
        code: 'EMPTY_IMAGE',
      );
    }

    // Format & MIME validation
    final resolvedMime = resolveImageMimeType(
      declaredMimeType: mimeType,
      filename: finalFilename,
      filePath: imageFile?.path,
      bytes: finalBytes,
    );

    if (resolvedMime == null) {
      throw const VisionValidationException(
        'Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.',
        code: 'UNSUPPORTED_FORMAT',
      );
    }

    // Additional magic-bytes security sanity check
    if (resolvedMime == 'image/jpeg') {
      final isRealJpeg = finalBytes.length >= 3 &&
          finalBytes[0] == 0xFF &&
          finalBytes[1] == 0xD8 &&
          finalBytes[2] == 0xFF;
      if (!isRealJpeg) {
        throw const VisionValidationException(
          'Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.',
          code: 'INVALID_IMAGE_SIGNATURE',
        );
      }
    } else if (resolvedMime == 'image/png') {
      final isRealPng = finalBytes.length >= 8 &&
          finalBytes[0] == 0x89 &&
          finalBytes[1] == 0x50 &&
          finalBytes[2] == 0x4E &&
          finalBytes[3] == 0x47;
      if (!isRealPng) {
        throw const VisionValidationException(
          'Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.',
          code: 'INVALID_IMAGE_SIGNATURE',
        );
      }
    } else if (resolvedMime == 'image/webp') {
      final isRealWebp = finalBytes.length >= 12 &&
          finalBytes[0] == 0x52 && // 'R'
          finalBytes[1] == 0x49 && // 'I'
          finalBytes[2] == 0x46 && // 'F'
          finalBytes[3] == 0x46 && // 'F'
          finalBytes[8] == 0x57 && // 'W'
          finalBytes[9] == 0x45 && // 'E'
          finalBytes[10] == 0x42 && // 'B'
          finalBytes[11] == 0x50; // 'P'
      if (!isRealWebp) {
        throw const VisionValidationException(
          'Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.',
          code: 'INVALID_IMAGE_SIGNATURE',
        );
      }
    }

    // Normalize filename extension if missing or non-matching
    final lowerName = finalFilename.toLowerCase();
    if (!lowerName.endsWith('.jpg') &&
        !lowerName.endsWith('.jpeg') &&
        !lowerName.endsWith('.png') &&
        !lowerName.endsWith('.webp')) {
      if (resolvedMime == 'image/jpeg') {
        finalFilename = '$finalFilename.jpg';
      } else if (resolvedMime == 'image/png') {
        finalFilename = '$finalFilename.png';
      } else if (resolvedMime == 'image/webp') {
        finalFilename = '$finalFilename.webp';
      }
    }

    final client = _client ?? http.Client();
    final shouldCloseClient = _client == null;
    final effectiveTimeout = timeout ?? clientTimeout;

    try {
      final request = http.MultipartRequest('POST', Uri.parse(endpointUrl));

      request.fields['symptomCatalog'] = catalogJson;
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          finalBytes,
          filename: finalFilename,
          contentType: MediaType.parse(resolvedMime),
        ),
      );

      debugPrint(
        '[VISION CLIENT] POST $endpointUrl (file: "$finalFilename", mime: "$resolvedMime", size: ${finalBytes.length} bytes, catalog: ${symptoms.length})',
      );

      final response = await (() async {
        final streamedResponse = await client.send(request);
        return await http.Response.fromStream(streamedResponse);
      })().timeout(effectiveTimeout);

      debugPrint('[VISION CLIENT] HTTP ${response.statusCode} (${response.body.length} bytes)');

      return _handleResponse(response);
    } on TimeoutException {
      throw VisionClientTimeoutException(
        'Waktu tunggu analisis foto habis (${effectiveTimeout.inSeconds} detik). Silakan periksa koneksi internet Anda dan coba lagi.',
      );
    } on SocketException catch (e) {
      throw VisionNetworkException(
        'Gagal terhubung ke server. Periksa jaringan internet Anda: ${e.message}',
      );
    } on VisionException {
      rethrow;
    } catch (e) {
      final str = e.toString();
      if (str.contains('SocketException') || str.contains('Failed host lookup')) {
        throw const VisionNetworkException(
          'Koneksi internet terputus. Pastikan perangkat Anda terhubung ke internet.',
        );
      }
      throw VisionServerException(
        'Terjadi kendala saat menganalisis foto: $e',
      );
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  VisionDiagnosisResponse _handleResponse(http.Response response) {
    final status = response.statusCode;
    final body = response.body;

    Map<String, dynamic>? jsonBody;
    try {
      if (body.trim().isNotEmpty) {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          jsonBody = decoded;
        } else if (decoded is Map) {
          jsonBody = Map<String, dynamic>.from(decoded);
        }
      }
    } catch (_) {
      // Body is not JSON
    }

    if (status == 200) {
      if (jsonBody == null) {
        throw const VisionParseException(
          'Server mengembalikan format respons yang tidak valid.',
        );
      }
      if (jsonBody['success'] != true) {
        final errMsg = jsonBody['error']?['message']?.toString() ??
            'Gagal mengekstrak gejala tanaman dari foto.';
        final errCode = jsonBody['error']?['code']?.toString() ?? 'SERVER_ERROR';
        throw VisionServerException(errMsg, code: errCode, statusCode: 200);
      }
      return VisionDiagnosisResponse.fromJson(jsonBody);
    }

    if (status == 504) {
      final msg = jsonBody?['error']?['message']?.toString() ??
          'Layanan AI melebihi batas waktu pemrosesan server (15 detik). Silakan coba beberapa saat lagi.';
      throw VisionServerTimeoutException(msg);
    }

    if (status == 413) {
      throw const VisionValidationException(
        'Ukuran foto terlalu besar untuk diproses server (Maksimal 2 MB).',
        code: 'PAYLOAD_TOO_LARGE',
      );
    }

    if (status == 415) {
      throw const VisionValidationException(
        'Format berkas tidak didukung. Harap gunakan format gambar JPG, PNG, atau WebP.',
        code: 'UNSUPPORTED_MEDIA_TYPE',
      );
    }

    if (status == 400) {
      final msg = jsonBody?['error']?['message']?.toString() ??
          'Permintaan analisis foto tidak valid.';
      final errCode = jsonBody?['error']?['code']?.toString() ?? 'BAD_REQUEST';
      throw VisionValidationException(msg, code: errCode);
    }

    // Status 500, 502, 503, or others
    final serverCode = jsonBody?['error']?['code']?.toString() ?? 'SERVER_ERROR';
    String serverMsg = jsonBody?['error']?['message']?.toString() ??
        'Layanan AI Vision sedang sibuk atau mengalami gangguan sementara (HTTP $status).';

    if (serverCode == 'AI_RESPONSE_TRUNCATED' ||
        serverCode == 'AI_EMPTY_RESPONSE' ||
        serverCode == 'AI_RESPONSE_INVALID' ||
        serverCode == 'AI_RESPONSE_INVALID_SCHEMA') {
      serverMsg = 'Analisis foto belum berhasil. Silakan coba lagi.';
    }

    throw VisionServerException(serverMsg, code: serverCode, statusCode: status);
  }
}
