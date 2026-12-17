import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';

/// 3 состояния UI: загрузка -> успех (лента) -> ошибка (с кнопкой Retry).
enum LoadStatus { initial, loading, success, error }

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._api);

  final ApiService _api;

  LoadStatus _status = LoadStatus.initial;
  List<Product> _products = <Product>[];
  String? _errorMessage;
  bool _isFetching = false;

  // Поиск с debounce + фильтр по категории
  static const Duration debounceDuration = Duration(milliseconds: 400);
  Timer? _debounce;
  String _query = '';
  String? _category;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  String? get selectedCategory => _category;
  List<Product> get allProducts => List<Product>.unmodifiable(_products);

  List<String> get categories =>
      <String>{for (final p in _products) p.category}.toList();

  List<Product> get visibleProducts {
    final q = _query.trim().toLowerCase();
    return _products.where((Product p) {
      final matchesCategory = _category == null || p.category == _category;
      final matchesQuery = q.isEmpty ||
          p.title.toLowerCase().contains(q) ||
          p.teacher.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.level.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Product? findById(int id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Первая загрузка / кнопка Retry: показывает спиннер.
  Future<void> fetchProducts() async {
    if (_isFetching) return;
    _isFetching = true;
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _api.fetchProducts();
      _status = LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.error;
    } catch (_) {
      _errorMessage = 'Что-то пошло не так. Попробуйте ещё раз.';
      _status = LoadStatus.error;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  /// Pull-to-Refresh: лента остаётся на экране, возвращает true при успехе.
  Future<bool> refresh() async {
    if (_isFetching) return false;
    _isFetching = true;
    try {
      _products = await _api.fetchProducts();
      _status = LoadStatus.success;
      _errorMessage = null;
      return true;
    } catch (_) {
      return false;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  /// Вызывается на каждое нажатие клавиши, но фильтрация
  /// применяется только через 400 мс после последнего ввода.
  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(debounceDuration, () {
      _query = value;
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    _query = '';
    notifyListeners();
  }

  void selectCategory(String? category) {
    _category = category;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _api.dispose();
    super.dispose();
  }
}
