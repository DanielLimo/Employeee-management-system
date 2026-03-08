import 'package:jwt_decoder/jwt_decoder.dart';

class JwtHelper {
  /// Extracts the role from a JWT token.
  /// Returns null if the token is invalid or the role claim is missing.
  static String? getRoleFromToken(String token) {
    try {
      Map<String, dynamic> decoded = JwtDecoder.decode(token);

      return decoded['role'];
    } catch (e) {
      return null;
    }
  }
}