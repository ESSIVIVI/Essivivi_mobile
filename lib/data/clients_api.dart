import 'api_client.dart';
import 'clients_models.dart';

class ClientsApi {
  ClientsApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Pour un rôle client, le backend renvoie sa propre fiche.
  Future<ClientProfile?> myProfile({required String token}) async {
    final json = await _client.get('/clients', token: token);
    final items = _extractList(json);
    if (items.isEmpty) return null;
    final first = items.first;
    if (first is! Map<String, dynamic>) return null;
    return ClientProfile.fromJson(first);
  }
}

List<dynamic> _extractList(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is List) return data;
  final results = json['results'];
  if (results is List) return results;
  return const [];
}
