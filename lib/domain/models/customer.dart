class Address {
  const Address({
    required this.id,
    required this.label,
    required this.detail,
  });

  final String id;
  final String label;
  final String detail;

  Address copyWith({String? id, String? label, String? detail}) {
    return Address(
      id: id ?? this.id,
      label: label ?? this.label,
      detail: detail ?? this.detail,
    );
  }
}

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.points,
    required this.address,
    this.email = '',
    this.phone = '',
  });

  final String id;
  final String name;
  final int points;
  final Address address;
  final String email;
  final String phone;

  Customer copyWith({
    String? id,
    String? name,
    int? points,
    Address? address,
    String? email,
    String? phone,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      points: points ?? this.points,
      address: address ?? this.address,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}
