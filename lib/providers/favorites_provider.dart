import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

/// Закладки (избранные курсы). Сохраняются целиком, чтобы
/// список был виден даже без интернета.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(StorageService storage) : _storage = storage {
    for (final p in storage.readFavorites()) {
      _items[p.id] = p;
    }
  }

  final StorageService _storage;
  final Map<int, Product> _items = <int, Product>{};

  List<Product> get items => List<Product>.unmodifiable(_items.values);
  int get count => _items.length;

  bool isFavorite(int productId) => _items.containsKey(productId);

  Product? findById(int productId) => _items[productId];

  void toggle(Product product) {
    if (_items.containsKey(product.id)) {
      _items.remove(product.id);
    } else {
      _items[product.id] = product;
    }
    notifyListeners();
    _storage.saveFavorites(_items.values.toList());
  }
}
