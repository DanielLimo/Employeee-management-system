// lib/services/api_client.dart
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:dio/dio.dart';
import 'token_storage.dart';

class ApiClient {
  // Determine base URL based on platform
  static String get _baseUrl {
    // Web platform
    if (kIsWeb) {
      if (kDebugMode) print('🌐 Web platform detected');
      return "http://localhost:8081/api"; // Web runs in browser, localhost works
    }
    // Android
    else if (Platform.isAndroid) {
      if (kDebugMode) print('🤖 Android platform detected');
      // For Android emulator: 10.0.2.2 is special alias to host's localhost
      // For physical Android device: replace with your computer's local IP
      // You can change this to a configurable value or use a constant
      return "http://10.0.2.2:8081/api"; // Default for emulator
    }
    // iOS
    else if (Platform.isIOS) {
      if (kDebugMode) print('🍏 iOS platform detected');
      // iOS simulator uses localhost
      // For physical iOS device: replace with your computer's local IP
      return "http://localhost:8081/api"; // Default for simulator
    }
    // Fallback for other platforms (shouldn't happen)
    else {
      if (kDebugMode) print('📱 Other platform detected, using fallback IP');
      // For a physical device, you must manually set your computer's IP
      // e.g., "http://192.168.1.100:8081/api"
      return "http://192.168.1.100:8081/api"; // CHANGE THIS TO YOUR ACTUAL IP
    }
  }

  static final Dio _dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  static Dio get instance => _dio;

  static void addInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Attach token to every request except auth endpoints
        if (!options.path.contains('/auth/')) {
          final token = await TokenStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Token expired – logout user
          await TokenStorage.deleteToken();
          // Navigate to login screen (you can use a stream or event bus)
        }
        return handler.next(e);
      },
    ));
  }
}