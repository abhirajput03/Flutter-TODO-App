import 'package:shared_preferences/shared_preferences.dart';

class UserPrefs {
  static late SharedPreferences _prefs;

  static const String userKey = "user_data";
  static const String loginKey = "is_logged_in";

  static Future init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static bool isRegistered() => _prefs.containsKey(userKey);

  static bool isLoggedIn() => _prefs.getBool(loginKey) ?? false;

  static Future saveUser(String jsonUser) async {
    await _prefs.setString(userKey, jsonUser);
  }

  static Future setLoggedIn(bool value) async {
    await _prefs.setBool(loginKey, value);
  }

  static Future logout() async {
    await _prefs.setBool(loginKey, false);
  }

  static String? getUserJson() {
    return _prefs.getString(userKey);
  }
}
