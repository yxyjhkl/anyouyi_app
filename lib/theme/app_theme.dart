import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color warmWhite = Color(0xFFFFF8F0);
  static const Color darkText = Color(0xFF333333);
  static const Color greyText = Color(0xFF888888);
  static const Color primaryOrange = Color(0xFFFF9800);
  static const Color primaryBlue = Color(0xFF1565C0);

  static const Map<String, Color> colorMap = {
    'green': primaryGreen,
    'orange': primaryOrange,
    'blue': primaryBlue,
  };

  static ThemeData buildTheme({
    required Color primaryColor,
    required Brightness brightness,
    required double fontScale,
  }) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF121212) : warmWhite;
    final surface = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final cardBg = isDark ? const Color(0xFF282838) : Colors.white;

    final baseText = (isDark ? ThemeData.dark() : ThemeData.light()).textTheme;
    final textTheme = baseText.apply(fontSizeFactor: fontScale);

    return ThemeData(
      primaryColor: primaryColor,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        surface: bg,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        elevation: isDark ? 1 : 2,
        color: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: primaryColor,
        unselectedItemColor: greyText,
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? surface : Colors.white,
      ),
      drawerTheme: DrawerThemeData(backgroundColor: isDark ? surface : Colors.white),
      dividerTheme: DividerThemeData(color: isDark ? Colors.grey[700] : Colors.grey[300]),
    );
  }
}
