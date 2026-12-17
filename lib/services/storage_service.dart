import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Локальное хранилище на диске (SharedPreferences + jsonEncode).
/// SharedPreferences загружается один раз в main() ДО runApp(),
/// поэтому все чтения здесь синхронные — тема и корзина
/// доступны уже на первом кадре.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _themeKey = 'theme_mode';
  static const String _cartKey = 'cart_items';
  static const String _favoritesKey = 'favorite_products';

  // ---------- Theme ----------
  ThemeMode readThemeMode() {
    final saved = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (ThemeMode m) => m.name == saved,
      orElse: () => ThemeMode.light,
    );
  }

  Future<bool> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  // ---------- Cart ("Моя запись") ----------
  List<CartItem> readCart() {
    final raw = _prefs.getString(_cartKey);
    if (raw == null || raw.isEmpty) return <CartItem>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((dynamic e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Повреждённые данные не должны ронять приложение.
      return <CartItem>[];
    }
  }

  Future<bool> saveCart(List<CartItem> items) => _prefs.setString(
        _cartKey,
        jsonEncode(items.map((CartItem e) => e.toJson()).toList()),
      );

  // ---------- Favorites ----------
  List<Product> readFavorites() {
    final raw = _prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) return <Product>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((dynamic e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <Product>[];
    }
  }

  Future<bool> saveFavorites(List<Product> items) => _prefs.setString(
        _favoritesKey,
        jsonEncode(items.map((Product e) => e.toJson()).toList()),
      );
}
