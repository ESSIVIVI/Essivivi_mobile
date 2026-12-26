class Drink {
  const Drink({
    required this.id,
    required this.name,
    required this.drinkType,
    required this.price,
    required this.isAvailable,
    required this.stockQuantity,
    this.description = '',
  });

  final int id;
  final String name;
  final String drinkType;
  final double price;
  final bool isAvailable;
  final int stockQuantity;
  final String description;

  factory Drink.fromJson(Map<String, dynamic> json) {
    return Drink(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      drinkType: (json['drink_type'] as String?) ?? 'autre',
      description: (json['description'] as String?) ?? '',
      price: _toDouble(json['price']),
      isAvailable: json['is_available'] == true,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
    );
  }

  String get typeLabel => switch (drinkType) {
        'eau' => 'Eau',
        'jus' => 'Jus',
        'soda' => 'Soda',
        'biere' => 'Bière',
        'boisson_energisante' => 'Boisson énergisante',
        _ => 'Autre',
      };
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}
