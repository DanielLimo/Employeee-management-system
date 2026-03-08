import 'package:flutter/foundation.dart';
import '../services/token_storage.dart';
import '../services/auth_service.dart';
import '../models/login_request.dart';
import '../utils/jwt_helper.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  String? _role;
  bool _isLoading = false;

  String? get token => _token;
  String? get role => _role;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  final AuthService _authService = AuthService();

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    if (kDebugMode) {
      print('🔵 AuthProvider.login started');
    }

    try {
      final request = LoginRequest(username: username, password: password);
      final response = await _authService.login(request);
      if (kDebugMode) {
        print('🔵 Token received: ${response.token}');
      }

      _token = response.token;
      _role = JwtHelper.getRoleFromToken(_token!);
      if (kDebugMode) {
        print('🔵 Role extracted: $_role');
      }

      await TokenStorage.saveToken(_token!);
      if (kDebugMode) {
        print('🔵 Token saved successfully');
      }

      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        print('🔵 AuthProvider state updated, isAuthenticated: $isAuthenticated');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('🔴 Error in AuthProvider.login: $e');
      }
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await TokenStorage.deleteToken();
    _token = null;
    _role = null;
    notifyListeners();
    if (kDebugMode) {
      print('🔵 Logout completed');
    }
  }

  Future<void> checkStoredToken() async {
    final token = await TokenStorage.getToken();
    if (kDebugMode) {
      print('🔵 checkStoredToken – token found: ${token != null}');
    }
    if (token != null) {
      _token = token;
      _role = JwtHelper.getRoleFromToken(token);
      notifyListeners();
      if (kDebugMode) {
        print('🔵 Token restored, role: $_role');
      }
    }
  }
}