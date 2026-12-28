import 'api_client.dart';

class AgentStats {
  const AgentStats({
    required this.deliveriesCount,
    required this.delivered,
    required this.inProgress,
    required this.amountCollected,
    required this.payoutAmount,
    required this.payoutStatus,
  });

  final int deliveriesCount;
  final int delivered;
  final int inProgress;
  final double amountCollected;
  final double payoutAmount;
  final String payoutStatus;

  factory AgentStats.fromJson(Map<String, dynamic> json) {
    final payout = json['payout'];
    return AgentStats(
      deliveriesCount: (json['total_deliveries'] as num?)?.toInt() ?? 0,
      delivered: (json['delivered'] as num?)?.toInt() ?? 0,
      inProgress: (json['in_progress'] as num?)?.toInt() ?? 0,
      amountCollected: _toDouble(json['total_sales_amount']),
      payoutAmount: payout is Map<String, dynamic> ? _toDouble(payout['amount']) : 0,
      payoutStatus: payout is Map<String, dynamic> ? (payout['status'] as String? ?? '') : '',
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

  /// GET /agents/{id} renvoie le profil agent (id = id utilisateur).
  Future<String> myServiceStatus({
    required String token,
    required int userId,
  }) async {
    final json = await _client.get('/agents/$userId', token: token);
    return (json['availability'] as String?) ?? 'hors_service';
  }

  /// PUT /agents/me/service-status : 'dispo' ou 'hors_service'.
  Future<String> setServiceStatus({
    required String token,
    required String availability,
  }) async {
    final json = await _client.put(
      '/agents/me/service-status',
      token: token,
      body: {'availability': availability},
    );
    return (json['availability'] as String?) ?? availability;
  }
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
