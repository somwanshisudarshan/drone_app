import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferanceController {
  String username = "";
  String password = "";
  bool isUserLoggedIn = false;

  /// Save user data
  Future<void> setSharedpreferenceData({
    required String username,
    required String password,
    required bool isUserLoggedIn,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
    await prefs.setString('password', password);
    await prefs.setBool('isUserLoggedIn', isUserLoggedIn);
  }

  /// Fetch user data
  Future<void> getSharedPreferenceData() async {
    final prefs = await SharedPreferences.getInstance();
    username = prefs.getString('username') ?? "";
    password = prefs.getString('password') ?? "";
    isUserLoggedIn = prefs.getBool('isUserLoggedIn') ?? false;
  }

  /// Clear all user data (Logout)
  Future<void> clearSharedPreferenceData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}