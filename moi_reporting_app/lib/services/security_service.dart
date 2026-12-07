import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Ø®Ø¯Ù…Ø© Ø´Ø§Ø´Ø§Øª Ø§Ù„Ø£Ù…Ù† ÙˆØ§Ù„Ø¥Ø¯Ø§Ø±Ø©.
///
/// Ø§Ø³Ù… Ø§Ù„ÙƒÙ„Ø§Ø³ [OfficerService] Ù…Ø­ÙÙˆØ¸ ÙƒÙ…Ø§ Ù‡Ùˆ Ù„Ø£Ù† Ø«Ù„Ø§Ø« Ø´Ø§Ø´Ø§Øª (security_console,
/// security_map, security_report_details) ØªÙ†Ø´Ø¦Ù‡ Ø¨Ø§Ù„Ø§Ø³Ù… Ø¯Ù‡Ø› ØªØºÙŠÙŠØ± Ø§Ù„Ø§Ø³Ù… ÙŠØ­ØªØ§Ø¬
/// ØªØ¹Ø¯ÙŠÙ„Ù‡Ù… ÙƒÙ„Ù‡Ù… Ù…Ø±Ø© ÙˆØ§Ø­Ø¯Ø©.
class OfficerService {
  static const String baseUrl = AuthService.baseUrl;

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
    headers: {'Accept': 'application/json'},
  ));

  Future<Options> _options() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token') ?? '';
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  /// Ø¥Ø­ØµØ§Ø¦ÙŠØ§Øª Ù„ÙˆØ­Ø© Ø§Ù„Ø£Ù…Ù† â€” GET /api/v1/security/dashboard/stats
  /// ØªØ±Ø¬Ø¹ Ø®Ø±ÙŠØ·Ø© Ù…Ø³Ø·Ù‘Ø­Ø© Ù…Ù† Ø£Ø±Ù‚Ø§Ù…: Ø­Ø§Ù„Ø© â†’ Ø¹Ø¯Ø¯ØŒ Ø¨Ø§Ù„Ø¥Ø¶Ø§ÙØ© Ø¥Ù„Ù‰ totalReports Ùˆ overdueCountØŒ
  /// Ù„Ø£Ù† Ø§Ù„Ø´Ø§Ø´Ø© Ø§Ù„Ø­Ø§Ù„ÙŠØ© ØªÙ‚Ø±Ø£ Map<String, int> Ù…Ø¨Ø§Ø´Ø±Ø©.
  Future<Map<String, int>> getDashboardStats() async {
    final res = await _dio.get(
      '/api/v1/security/dashboard/stats',
      options: await _options(),
    );
    final data = res.data as Map;
    final result = <String, int>{};

    final counts = data['counts'];
    if (counts is Map) {
      counts.forEach((key, value) {
        result[key.toString()] = (value as num).toInt();
      });
    }
    final byPriority = data['byPriority'];
    if (byPriority is Map) {
      byPriority.forEach((key, value) {
        result['priority_${key}'] = (value as num).toInt();
      });
    }

    result['totalReports'] = _sumStatuses(result);
    result['overdueCount'] = ((data['overdueCount'] as num?) ?? 0).toInt();
    return result;
  }

  int _sumStatuses(Map<String, int> counts) {
    const statuses = [
      'Submitted',
      'UnderReview',
      'Assigned',
      'InProgress',
      'Resolved',
      'Rejected',
      'ReturnedToReporter',
    ];
    var total = 0;
    for (final s in statuses) {
      total += counts[s] ?? 0;
    }
    return total;
  }

  /// Ø§Ø³Ù… Ø§Ù„Ù…ÙˆÙ‚Ø¹ Ù…Ù† Ø§Ù„Ø¥Ø­Ø¯Ø§Ø«ÙŠØ§Øª â€” GET /api/v1/security/location/name
  Future<String?> getLocationName(double lat, double lon) async {
    try {
      final res = await _dio.get(
        '/api/v1/security/location/name',
        queryParameters: {'lat': lat, 'lon': lon},
        options: await _options(),
      );
      final data = res.data;
      if (data is Map) {
        final name = data['display_name'];
        if (name != null && name.toString().trim().isNotEmpty) {
          return name.toString();
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Ø¨Ù„Ø§ØºØ§Øª ÙØ±ÙŠÙ‚ Ø§Ù„Ø£Ù…Ù† â€” GET /api/v1/security/reports
  ///
  /// Ù„Ø§ ÙŠÙˆØ¬Ø¯ ÙÙŠ Ø§Ù„Ø¨Ø§Ùƒ Ø¥Ù†Ø¯ Ù…Ø³Ø§Ø± reports/nearbyØ› Ø§Ø³ØªØ®Ø¯Ù…Ù†Ø§ Ø£Ù‚Ø±Ø¨ Ù…Ø³Ø§Ø± Ø­Ù‚ÙŠÙ‚ÙŠ ÙˆÙ‡Ùˆ
  /// Ù‚Ø§Ø¦Ù…Ø© Ø¨Ù„Ø§ØºØ§Øª Ø§Ù„ÙØ±ÙŠÙ‚ (Ù†ÙØ³ Ø§Ù„Ø¨ÙŠØ§Ù†Ø§Øª Ø§Ù„ØªÙŠ ØªØ¹Ø±Ø¶Ù‡Ø§ Ù„ÙˆØ­Ø© Ø§Ù„Ø£Ù…Ù†)ØŒ ÙˆØ§Ù„ÙÙ„ØªØ±Ø©
  /// Ø§Ù„Ø¬ØºØ±Ø§ÙÙŠØ© (latitude/longitude) ØºÙŠØ± Ù…Ø¯Ø¹ÙˆÙ…Ø© Ù…Ù† Ø§Ù„Ø³ÙŠØ±ÙØ± Ø­Ø§Ù„ÙŠØ§Ù‹.
  Future<List<dynamic>> getNearbyReports(
      {double? latitude, double? longitude}) async {
    final res = await _dio.get(
      '/api/v1/security/reports',
      queryParameters: {'limit': 50},
      options: await _options(),
    );
    final data = res.data;
    return data is List ? data : <dynamic>[];
  }

  /// ØªÙØ§ØµÙŠÙ„ Ø¨Ù„Ø§Øº â€” GET /api/v1/security/reports/{id}
  /// Ù†Ø¶ÙŠÙ Ù…ÙØªØ§Ø­ officerNote (Ù†ÙØ³ securityNote) Ù„Ø£Ù† Ø§Ù„Ø´Ø§Ø´Ø© Ø§Ù„Ø­Ø§Ù„ÙŠØ© ØªÙ‚Ø±Ø£Ù‡.
  Future<Map<String, dynamic>> getReportDetails(String reportId) async {
    final res = await _dio.get(
      '/api/v1/security/reports/$reportId',
      options: await _options(),
    );
    final map = Map<String, dynamic>.from(res.data as Map);
    if (map['securityNote'] != null) {
      map['officerNote'] = map['securityNote'];
    }
    return map;
  }

  /// ØªØºÙŠÙŠØ± Ø­Ø§Ù„Ø© Ø§Ù„Ø¨Ù„Ø§Øº â€” PUT /api/v1/reports/{id}/status
  Future<void> updateReportStatus(
      String reportId, String status, String note) async {
    await _dio.put(
      '/api/v1/reports/$reportId/status',
      data: {
        'status': status,
        if (note.trim().isNotEmpty) 'securityNote': note.trim(),
      },
      options: await _options(),
    );
  }

  /// Ø¥Ø³Ù†Ø§Ø¯ Ø¨Ù„Ø§Øº Ù„ÙØ±Ø¯ Ù…Ù† Ø§Ù„ÙØ±ÙŠÙ‚ â€” POST /api/v1/security/reports/{id}/assign
  Future<void> assignReport(String reportId, String assignedToId,
      {String? priority}) async {
    await _dio.post(
      '/api/v1/security/reports/$reportId/assign',
      data: {
        'assignedToId': assignedToId,
        if (priority != null) 'priority': priority,
      },
      options: await _options(),
    );
  }

  /// Ø£Ø¹Ø¶Ø§Ø¡ Ø§Ù„ÙØ±ÙŠÙ‚ â€” GET /api/v1/security/team/members
  Future<List<dynamic>> getTeamMembers({String? team}) async {
    final res = await _dio.get(
      '/api/v1/security/team/members',
      queryParameters: {if (team != null && team.isNotEmpty) 'team': team},
      options: await _options(),
    );
    final data = res.data;
    return data is List ? data : <dynamic>[];
  }
}