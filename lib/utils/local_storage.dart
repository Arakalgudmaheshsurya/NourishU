import 'package:shared_preferences/shared_preferences.dart';

class LocalAppStorage {
  late SharedPreferences prefs;

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  // Save access and refresh tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString('accessToken', accessToken),
      prefs.setString('refreshToken', refreshToken),
    ]);
  }

  // Retrieve access token
  Future<String?> getAccessToken() async {
    prefs = await SharedPreferences.getInstance();

    return prefs.getString('accessToken');
  }

  // Retrieve refresh token
  Future<String?> getRefreshToken() async {
    prefs = await SharedPreferences.getInstance();

    return prefs.getString('refreshToken');
  }

  // Clear tokens
  Future<void> clearTokens() async {
    prefs = await SharedPreferences.getInstance();

    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
  }
}
