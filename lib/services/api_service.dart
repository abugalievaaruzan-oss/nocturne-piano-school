import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';
import 'api_config.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Сетевой слой: асинхронные HTTP-запросы к облачному REST API.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// GET /api/products.json -> `List<Product>`
  Future<List<Product>> fetchProducts() async {
    ApiException? lastError;

    for (final url in ApiConfig.productEndpoints) {
      try {
        final response = await _client.get(
          Uri.parse(url),
          headers: const <String, String>{'Accept': 'application/json'},
        ).timeout(ApiConfig.timeout);

        if (response.statusCode != 200) {
          lastError = ApiException('Сервер ответил кодом ${response.statusCode}');
          continue;
        }

        // bodyBytes + utf8, чтобы кириллица всегда читалась корректно.
        final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
        final List<dynamic> rawList = decoded is Map<String, dynamic>
            ? (decoded['products'] as List<dynamic>? ?? const <dynamic>[])
            : decoded as List<dynamic>;

        return rawList
            .map((dynamic e) => Product.fromJson(e as Map<String, dynamic>))
            .toList();
      } on TimeoutException {
        lastError = const ApiException('Сервер не отвечает. Проверьте интернет.');
      } on FormatException {
        lastError = const ApiException('Получены некорректные данные.');
      } on TypeError {
        lastError = const ApiException('Неверный формат данных курса.');
      } catch (_) {
        lastError = const ApiException('Нет подключения к интернету.');
      }
    }

    throw lastError ?? const ApiException('Не удалось загрузить курсы.');
  }

  void dispose() => _client.close();
}
