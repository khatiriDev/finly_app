import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  static const String _key = 'theme_mode';

  Future<String?> getSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> saveTheme(String themeName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, themeName);
  }
}

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    _loadFromService();
  }

  void toggleTheme(String themeName) async {
    if (themeName == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }
    notifyListeners();
    await ThemeService().saveTheme(themeName);
  }

  Future<void> _loadFromService() async {
    final stored = await ThemeService().getSavedTheme();
    if (stored != null) {
      _themeMode = stored == 'dark' ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
      return;
    }

    final platformBrightness =
        ui.PlatformDispatcher.instance.platformBrightness;
    if (platformBrightness == Brightness.dark) {
      _themeMode = ThemeMode.dark;
      await ThemeService().saveTheme('dark');
    } else {
      _themeMode = ThemeMode.light;
      await ThemeService().saveTheme('light');
    }
    notifyListeners();
  }
}

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    fontFamily: 'iransans',
    brightness: Brightness.light,
    primaryColor: const Color(0xff339966),
    scaffoldBackgroundColor: Colors.white,
    dividerTheme: DividerThemeData(color: Colors.grey[300]),
    colorScheme: const ColorScheme.light(
      primary: Color(0xff339966),
      secondary: Color.fromARGB(255, 42, 55, 60),
      surface: Color.fromARGB(255, 207, 221, 227),
      error: Color.fromRGBO(244, 67, 54, 1),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color.fromARGB(255, 42, 55, 60)),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    fontFamily: 'iransans',
    brightness: Brightness.dark,
    primaryColor: const Color(0xff339966),
    scaffoldBackgroundColor: const Color.fromARGB(255, 18, 18, 18),
    dividerTheme: DividerThemeData(color: Colors.grey[200]),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xff339966),
      secondary: Color.fromARGB(255, 237, 242, 244),
      surface: Color.fromARGB(255, 49, 48, 48),
      error: Color.fromRGBO(244, 67, 54, 1),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color.fromARGB(255, 230, 230, 230)),
    ),
  );
}

// class AppColorsLight {
//   static const Color primary = Color(0xff339966);
//   static const Color background = Colors.white;
//   static const Color secondary = Color.fromARGB(255, 207, 221, 227);
//   static const Color error = Color.fromRGBO(244, 67, 54, 1);
//   static const Color textTheme = Color.fromARGB(255, 42, 55, 60);
// }
