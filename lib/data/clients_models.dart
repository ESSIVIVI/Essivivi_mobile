class DeliveryPoint {
  const DeliveryPoint({
    required this.id,
    required this.label,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
  });

  final int id;
  final String label;
  final String address;
  final double latitude;
  final double longitude;
  final bool isDefault;

  factory DeliveryPoint.fromJson(Map<String, dynamic> json) {
    return DeliveryPoint(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: (json['label'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      isDefault: json['is_default'] == true,
    );
  }
}

class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.businessName,
    required this.managerName,
    required this.establishmentType,
    required this.address,
    required this.deliveryPoints,
  });

  final int id;
  final String businessName;
  final String managerName;
  final String establishmentType;
  final String address;
  final List<DeliveryPoint> deliveryPoints;

  factory ClientProfile.fromJson(Map<String, dynamic> json) {
    final points = (json['delivery_points'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DeliveryPoint.fromJson)
        .toList();
    return ClientProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      businessName: (json['business_name'] as String?) ?? '',
      managerName: (json['manager_name'] as String?) ?? '',
      establishmentType: (json['establishment_type'] as String?) ?? 'autre',
      address: (json['address'] as String?) ?? '',
      deliveryPoints: points,
    );
  }

  DeliveryPoint? get defaultPoint {
    for (final p in deliveryPoints) {
      if (p.isDefault) return p;
    }
    return deliveryPoints.isEmpty ? null : deliveryPoints.first;
  }
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
