import 'package:cloud_firestore/cloud_firestore.dart';

class AddressModel {
  final String id;
  final String city;
  final String ward;
  final String street;
  final String number;
  final bool isDefault;
  final double? latitude;
  final DateTime? createdAt;

  final double? longitude;
  AddressModel({
    required this.id,
    required this.city,
    required this.ward,
    required this.street,
    required this.number,
    required this.isDefault,
    this.latitude,
    this.longitude,
    this.createdAt,
  });
  factory AddressModel.fromMap(String id, Map<String, dynamic> map) {
    return AddressModel(
      id: id,
      city: map['city'] ?? '',
      ward: map['ward'] ?? '',
      street: map['street'] ?? '',
      number: map['number'] ?? '',
      isDefault: map['isDefault'] ?? false,
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'city': city,
      'ward': ward,
      'street': street,
      'number': number,
      'isDefault': isDefault,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': DateTime.now(),
    };
  }

  factory AddressModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AddressModel(
      id: doc.id,
      city: data['city'] ?? '',
      ward: data['ward'] ?? '',
      street: data['street'] ?? '',
      number: data['number'] ?? '',
      isDefault: data['isDefault'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }
  String get fullAddress => '$number $street, $ward, $city';
}
