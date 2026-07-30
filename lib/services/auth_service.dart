import 'package:shared_preferences/shared_preferences.dart';
import 'package:logging/logging.dart';

class AuthService {
  static final log = Logger('AuthService');
  static const String _tokenKey = 'auth_token';

  // Save token to shared preferences
  static Future<bool> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final result = await prefs.setString(_tokenKey, token);
      if (result) {
        log.info('Token saved successfully');
      }
      return result;
    } catch (e) {
      log.severe('Error saving token: $e');
      return false;
    }
  }

  // Get token from shared preferences
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token != null) {
        log.info('Token retrieved from storage');
      } else {
        log.info('No token found in storage');
      }
      return token;
    } catch (e) {
      log.severe('Error getting token: $e');
      return null;
    }
  }

  // Check if user is logged in (has valid token)
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // Remove token from shared preferences (logout)
  static Future<bool> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final result = await prefs.remove(_tokenKey);
      if (result) {
        log.info('Token cleared successfully');
      }
      return result;
    } catch (e) {
      log.severe('Error clearing token: $e');
      return false;
    }
  }
}
