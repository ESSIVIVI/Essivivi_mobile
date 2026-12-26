import 'api_client.dart';
import 'catalog_models.dart';

class CatalogApi {
  CatalogApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Drink>> listDrinks({String? token, String? type}) async {
    final query = type == null ? '' : '?type=$type';
    final json = await _client.get('/drinks$query', token: token);
    final items = _extractList(json);
    return items
        .whereType<Map<String, dynamic>>()
        .map(Drink.fromJson)
        .toList();
  }
}

List<dynamic> _extractList(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is List) return data;
  final results = json['results']; // au cas où pagination DRF
  if (results is List) return results;
  return const [];
}
