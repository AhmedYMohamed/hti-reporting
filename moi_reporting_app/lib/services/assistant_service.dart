import 'package:dio/dio.dart';

import 'report_service.dart';

/// Ù…Ø³Ø§Ø¹Ø¯ Ù„Ø§Ø¦Ø­Ø© Ø§Ù„Ù…Ø¹Ù‡Ø¯ â€” POST /api/v1/assistant/chat
/// Ø§Ù„Ø·Ù„Ø¨: {"query": "..."} ÙˆØ§Ù„Ø±Ø¯: {"answer": "...", "sources": [...]}
class ChatbotService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ReportService.baseUrl,
    connectTimeout: const Duration(seconds: 45),
    receiveTimeout: const Duration(seconds: 45),
  ));

  Future<String> sendQuery({
    required String query,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/assistant/chat',
        data: {'query': query},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data;
      if (data is Map && data['answer'] != null) {
        return data['answer'].toString();
      }
      return 'Ù„Ù… ÙŠØªÙ… Ø¥Ø±Ø¬Ø§Ø¹ Ø¥Ø¬Ø§Ø¨Ø©.';
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map) {
        final detail = data['detail'] ?? data['message'] ?? e.message;
        throw Exception('$detail');
      }
      throw Exception('ØªØ¹Ø°Ø± Ø§Ù„Ø§ØªØµØ§Ù„ Ø¨Ø§Ù„Ø®Ø§Ø¯Ù…: ${e.message}');
    } catch (e) {
      throw Exception('Ø®Ø·Ø£ ØºÙŠØ± Ù…ØªÙˆÙ‚Ø¹: $e');
    }
  }
}