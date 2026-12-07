import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/models.dart';
import 'auth_service.dart';

class ReportService {
  static const String baseUrl = AuthService.baseUrl;

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 90),
  ));

  Options _auth(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  Future<ReportModel> createReport({
    required String title,
    required String description,
    required String categoryId,
    required String buildingId,
    required String token,
    String? locationDetail,
    String? location,
    String priority = 'normal',
    bool isAnonymous = false,
    String? transcribedVoiceText,
    List<String>? filePaths,
  }) async {
    final form = FormData.fromMap({
      'title': title,
      'descriptionText': description,
      'categoryId': categoryId,
      'buildingId': buildingId,
      'priority': priority,
      'isAnonymous': isAnonymous.toString(),
      if (locationDetail != null && locationDetail.isNotEmpty)
        'locationDetail': locationDetail,
      if (location != null && location.isNotEmpty) 'location': location,
      if (transcribedVoiceText != null && transcribedVoiceText.isNotEmpty)
        'transcribedVoiceText': transcribedVoiceText,
    });

    if (filePaths != null) {
      for (final path in filePaths) {
        form.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(path, filename: path.split('/').last),
        ));
      }
    }

    try {
      final res = await _dio.post(
        '/api/v1/reports/',
        data: form,
        options: Options(
          contentType: 'multipart/form-data',
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return ReportModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<List<ReportModel>> getMyReports(String token, {bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    const cacheKey = 'cached_my_reports';
    if (!forceRefresh) {
      final cached = prefs.getString(cacheKey);
      if (cached != null) {
        try {
          return (jsonDecode(cached) as List)
              .map((j) => ReportModel.fromJson(j as Map<String, dynamic>))
              .toList();
        } catch (_) {}
      }
    }
    try {
      final res = await _dio.get('/api/v1/reports/me', options: _auth(token));
      final list = (res.data as List)
          .map((j) => ReportModel.fromJson(j as Map<String, dynamic>))
          .toList();
      await prefs.setString(cacheKey, jsonEncode(res.data));
      return list;
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<ReportModel> getReportById(String token, String reportId) async {
    try {
      final res = await _dio.get('/api/v1/reports/$reportId', options: _auth(token));
      return ReportModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<ReportModel> updateReport({
    required String reportId,
    required String token,
    String? title,
    String? description,
    String? locationDetail,
    String? buildingId,
  }) async {
    try {
      final res = await _dio.put(
        '/api/v1/reports/$reportId',
        data: {
          if (title != null) 'title': title,
          if (description != null) 'descriptionText': description,
          if (locationDetail != null) 'locationDetail': locationDetail,
          if (buildingId != null) 'buildingId': buildingId,
        },
        options: _auth(token),
      );
      return ReportModel.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<void> deleteReport(String token, String reportId) async {
    await _dio.delete('/api/v1/reports/$reportId', options: _auth(token));
  }

  Future<List<StatusHistoryModel>> getHistory(String token, String reportId) async {
    final res = await _dio.get('/api/v1/reports/$reportId/history', options: _auth(token));
    return (res.data as List)
        .map((j) => StatusHistoryModel.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getMessages(String token, String reportId) async {
    final res = await _dio.get('/api/v1/reports/$reportId/messages', options: _auth(token));
    return (res.data as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> sendMessage(
      String token, String reportId, String text) async {
    final res = await _dio.post(
      '/api/v1/reports/$reportId/messages',
      data: {'messageText': text},
      options: _auth(token),
    );
    return res.data as Map<String, dynamic>;
  }

  Future<String> transcribeVoice(String token, String filePath) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: filePath.split('/').last),
    });
    final res = await _dio.post(
      '/api/v1/voice/transcribe',
      data: form,
      options: Options(
        contentType: 'multipart/form-data',
        headers: {'Authorization': 'Bearer $token'},
      ),
    );
    return (res.data['text'] ?? '') as String;
  }

  String _message(DioException e) {
    final detail = e.response?.data is Map ? e.response!.data['detail'] : null;
    if (detail is String) return detail;
    if (detail is Map) return (detail['message'] ?? 'خطأ').toString();
    return 'تعذر الاتصال بالسيرفر';
  }
}
