import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/product_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Загружаем всё локальное состояние ДО runApp():
  //    тема, запись (корзина), избранное и зашифрованный профиль.
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  final themeProvider = ThemeProvider(storage);
  final cartProvider = CartProvider(storage);
  final favoritesProvider = FavoritesProvider(storage);
  final profileProvider = ProfileProvider(SecureStorageService());
  await profileProvider.load();

  // 2. Централизованное хранилище состояния (Provider / ChangeNotifier).
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<CartProvider>.value(value: cartProvider),
        ChangeNotifierProvider<FavoritesProvider>.value(value: favoritesProvider),
        ChangeNotifierProvider<ProfileProvider>.value(value: profileProvider),
        ChangeNotifierProvider<ProductProvider>(
          lazy: false,
          create: (_) => ProductProvider(ApiService())..fetchProducts(),
        ),
      ],
      child: const NocturneApp(),
    ),
  );
}
