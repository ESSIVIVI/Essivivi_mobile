import 'api_client.dart';
import 'orders_models.dart';

class OrdersApi {
  OrdersApi({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Order>> listOrders({required String token, String? status}) async {
    final query = status == null ? '' : '?status=$status';
    final json = await _client.get('/orders$query', token: token);
    final items = _extractList(json);
    return items
        .whereType<Map<String, dynamic>>()
        .map(Order.fromJson)
        .toList();
  }

  Future<List<Order>> myDeliveries({required String token, String? status}) async {
    final query = status == null ? '' : '?status=$status';
    final json = await _client.get('/deliveries/mine$query', token: token);
    final items = _extractList(json);
    return items
        .whereType<Map<String, dynamic>>()
        .map(Order.fromJson)
        .toList();
  }

  Future<Order> createOrder({
    required String token,
    required int deliveryPointId,
    required List<Map<String, int>> items,
  }) async {
    final json = await _client.post(
      '/orders',
      token: token,
      body: {
        'delivery_point_id': deliveryPointId,
        'items': items,
      },
    );
    return Order.fromJson(json);
  }

  Future<void> declarePayment({
    required String token,
    required int orderId,
    required double amount,
    required String method,
    String reference = '',
  }) async {
    await _client.post(
      '/orders/$orderId/payments',
      token: token,
      body: {
        'amount': amount,
        'method': method,
        'reference': reference,
      },
    );
  }

  Future<Order> deliverOrder({
    required String token,
    required int orderId,
    required String code,
    required double latitude,
    required double longitude,
  }) async {
    final json = await _client.post(
      '/orders/$orderId/deliver',
      token: token,
      body: {
        'code': code,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
    return Order.fromJson(json);
  }

  Future<void> failDelivery({
    required String token,
    required int orderId,
    required String reason,
  }) async {
    await _client.post(
      '/orders/$orderId/delivery-failed',
      token: token,
      body: {'reason': reason},
    );
  }
}

List<dynamic> _extractList(Map<String, dynamic> json) {
  final data = json['data'];
  if (data is List) return data;
  final results = json['results'];
  if (results is List) return results;
  return const [];
}
