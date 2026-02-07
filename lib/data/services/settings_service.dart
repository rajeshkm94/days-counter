import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Service for managing app settings with Hive persistence
class SettingsService extends ChangeNotifier {
  static const String _boxName = 'settings';
  static const String _themeModeKey = 'themeMode';
  static const String _dateFormatKey = 'dateFormat';
  static const String _primaryRoundButtonKey = 'primaryRoundButton';

  Box? _box;
  ThemeMode _themeMode = ThemeMode.system;
  String _dateFormat = 'MMM d, yyyy';
  bool _primaryRoundButton = true;

  ThemeMode get themeMode => _themeMode;
  String get dateFormat => _dateFormat;
  bool get primaryRoundButton => _primaryRoundButton;

  /// Available date formats
  static const List<String> dateFormats = [
    'MMM d, yyyy',     // Jan 20, 2026
    'd MMM yyyy',      // 20 Jan 2026
    'MM/dd/yyyy',      // 01/20/2026
    'dd/MM/yyyy',      // 20/01/2026
    'yyyy-MM-dd',      // 2026-01-20
  ];

  SettingsService() {
    _init();
  }

  Future<void> _init() async {
    _box = Hive.box(_boxName);
    _loadSettings();
  }

  void _loadSettings() {
    if (_box != null) {
      // Load theme mode
      final themeModeIndex = _box!.get(_themeModeKey, defaultValue: 0) as int;
      _themeMode = ThemeMode.values[themeModeIndex];
      
      // Load date format
      _dateFormat = _box!.get(_dateFormatKey, defaultValue: 'MMM d, yyyy') as String;
      
      // Load primary round button setting
      _primaryRoundButton = _box!.get(_primaryRoundButtonKey, defaultValue: true) as bool;
      
      notifyListeners();
    }
  }

  /// Set theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _box?.put(_themeModeKey, mode.index);
    notifyListeners();
  }

  /// Set date format
  Future<void> setDateFormat(String format) async {
    _dateFormat = format;
    await _box?.put(_dateFormatKey, format);
    notifyListeners();
  }

  /// Set primary round button preference
  Future<void> setPrimaryRoundButton(bool value) async {
    _primaryRoundButton = value;
    await _box?.put(_primaryRoundButtonKey, value);
    notifyListeners();
  }

  /// Check if dark theme is enabled
  bool get isDarkTheme => _themeMode == ThemeMode.dark;

  /// Check if system theme is enabled
  bool get isSystemTheme => _themeMode == ThemeMode.system;
}
