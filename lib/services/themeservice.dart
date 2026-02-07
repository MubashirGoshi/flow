import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  ThemeData _currentTheme = _lightTheme;
  double _fontSize = 16.0;
  double _lineSpacing = 1.5;

  static final ThemeData _lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF4A6FA5),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF4A6FA5),
      secondary: Color(0xFF50C9C3),
      background: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF333333)),
      titleTextStyle: TextStyle(
        color: Color(0xFF333333),
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    fontFamily: 'Roboto',
  );

  static final ThemeData _darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF4A6FA5),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4A6FA5),
      secondary: Color(0xFF50C9C3),
      background: Color(0xFF121212),
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Color(0xFFE0E0E0),
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    fontFamily: 'Roboto',
  );

  ThemeMode get themeMode => _themeMode;
  ThemeData get currentTheme => _currentTheme;
  ThemeData get lightTheme => _lightTheme;
  ThemeData get darkTheme => _darkTheme;
  double get fontSize => _fontSize;
  double get lineSpacing => _lineSpacing;

  ThemeService() {
    _loadPreferences();
  }

  void _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeIndex = prefs.getInt('theme') ?? 0;
    _fontSize = prefs.getDouble('fontSize') ?? 16.0;
    _lineSpacing = prefs.getDouble('lineSpacing') ?? 1.5;
    
    if (themeIndex == 1) {
      _themeMode = ThemeMode.dark;
      _currentTheme = _darkTheme;
    } else {
      _themeMode = ThemeMode.light;
      _currentTheme = _lightTheme;
    }
    
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _currentTheme = _themeMode == ThemeMode.light ? _lightTheme : _darkTheme;
    _savePreferences();
    notifyListeners();
  }

  void setFontSize(double size) {
    _fontSize = size;
    _savePreferences();
    notifyListeners();
  }

  void setLineSpacing(double spacing) {
    _lineSpacing = spacing;
    _savePreferences();
    notifyListeners();
  }

  void _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme', _themeMode == ThemeMode.light ? 0 : 1);
    await prefs.setDouble('fontSize', _fontSize);
    await prefs.setDouble('lineSpacing', _lineSpacing);
  }
}