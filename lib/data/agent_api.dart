import 'api_client.dart';

class AgentStats {
  const AgentStats({
    required this.deliveriesCount,
    required this.amountCollected,
    required this.unpaidAmount,
  });

  final int deliveriesCount;
  final double amountCollected;
  final double unpaidAmount;

  factory AgentStats.fromJson(Map<String, dynamic> json) {
    return AgentStats(
      deliveriesCount: (json['deliveries_count'] as num?)?.toInt() ?? 0,
      amountCollected: _toDouble(json['amount_collected']),
      unpaidAmount: _toDouble(json['unpaid_amount']),
    );
  }
}

class AgentApi {
  AgentApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AgentStats> myStats({required String token}) async {
    final json = await _client.get('/agents/me/stats', token: token);
    return AgentStats.fromJson(json);
  }

  Future<String> myServiceStatus({required String token}) async {
    final json = await _client.get('/agents/me/service-status', token: token);
    return (json['availability'] as String?) ?? 'hors_service';
  }

  Future<void> setServiceStatus({
    required String token,
    required String availability,
  }) async {
    await _client.patch(
      '/agents/me/service-status',
      token: token,
      body: {'availability': availability},
    );
  }
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
