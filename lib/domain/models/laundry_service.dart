class LaundryService {
  const LaundryService({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerKg,
    this.isPopular = false,
  });

  final String id;
  final String name;
  final String description;
  final int pricePerKg;
  final bool isPopular;

  LaundryService copyWith({
    String? id,
    String? name,
    String? description,
    int? pricePerKg,
    bool? isPopular,
  }) {
    return LaundryService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      isPopular: isPopular ?? this.isPopular,
    );
  }
}

class LaundryItemType {
  const LaundryItemType({required this.id, required this.label});

  final String id;
  final String label;

  LaundryItemType copyWith({String? id, String? label}) {
    return LaundryItemType(id: id ?? this.id, label: label ?? this.label);
  }
}
