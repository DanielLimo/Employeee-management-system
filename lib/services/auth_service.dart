// lib/services/auth_service.dart
import 'dart:convert'; // <-- added for jsonDecode
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/signup_request.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AuthService {
  final Dio _dio = ApiClient.instance;

  Future<LoginResponse> login(LoginRequest request) async {
    try {
      if (kDebugMode) {
        print(' Attempting login to: ${_dio.options.baseUrl}/auth/login');
      }
      if (kDebugMode) {
        print(' Request data: ${request.toJson()}');
      }

      final response = await _dio.post('/auth/login', data: request.toJson());

      if (kDebugMode) {
        print(' Login response status: ${response.statusCode}');
      }
      if (kDebugMode) {
        print(' Response data: ${response.data}');
      }

      // --- FIX: Handle response.data whether it's a Map or a String ---
      Map<String, dynamic> data;
      if (response.data is String) {
        data = jsonDecode(response.data);
      } else {
        data = response.data;
      }

      final loginResponse = LoginResponse.fromJson(data);
      // Save token
      await TokenStorage.saveToken(loginResponse.token);
      if (kDebugMode) {
        print(' Token saved successfully');
      }
      return loginResponse;
    } on DioException catch (e) {
      if (kDebugMode) {
        print(' DioError type: ${e.type}');
      }
      if (kDebugMode) {
        print(' DioError message: ${e.message}');
      }
      if (e.response != null) {
        if (kDebugMode) {
          print('Response status: ${e.response?.statusCode}');
        }
        if (kDebugMode) {
          print(' Response data: ${e.response?.data}');
        }
      } else {
        if (kDebugMode) {
          print(' No response – likely a network issue');
        }
      }
      throw _handleError(e);
    }
  }

  Future<void> register(SignupRequest request) async {
    try {
      await _dio.post('/auth/register', data: request.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    await TokenStorage.deleteToken();
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      // Try to extract a meaningful error message from the response
      try {
        final data = e.response?.data;
        if (data is Map) {
          return data['message'] ?? 'Server error (${e.response?.statusCode})';
        } else if (data is String) {
          // Attempt to decode JSON string
          final decoded = jsonDecode(data);
          if (decoded is Map && decoded.containsKey('message')) {
            return decoded['message'];
          }
          return data;
        } else {
          return 'Server error (${e.response?.statusCode})';
        }
      } catch (_) {
        return 'Server error (${e.response?.statusCode})';
      }
    } else {
      return 'Network error: ${e.message}';
    }
  }
}