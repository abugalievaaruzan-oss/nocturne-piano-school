/// Адреса REST API. Данные лежат в публичном репозитории GitHub
/// (api/products.json) и раздаются облачными CDN по HTTPS.
/// Если первый адрес недоступен, ApiService пробует зеркало.
class ApiConfig {
  const ApiConfig._();

  static const String githubUser = 'abugalievaaruzan-oss';
  static const String repo = 'nocturne-piano-school';
  static const String branch = 'main';

  static const List<String> productEndpoints = <String>[
    'https://raw.githubusercontent.com/$githubUser/$repo/$branch/api/products.json',
    'https://cdn.jsdelivr.net/gh/$githubUser/$repo@$branch/api/products.json',
  ];

  static const Duration timeout = Duration(seconds: 12);
}
