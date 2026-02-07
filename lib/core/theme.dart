import 'package:flutter/material.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: AppConstants.primaryColor,
    colorScheme: const ColorScheme.light(
      primary: AppConstants.primaryColor,
      secondary: AppConstants.secondaryColor,
      background: AppConstants.lightBg,
    ),
    scaffoldBackgroundColor: AppConstants.lightBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: AppConstants.lightText),
      titleTextStyle: TextStyle(
        color: AppConstants.lightText,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    fontFamily: 'Inter',
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppConstants.primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: AppConstants.primaryColor,
      secondary: AppConstants.secondaryColor,
      background: AppConstants.darkBg,
    ),
    scaffoldBackgroundColor: AppConstants.darkBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppConstants.darkText,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    fontFamily: 'Inter',
  );

  static ThemeData beigeTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF8B7355),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF8B7355),
      secondary: Color(0xFFD4B896),
      background: AppConstants.beigeBg,
    ),
    scaffoldBackgroundColor: AppConstants.beigeBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppConstants.beigeBg,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF5C4B37)),
      titleTextStyle: TextStyle(
        color: Color(0xFF5C4B37),
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    fontFamily: 'Inter',
  );

  static ThemeData blueTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF0D47A1),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF0D47A1),
      secondary: Color(0xFF64B5F6),
      background: AppConstants.blueBg,
    ),
    scaffoldBackgroundColor: AppConstants.blueBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppConstants.blueBg,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF0D47A1)),
      titleTextStyle: TextStyle(
        color: Color(0xFF0D47A1),
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    fontFamily: 'Inter',
  );
}