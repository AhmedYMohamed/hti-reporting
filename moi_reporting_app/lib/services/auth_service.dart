import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountPendingException implements Exception {
  final String message;
  AccountPendingException(this.message);
  @override
  String toString() => message;
}

class AccountRejectedException implements Exception {
  final String message;
  AccountRejectedException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 90),
    headers: {'Accept': 'application/json'},
  ));

  /// ØªØ³Ø¬ÙŠÙ„ Ø·Ø§Ù„Ø¨: multipart + ØµÙˆØ±Ø© ÙƒØ§Ø±Ù†ÙŠÙ‡ Ø¥Ø¬Ø¨Ø§Ø±ÙŠØ©
  Future<Map<String, dynamic>> register({
    required String universityId,
    required String password,
    required String cardImagePath,
    String? email,
    String? phoneNumber,
    String? department,
  }) async {
    final form = FormData();
    form.fields.add(MapEntry('universityId', universityId.trim()));
    form.fields.add(MapEntry('password', password));
    if (email != null && email.trim().isNotEmpty) {
      form.fields.add(MapEntry('email', email.trim()));
    }
    if (phoneNumber != null && phoneNumber.trim().isNotEmpty) {
      form.fields.add(MapEntry('phoneNumber', phoneNumber.trim()));
    }
    if (department != null && department.trim().isNotEmpty) {
      form.fields.add(MapEntry('department', department.trim()));
    }
    form.files.add(MapEntry(
      'cardImage',
      await MultipartFile.fromFile(
        cardImagePath,
        filename: cardImagePath.split('/').last,
      ),
    ));

    try {
      final res = await _dio.post(
        '/api/v1/auth/register',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
      return res.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _detailMessage(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String universityId,
    required String password,
  }) async {
    final form = FormData.fromMap({
      'username': universityId.trim(),
      'password': password,
    });

    try {
      final res = await _dio.post(
        '/api/v1/auth/login',
        data: form,
        options: Options(contentType: 'application/x-www-form-urlencoded'),
      );
      final data = res.data as Map<String, dynamic>;
      final token = data['access_token'] as String?;
      final userId = data['userId'] as String?;
      final role = (data['role'] as String?) ?? 'student';
      final team = data['team'] as String?;
      final isSupervisor = data['isTeamSupervisor'] == true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token ?? '');
      await prefs.setString('user_id', userId ?? '');
      await prefs.setString('user_role', role);
      await prefs.setString('user_team', team ?? '');
      await prefs.setBool('is_team_supervisor', isSupervisor);

      return {
        'token': token,
        'userId': userId,
        'role': role,
        'team': team,
        'isTeamSupervisor': isSupervisor,
      };
    } on DioException catch (e) {
      final detail = e.response?.data is Map ? e.response!.data['detail'] : null;
      if (detail is Map) {
        final code = detail['code'];
        final message = (detail['message'] ?? '').toString();
        if (code == 'ACCOUNT_PENDING') throw AccountPendingException(message);
        if (code == 'ACCOUNT_REJECTED') throw AccountRejectedException(message);
        if (code == 'ACCOUNT_DISABLED') throw AccountRejectedException(message);
      }
      throw _detailMessage(e);
    }
  }

  String _detailMessage(DioException e) {
    final detail = e.response?.data is Map ? e.response!.data['detail'] : null;
    if (detail is String) return detail;
    if (detail is Map) return (detail['message'] ?? 'Ø®Ø·Ø£ ØºÙŠØ± Ù…Ø¹Ø±ÙˆÙ').toString();
    return 'ØªØ¹Ø°Ø± Ø§Ù„Ø§ØªØµØ§Ù„ Ø¨Ø§Ù„Ø³ÙŠØ±ÙØ±';
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_id');
    await prefs.remove('user_role');
    await prefs.remove('user_team');
    await prefs.remove('is_team_supervisor');
  }

  Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString('jwt_token');

  Future<String?> getUserId() async =>
      (await SharedPreferences.getInstance()).getString('user_id');

  Future<String?> getUserRole() async =>
      (await SharedPreferences.getInstance()).getString('user_role');

  Future<String?> getUserTeam() async =>
      (await SharedPreferences.getInstance()).getString('user_team');

  Future<bool> getIsTeamSupervisor() async =>
      (await SharedPreferences.getInstance()).getBool('is_team_supervisor') ?? false;
}