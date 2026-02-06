import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesServices {
  Future<bool> getThemeColor() async {
    final prefs = await SharedPreferences.getInstance();
    final lastMessage = prefs.getBool('last_message') ?? true;
    return lastMessage;
  }

  Future<void> setThemeColor(bool theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('last_message', theme);
  }
}
