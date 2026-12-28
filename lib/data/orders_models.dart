class OrderItem {
  const OrderItem({
    required this.drinkId,
    required this.drinkName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final int drinkId;
  final String drinkName;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      drinkId: (json['drink_id'] as num?)?.toInt() ?? 0,
      drinkName: (json['drink_name'] as String?) ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: _toDouble(json['unit_price']),
      lineTotal: _toDouble(json['line_total']),
    );
  }
}

class Order {
  const Order({
    required this.id,
    required this.type,
    required this.status,
    required this.clientName,
    required this.total,
    required this.amountPaid,
    required this.remaining,
    required this.paymentStatus,
    required this.items,
    this.deliveryAddress = '',
    this.deliveryCode,
    this.latitude,
    this.longitude,
    this.createdAt,
  });

  final int id;
  final String type;
  final String status;
  final String clientName;
  final double total;
  final double amountPaid;
  final double remaining;
  final String paymentStatus;
  final List<OrderItem> items;
  final String deliveryAddress;
  final String? deliveryCode;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(OrderItem.fromJson)
        .toList();
    return Order(
      id: (json['id'] as num?)?.toInt() ?? 0,
      type: (json['type'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      clientName: (json['client_name'] as String?) ?? '',
      total: _toDouble(json['total']),
      amountPaid: _toDouble(json['amount_paid']),
      remaining: _toDouble(json['remaining']),
      paymentStatus: (json['payment_status'] as String?) ?? '',
      items: items,
      deliveryAddress: (json['delivery_address'] as String?) ?? '',
      deliveryCode: json['delivery_code'] as String?,
      latitude: json['latitude'] == null ? null : _toDouble(json['latitude']),
      longitude: json['longitude'] == null ? null : _toDouble(json['longitude']),
      createdAt: DateTime.tryParse((json['created_at'] as String?) ?? ''),
    );
  }

  String get statusLabel => switch (status) {
        'en_attente' => 'En attente',
        'payee' => 'Payée',
        'acceptee' => 'Acceptée',
        'livree' => 'Livrée',
        'annulee' => 'Annulée',
        'terminee' => 'Terminée',
        _ => status,
      };

  String get paymentStatusLabel => switch (paymentStatus) {
        'impayee' => 'Impayée',
        'partiellement_payee' => 'Partiellement payée',
        'soldee' => 'Soldée',
        _ => paymentStatus,
      };
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
