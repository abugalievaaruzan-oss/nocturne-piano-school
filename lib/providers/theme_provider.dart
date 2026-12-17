import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Тёмная / светлая тема. Значение читается синхронно из уже
/// загруженных SharedPreferences ещё до runApp(), поэтому
/// при запуске нет "мигания" неправильной темы.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(StorageService storage)
      : _storage = storage,
        _themeMode = storage.readThemeMode();

  final StorageService _storage;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Future<void> setDark(bool value) async {
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _storage.saveThemeMode(_themeMode);
  }

  Future<void> toggle() => setDark(!isDark);
}
