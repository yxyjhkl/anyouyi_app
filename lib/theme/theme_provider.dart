import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

enum ThemeModeOption { system, light, dark }
enum ThemeColorOption { green, orange, blue }

class ThemeProvider extends ChangeNotifier {
  ThemeModeOption _mode = ThemeModeOption.system;
  ThemeColorOption _color = ThemeColorOption.green;
  double _fontScale = 1.0;

  ThemeModeOption get mode => _mode;
  ThemeColorOption get color => _color;
  double get fontScale => _fontScale;

  static const _keyMode = 'theme_mode';
  static const _keyColor = 'theme_color';
  static const _keyFontScale = 'font_scale';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _mode = _safeEnum(ThemeModeOption.values, prefs.getInt(_keyMode), ThemeModeOption.system);
    _color = _safeEnum(ThemeColorOption.values, prefs.getInt(_keyColor), ThemeColorOption.green);
    _fontScale = (prefs.getDouble(_keyFontScale) ?? 1.0).clamp(0.8, 1.6);
    notifyListeners();
  }

  /// 安全取枚举值：越界或为空时回落到 [fallback]，避免 [RangeError] 导致启动崩溃。
  static T _safeEnum<T>(List<T> values, int? index, T fallback) {
    return (index != null && index >= 0 && index < values.length) ? values[index] : fallback;
  }

  Future<void> setMode(ThemeModeOption mode) async {
    _mode = mode;
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(_keyMode, mode.index);
    notifyListeners();
  }

  Future<void> setColor(ThemeColorOption color) async {
    _color = color;
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(_keyColor, color.index);
    notifyListeners();
  }

  Future<void> setFontScale(double scale) async {
    _fontScale = scale.clamp(0.8, 1.6);
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble(_keyFontScale, _fontScale);
    notifyListeners();
  }

  Color get primaryColor {
    switch (_color) {
      case ThemeColorOption.green: return AppTheme.colorMap['green']!;
      case ThemeColorOption.orange: return AppTheme.colorMap['orange']!;
      case ThemeColorOption.blue: return AppTheme.colorMap['blue']!;
    }
  }

  ThemeData buildTheme(Brightness brightness) {
    return AppTheme.buildTheme(primaryColor: primaryColor, brightness: brightness, fontScale: _fontScale);
  }

  @override
  void dispose() {
    // 当前为应用级单例，保留 dispose 以符合 ChangeNotifier 规范。
    super.dispose();
  }
}
