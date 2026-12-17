import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nocturne_piano/app.dart';
import 'package:nocturne_piano/providers/cart_provider.dart';
import 'package:nocturne_piano/providers/favorites_provider.dart';
import 'package:nocturne_piano/providers/product_provider.dart';
import 'package:nocturne_piano/providers/profile_provider.dart';
import 'package:nocturne_piano/providers/theme_provider.dart';
import 'package:nocturne_piano/router/app_router.dart';
import 'package:nocturne_piano/services/api_service.dart';
import 'package:nocturne_piano/services/secure_storage_service.dart';
import 'package:nocturne_piano/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Проверка "Zero RenderFlex overflow": все экраны на маленьком телефоне,
/// обычном телефоне и планшете, в светлой и тёмной теме. Любой overflow
/// во Flutter выбрасывает исключение, и тест падает.
void main() {
  final productsJson = File('api/products.json').readAsBytesSync();

  Future<void> pumpApp(WidgetTester tester, {required bool dark}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'theme_mode': dark ? 'dark' : 'light',
    });
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final storage = StorageService(await SharedPreferences.getInstance());
    final api = ApiService(
      client: MockClient(
        (http.Request _) async => http.Response.bytes(productsJson, 200),
      ),
    );

    appRouter.go('/');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider(storage)),
          ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider(storage)),
          ChangeNotifierProvider<FavoritesProvider>(
            create: (_) => FavoritesProvider(storage),
          ),
          ChangeNotifierProvider<ProfileProvider>(
            create: (_) => ProfileProvider(SecureStorageService()),
          ),
          ChangeNotifierProvider<ProductProvider>(
            create: (_) => ProductProvider(api)..fetchProducts(),
          ),
        ],
        child: const NocturneApp(),
      ),
    );
    await settle(tester);
  }

  const sizes = <String, Size>{
    'small phone 320x568': Size(320, 568),
    'phone 412x915': Size(412, 915),
    'tablet 1024x1366': Size(1024, 1366),
  };

  for (final dark in <bool>[false, true]) {
    for (final entry in sizes.entries) {
      testWidgets('no overflow: ${entry.key}, ${dark ? 'dark' : 'light'}',
          (WidgetTester tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await pumpApp(tester, dark: dark);
        // На маленьком экране первая карточка ниже шапки — прокручиваем.
        await tester.scrollUntilVisible(
          find.text('Классическое фортепиано'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await settle(tester);

        // Курсы -> экран курса -> "Записаться" и в избранное.
        await tester.tap(find.text('Классическое фортепиано').first);
        await settle(tester);
        await tester.tap(find.text('Записаться'));
        await settle(tester);
        await tester.tap(find.byIcon(Icons.favorite_border).first);
        await settle(tester);

        // Назад и по вкладкам нижней навигации.
        appRouter.go('/cart');
        await settle(tester);
        expect(find.text('Моя запись'), findsWidgets);

        appRouter.go('/favorites');
        await settle(tester);

        appRouter.go('/profile');
        await settle(tester);
        expect(find.text('Тёмная тема'), findsOneWidget);

        appRouter.go('/product/999');
        await settle(tester);

        appRouter.go('/');
        await settle(tester);
      });
    }
  }
}

/// pumpAndSettle не подходит: на экране могут крутиться спиннеры.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
