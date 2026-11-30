/// A customer delivery address.
class Address {
  const Address({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.street,
    required this.city,
    this.note,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json['id'] as String? ?? '',
    fullName: json['fullName'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    street: json['street'] as String? ?? '',
    city: json['city'] as String? ?? '',
    note: json['note'] as String?,
  );

  final String id;
  final String fullName;
  final String phone;
  final String street;
  final String city;
  final String? note;

  String get summary => '$street, $city';

  String get fullAddress => note == null ? summary : '$summary ($note)';

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'phone': phone,
    'street': street,
    'city': city,
    'note': note,
  };
}
