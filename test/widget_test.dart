import 'package:flutter_test/flutter_test.dart';
import 'package:nocturne_piano/models/product.dart';
import 'package:nocturne_piano/providers/cart_provider.dart';
import 'package:nocturne_piano/providers/favorites_provider.dart';
import 'package:nocturne_piano/services/storage_service.dart';
import 'package:nocturne_piano/utils/formatters.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _json({Object price = 45000}) => <String, dynamic>{
      'id': 1,
      'title': 'Классическое фортепиано',
      'category': 'Классика',
      'level': 'С нуля',
      'teacher': 'Алия',
      'price': price,
      'lessonsPerMonth': 8,
      'durationMinutes': 45,
      'format': 'Индивидуально',
      'description': 'desc',
      'images': <String>['a.jpg', 'b.jpg'],
      'rating': 5,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Product.fromJson', () {
    test('int price is safely converted to double', () {
      final p = Product.fromJson(_json(price: 45000));
      expect(p.price, 45000.0);
      expect(p.price, isA<double>());
      expect(p.rating, 5.0);
      expect(p.coverImage, 'a.jpg');
    });

    test('double price is kept', () {
      expect(Product.fromJson(_json(price: 39999.5)).price, 39999.5);
    });

    test('toJson -> fromJson roundtrip', () {
      final p = Product.fromJson(_json());
      final copy = Product.fromJson(p.toJson());
      expect(copy.title, p.title);
      expect(copy.images, p.images);
    });
  });

  test('formatPrice groups thousands', () {
    expect(formatPrice(45000), '45\u00A0000\u00A0₸');
    expect(formatPrice(1250000), '1\u00A0250\u00A0000\u00A0₸');
  });

  test('pluralMonths', () {
    expect(pluralMonths(1), '1 месяц');
    expect(pluralMonths(3), '3 месяца');
    expect(pluralMonths(5), '5 месяцев');
    expect(pluralMonths(11), '11 месяцев');
  });

  group('Kill App & Restart simulation', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('cart is restored by a fresh provider', () async {
      final prefs = await SharedPreferences.getInstance();
      final product = Product.fromJson(_json());

      final cart = CartProvider(StorageService(prefs))
        ..add(product)
        ..increment(product.id);
      expect(cart.count, 1);
      await Future<void>.delayed(Duration.zero);

      // "Перезапуск": новый провайдер читает тот же диск.
      final restored = CartProvider(StorageService(prefs));
      expect(restored.count, 1);
      expect(restored.items.first.months, 2);
      expect(restored.totalPrice, 90000);
    });

    test('favorites are restored by a fresh provider', () async {
      final prefs = await SharedPreferences.getInstance();
      FavoritesProvider(StorageService(prefs)).toggle(Product.fromJson(_json()));
      await Future<void>.delayed(Duration.zero);

      expect(FavoritesProvider(StorageService(prefs)).isFavorite(1), isTrue);
    });
  });
}
