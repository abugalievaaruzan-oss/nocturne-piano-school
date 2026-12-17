import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

/// Глобальная "корзина" — список курсов, на которые ученик записывается.
/// Любое изменение сразу сохраняется на диск (jsonEncode), поэтому
/// после "Kill App & Restart" запись восстанавливается.
class CartProvider extends ChangeNotifier {
  CartProvider(StorageService storage) : _storage = storage {
    for (final item in storage.readCart()) {
      _items[item.product.id] = item;
    }
  }

  final StorageService _storage;
  final Map<int, CartItem> _items = <int, CartItem>{};

  List<CartItem> get items => List<CartItem>.unmodifiable(_items.values);

  /// Число курсов — показывается в бейдже на нижней навигации.
  int get count => _items.length;
  bool get isEmpty => _items.isEmpty;

  double get totalPrice =>
      _items.values.fold<double>(0, (double sum, CartItem i) => sum + i.total);

  bool contains(int productId) => _items.containsKey(productId);

  Product? findProduct(int productId) => _items[productId]?.product;

  void add(Product product) {
    if (_items.containsKey(product.id)) {
      increment(product.id);
      return;
    }
    _items[product.id] = CartItem(product: product);
    _persist();
  }

  void remove(int productId) {
    if (_items.remove(productId) != null) _persist();
  }

  void increment(int productId) {
    final item = _items[productId];
    if (item == null || item.months >= CartItem.maxMonths) return;
    _items[productId] = item.copyWith(months: item.months + 1);
    _persist();
  }

  void decrement(int productId) {
    final item = _items[productId];
    if (item == null) return;
    if (item.months <= 1) {
      remove(productId);
      return;
    }
    _items[productId] = item.copyWith(months: item.months - 1);
    _persist();
  }

  void clear() {
    _items.clear();
    _persist();
  }

  void _persist() {
    notifyListeners();
    _storage.saveCart(_items.values.toList());
  }
}
