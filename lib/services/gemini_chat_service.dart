import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/backend_config.dart';

class GeminiResponse {
  final bool inDomain;
  final String intent;
  final List<Map<String, String>> detectedSymptoms;
  final String reply;
  final bool requiresDiagnosisConfirmation;

  GeminiResponse({
    required this.inDomain,
    required this.intent,
    required this.detectedSymptoms,
    required this.reply,
    this.requiresDiagnosisConfirmation = false,
  });

  factory GeminiResponse.fromJson(Map<String, dynamic> json) {
    var list = json['detectedSymptoms'] as List? ?? [];
    List<Map<String, String>> symptoms = [];
    for (var item in list) {
      if (item['code'] != null) {
        symptoms.add({
          'code': item['code'].toString(),
          'reason': item['reason']?.toString() ?? '',
        });
      }
    }

    final intentStr = json['intent']?.toString() ?? 'out_of_domain';
    final hasSymptoms = symptoms.isNotEmpty;
    final requiresDiag = json['requiresDiagnosisConfirmation'] == true || (intentStr == 'diagnosis' && hasSymptoms);

    return GeminiResponse(
      inDomain: json['inDomain'] ?? false,
      intent: intentStr,
      detectedSymptoms: symptoms,
      reply: json['reply'] ?? '',
      requiresDiagnosisConfirmation: requiresDiag,
    );
  }
}

class GeminiChatService {
  Future<GeminiResponse> sendMessage(
    String message, {
    List<Map<String, String>>? history,
  }) async {
    final endpointUrl = BackendConfig.buildUrl('/api/chat');
    debugPrint('[BACKEND CONFIG] baseUrl = ${BackendConfig.baseUrl}');
    debugPrint('[GEMINI CLIENT] URL = $endpointUrl');
    debugPrint('[GEMINI CLIENT] request started = ${DateTime.now().toIso8601String()}');
    if (history != null) {
      debugPrint('[CONVERSATION] history count = ${history.length}');
    }
    
    final stopwatch = Stopwatch()..start();
    
    try {
      final Map<String, dynamic> payload = {
        'message': message,
      };
      if (history != null && history.isNotEmpty) {
        payload['history'] = history;
      }

      // NEW TIMEOUT: 30 seconds to allow for cold start / slower AI inferences
      final response = await http.post(
        Uri.parse(endpointUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 30));

      stopwatch.stop();
      debugPrint('[GEMINI CLIENT] HTTP status = ${response.statusCode}');
      debugPrint('[GEMINI CLIENT] duration ms = ${stopwatch.elapsedMilliseconds}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          return GeminiResponse.fromJson(data);
        } catch (e) {
          debugPrint('[GEMINI CLIENT] exception type = PARSE_ERROR');
          debugPrint('[GEMINI CLIENT] exception message = $e');
          throw Exception('CLIENT_PARSE_ERROR');
        }
      } else {
        String errorType = 'HTTP_ERROR';
        String errorMessage = 'Status Code: ${response.statusCode}';
        
        try {
          final errData = jsonDecode(response.body);
          if (errData['error'] != null) {
            errorType = 'BACKEND_ERROR';
            errorMessage = errData['error'].toString();
          }
        } catch (_) {}
        
        debugPrint('[GEMINI CLIENT] exception type = $errorType');
        debugPrint('[GEMINI CLIENT] exception message = $errorMessage');
        throw Exception(errorType);
      }
    } on TimeoutException catch (e) {
      if (stopwatch.isRunning) stopwatch.stop();
      debugPrint('[GEMINI CLIENT] exception type = TIMEOUT');
      debugPrint('[GEMINI CLIENT] exception message = $e');
      debugPrint('[GEMINI CLIENT] duration ms = ${stopwatch.elapsedMilliseconds}');
      throw Exception('TIMEOUT');
    } on SocketException catch (e) {
      if (stopwatch.isRunning) stopwatch.stop();
      debugPrint('[GEMINI CLIENT] exception type = NETWORK_ERROR');
      debugPrint('[GEMINI CLIENT] exception message = $e');
      debugPrint('[GEMINI CLIENT] duration ms = ${stopwatch.elapsedMilliseconds}');
      throw Exception('NETWORK_ERROR');
    } catch (e) {
      if (stopwatch.isRunning) stopwatch.stop();
      if (e is Exception && (e.toString().contains('CLIENT_PARSE_ERROR') || e.toString().contains('HTTP_ERROR') || e.toString().contains('BACKEND_ERROR'))) {
        rethrow;
      }
      debugPrint('[GEMINI CLIENT] exception type = UNKNOWN_ERROR');
      debugPrint('[GEMINI CLIENT] exception message = $e');
      debugPrint('[GEMINI CLIENT] duration ms = ${stopwatch.elapsedMilliseconds}');
      throw Exception('UNKNOWN_ERROR');
    }
  }
}
