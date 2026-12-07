import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// Ø¥Ù†Ø´Ø§Ø¡ Ø¨Ù„Ø§Øº Ø¬Ø¯ÙŠØ¯ (multipart) â€” Ø§Ù„Ø¨Ø§Ùƒ Ø¥Ù†Ø¯ ÙŠØ·Ù„Ø¨ buildingId Ø¥Ø¬Ø¨Ø§Ø±ÙŠØ§Ù‹ØŒ
  /// ÙˆØ§Ù„Ù…Ù„ÙØ§Øª ØªÙØ±Ø³Ù„ ÙÙŠ Ø§Ù„Ø­Ù‚Ù„ files (Ø­Ø¯ Ø£Ù‚ØµÙ‰ 5).
  Future<ReportModel> createReport({
    required String title,
    required String description,
    required String buildingId,
    required String token,
    String? categoryId,
    String? locationDetail,
    String? location,
    String priority = 'normal',
    bool isAnonymous = false,
    String? transcribedVoiceText,
    List<String>? filePaths,
    List<List<int>>? fileBytesList,
    List<String>? fileNamesList,
  }) async {
    final form = FormData();
    form.fields.add(MapEntry('title', title));
    form.fields.add(MapEntry('descriptionText', description));
    form.fields.add(MapEntry('buildingId', buildingId));
    form.fields.add(MapEntry('priority', priority));
    form.fields.add(MapEntry('isAnonymous', isAnonymous.toString()));
    if (categoryId != null && categoryId.isNotEmpty) {
      form.fields.add(MapEntry('categoryId', categoryId));
    }
    if (locationDetail != null && locationDetail.isNotEmpty) {
      form.fields.add(MapEntry('locationDetail', locationDetail));
    }
    if (location != null && location.isNotEmpty) {
      form.fields.add(MapEntry('location', location));
    }
    if (transcribedVoiceText != null && transcribedVoiceText.isNotEmpty) {
      form.fields.add(MapEntry('transcribedVoiceText', transcribedVoiceText));
    }

    if (filePaths != null) {
      for (final path in filePaths) {
        form.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(path, filename: path.split('/').last),
        ));
      }
    }

    if (fileBytesList != null) {
      for (var i = 0; i < fileBytesList.length; i++) {
        final name = (fileNamesList != null && i < fileNamesList.length)
            ? fileNamesList[i]
            : 'attachment_$i';
        form.files.add(MapEntry(
          'files',
          MultipartFile.fromBytes(fileBytesList[i], filename: name),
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
      return ReportModel.fromJson(Map<String, dynamic>.from(res.data as Map));
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  /// Ø¨Ù„Ø§ØºØ§Øª Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ø§Ù„Ø­Ø§Ù„ÙŠ â€” GET /api/v1/reports/me Ù…Ø¹ ÙƒØ§Ø´ Ù…Ø­Ù„ÙŠ.
  Future<List<ReportModel>> getMyReports(String token,
      {bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    const cacheKey = 'cached_my_reports';
    if (!forceRefresh) {
      final cached = prefs.getString(cacheKey);
      if (cached != null) {
        try {
          return (jsonDecode(cached) as List)
              .map((j) => ReportModel.fromJson(Map<String, dynamic>.from(j as Map)))
              .toList();
        } catch (_) {}
      }
    }
    try {
      final res =
          await _dio.get('/api/v1/reports/me', options: _auth(token));
      final list = (res.data as List)
          .map((j) => ReportModel.fromJson(Map<String, dynamic>.from(j as Map)))
          .toList();
      await prefs.setString(cacheKey, jsonEncode(res.data));
      return list;
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  /// Ø§Ø³Ù… Ù‚Ø¯ÙŠÙ… ÙƒØ§Ù† Ù…Ø³ØªØ®Ø¯Ù…Ø§Ù‹ ÙÙŠ Ø§Ù„Ø´Ø§Ø´Ø§Øª Ù‚Ø¨Ù„ Ø§Ù„ØªØ­ÙˆÙŠÙ„.
  Future<List<ReportModel>> getUserReports(String token, String userId,
          {bool forceRefresh = false}) =>
      getMyReports(token, forceRefresh: forceRefresh);

  Future<ReportModel> getReportById(String token, String reportId) async {
    try {
      final res = await _dio.get('/api/v1/reports/$reportId', options: _auth(token));
      return ReportModel.fromJson(Map<String, dynamic>.from(res.data as Map));
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<ReportModel> updateReport({
    required String reportId,
    required String token,
    String? title,
    String? description,
    String? categoryId,
    String? buildingId,
    String? locationDetail,
    String? location,
    String? priority,
  }) async {
    try {
      final res = await _dio.put(
        '/api/v1/reports/$reportId',
        data: {
          if (title != null) 'title': title,
          if (description != null) 'descriptionText': description,
          if (categoryId != null && categoryId.isNotEmpty) 'categoryId': categoryId,
          if (buildingId != null && buildingId.isNotEmpty) 'buildingId': buildingId,
          if (locationDetail != null) 'locationDetail': locationDetail,
          if (location != null) 'location': location,
          if (priority != null) 'priority': priority,
        },
        options: _auth(token),
      );
      return ReportModel.fromJson(Map<String, dynamic>.from(res.data as Map));
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<void> deleteReport(String token, String reportId) async {
    await _dio.delete('/api/v1/reports/$reportId', options: _auth(token));
  }

  Future<List<StatusHistoryModel>> getHistory(
      String token, String reportId) async {
    final res = await _dio.get('/api/v1/reports/$reportId/history',
        options: _auth(token));
    return (res.data as List)
        .map((j) => StatusHistoryModel.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
  }

  Future<List<ReportMessageModel>> getMessages(
      String token, String reportId) async {
    final res = await _dio.get('/api/v1/reports/$reportId/messages',
        options: _auth(token));
    return (res.data as List)
        .map((j) =>
            ReportMessageModel.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
  }

  Future<ReportMessageModel> sendMessage(
      String token, String reportId, String text) async {
    final res = await _dio.post(
      '/api/v1/reports/$reportId/messages',
      data: {'messageText': text},
      options: _auth(token),
    );
    return ReportMessageModel.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  /// ØªØ­ÙˆÙŠÙ„ Ø§Ù„ØµÙˆØª Ø¥Ù„Ù‰ Ù†Øµ â€” POST /api/v1/voice/transcribe (Ø§Ù„Ø­Ù‚Ù„ file).
  Future<String> transcribeVoice(String token, List<int> bytes,
      {String filename = 'voice_recording.m4a'}) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: filename),
    });
    final res = await _dio.post(
      '/api/v1/voice/transcribe',
      data: form,
      options: Options(
        contentType: 'multipart/form-data',
        headers: {'Authorization': 'Bearer $token'},
      ),
    );
    final data = res.data;
    if (data is Map) return (data['text'] ?? '').toString();
    return '';
  }

  String _message(DioException e) {
    final detail = e.response?.data is Map ? e.response!.data['detail'] : null;
    if (detail is String) return detail;
    if (detail is Map) return (detail['message'] ?? 'Ø®Ø·Ø£').toString();
    return 'ØªØ¹Ø°Ø± Ø§Ù„Ø§ØªØµØ§Ù„ Ø¨Ø§Ù„Ø³ÙŠØ±ÙØ±';
  }
}