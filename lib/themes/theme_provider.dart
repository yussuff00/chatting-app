import 'package:chatting/core/services/shared_preferences_services.dart';
import 'package:chatting/themes/dark_mode.dart';
import 'package:chatting/themes/light_mode.dart';
import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  final SharedPreferencesServices _pref = SharedPreferencesServices();

  ColorScheme _colorScheme = darkColorScheme;
  ColorScheme get colorScheme => _colorScheme;

  bool get isDarkMode => _colorScheme == darkColorScheme;

  ThemeProvider() {
    _loadTheme();
  }

  void _loadTheme() async {
    final isDark = await _pref.getThemeColor();
    _colorScheme = isDark ? darkColorScheme : lightColorScheme;
    notifyListeners();
  }

  void toggleMode() async {
    if (_colorScheme == lightColorScheme) {
      _colorScheme = darkColorScheme;
      await _pref.setThemeColor(true);
    } else {
      _colorScheme = lightColorScheme;
      await _pref.setThemeColor(false);
    }
    notifyListeners();
  }
}
