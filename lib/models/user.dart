import 'address.dart';

/// Represents a logged-in demo customer.
class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final List<Address> addresses;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.addresses = const [],
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    List<Address>? addresses,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      addresses: addresses ?? this.addresses,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final rawAddresses = json['addresses'];
    final parsedAddresses = rawAddresses is List
        ? rawAddresses
            .whereType<Map<String, dynamic>>()
            .map(Address.fromJson)
            .toList()
        : <Address>[];

    return User(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      addresses: parsedAddresses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'addresses': addresses.map((a) => a.toJson()).toList(),
    };
  }
}
