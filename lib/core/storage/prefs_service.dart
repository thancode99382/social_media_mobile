import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _keyIsLoggedIn = 'is_logged_in';

  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  Future<bool> getIsLoggedIn() async {
    final p = await _prefs;
    return p.getBool(_keyIsLoggedIn) ?? false;
  }

  Future<void> setIsLoggedIn(bool value) async {
    final p = await _prefs;
    await p.setBool(_keyIsLoggedIn, value);
  }

  Future<void> clearIsLoggedIn() async {
    final p = await _prefs;
    await p.remove(_keyIsLoggedIn);
  }
}
