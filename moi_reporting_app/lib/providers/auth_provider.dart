import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

import '../services/biometric_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final BiometricService _biometricService = BiometricService();

  String? _token;
  String? _userId;
  String _role = 'student';
  String? _team;
  bool _isTeamSupervisor = false;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _biometricVerified = false;
  bool _isAuthenticating = false;

  String? get token => _token;
  String? get userId => _userId;
  String get role => _role;

  /// Ø§Ø³Ù… Ù‚Ø¯ÙŠÙ… Ù…Ø³ØªØ®Ø¯Ù… ÙÙŠ Ø¨Ø¹Ø¶ Ø§Ù„Ø´Ø§Ø´Ø§Øª â€” Ù†ÙØ³ Ù‚ÙŠÙ…Ø© [role].
  String get selectedRole => _role;

  String? get team => _team;
  bool get isTeamSupervisor => _isTeamSupervisor;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  bool get isInitialized => _isInitialized;
  bool get biometricVerified => _biometricVerified;
  bool get isAuthenticating => _isAuthenticating;
  bool get isSecurity => _role == 'security' || _role == 'admin';

  AuthProvider() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    _token = await _authService.getToken();
    _userId = await _authService.getUserId();
    _role = (await _authService.getUserRole()) ?? 'student';
    _team = await _authService.getUserTeam();
    _isTeamSupervisor = await _authService.getIsTeamSupervisor();

    if (_token != null) {
      final hasBiometrics = await hasBiometricCredentials();
      _biometricVerified = !hasBiometrics;
    } else {
      _biometricVerified = true;
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> hasBiometricCredentials() async {
    return await _biometricService.hasStoredCredentials();
  }

  Future<bool> loginWithBiometrics() async {
    _isAuthenticating = true;
    notifyListeners();
    try {
      final bool authenticated = await _biometricService.authenticate();
      if (!authenticated) {
        _isAuthenticating = false;
        notifyListeners();
        return false;
      }

      final creds = await _biometricService.getCredentials();
      if (creds != null) {
        await login(creds['universityId'] ?? '', creds['password'] ?? '');
        _biometricVerified = true;
        _isAuthenticating = false;
        notifyListeners();
        return true;
      }
    } catch (_) {}
    _isAuthenticating = false;
    notifyListeners();
    return false;
  }

  /// ÙŠØ­ØªÙØ¸ Ø¨Ù‡Ø§ Ù„Ù„ØªÙˆØ§ÙÙ‚ Ù…Ø¹ Ø§Ù„Ø´Ø§Ø´Ø§Øª Ø§Ù„ØªÙŠ ÙƒØ§Ù†Øª ØªØ®ØªØ§Ø± Ø§Ù„Ø¯ÙˆØ± ÙŠØ¯ÙˆÙŠØ§Ù‹.
  /// Ø§Ù„Ø¯ÙˆØ± Ø§Ù„Ø­Ù‚ÙŠÙ‚ÙŠ ÙŠØ£ØªÙŠ Ù…Ù† Ø§Ù„Ø³ÙŠØ±ÙØ± Ø¨Ø¹Ø¯ ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„.
  Future<void> setSelectedRole(String role) async {
    _role = role;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
    notifyListeners();
  }

  Future<void> register({
    required String universityId,
    required String password,
    required String cardImagePath,
    String? email,
    String? phoneNumber,
    String? department,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.register(
        universityId: universityId,
        password: password,
        cardImagePath: cardImagePath,
        email: email,
        phoneNumber: phoneNumber,
        department: department,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ØªØ³Ø¬ÙŠÙ„ Ø§Ù„Ø¯Ø®ÙˆÙ„ Ø¨Ø§Ù„Ø±Ù‚Ù… Ø§Ù„Ø¬Ø§Ù…Ø¹ÙŠ. ÙŠØ±Ù…ÙŠ [AccountPendingException] Ø£Ùˆ
  /// [AccountRejectedException] Ù„Ùˆ Ø§Ù„Ø­Ø³Ø§Ø¨ Ù„Ø³Ù‡ Ù…Ø­ØªØ§Ø¬ Ù…ÙˆØ§ÙÙ‚Ø© Ø£Ùˆ Ù…Ø±ÙÙˆØ¶.
  Future<void> login(String universityId, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _authService.login(
        universityId: universityId,
        password: password,
      );
      _token = result['token'] as String?;
      _userId = result['userId'] as String?;
      _role = (result['role'] as String?) ?? 'student';
      _team = result['team'] as String?;
      _isTeamSupervisor = result['isTeamSupervisor'] == true;

      // Ø­ÙØ¸ Ø¨ÙŠØ§Ù†Ø§Øª Ø§Ù„Ø¯Ø®ÙˆÙ„ Ù„Ù„Ø¨ØµÙ…Ø©
      await _biometricService.saveCredentials(
        universityId: universityId,
        password: password,
        role: _role,
      );
      _biometricVerified = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> lockApp() async {
    if (_token != null) {
      final hasBiometrics = await hasBiometricCredentials();
      if (hasBiometrics) {
        _biometricVerified = false;
        notifyListeners();
      }
    }
  }

  Future<bool> verifyBiometric() async {
    _isAuthenticating = true;
    notifyListeners();
    try {
      final bool authenticated = await _biometricService.authenticate();
      if (authenticated) {
        _biometricVerified = true;
        _isAuthenticating = false;
        notifyListeners();
        return true;
      }
    } catch (_) {}
    _isAuthenticating = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _authService.logout();
    _token = null;
    _userId = null;
    _role = 'student';
    _team = null;
    _isTeamSupervisor = false;
    _biometricVerified = false;
    notifyListeners();
  }

  Future<void> clearBiometricData() async {
    await _biometricService.clearCredentials();
    notifyListeners();
  }
}