
// lib/services/token_storage.dart (temporary web version)
import 'package:flutter/foundation.dart';

class TokenStorage {
  static String? _token;

  static Future<void> saveToken(String token) async {
    _token = token;
    if (kDebugMode) {
      print(' Token saved in memory');
    }
  }

  static Future<String?> getToken() async => _token;

  static Future<void> deleteToken() async {
    _token = null;
    if (kDebugMode) {
      print(' Token deleted');
    }
  }
}