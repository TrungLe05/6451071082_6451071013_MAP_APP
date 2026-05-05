// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserModel {
  final String id;
  final String lastName;
  final String firstName;
  final String username;
  final String email;
  final String phone;
  DateTime? dateOfBirth;
  String? gender;
  UserModel({
    required this.id,
    required this.lastName,
    required this.firstName,
    required this.username,
    required this.email,
    required this.phone,
    this.dateOfBirth,
    this.gender,
  });

  UserModel copyWith({
    String? id,
    String? lastName,
    String? firstName,
    String? username,
    String? email,
    String? phone,
    DateTime? dateOfBirth,
    String? gender,
  }) {
    return UserModel(
      id: id ?? this.id,
      lastName: lastName ?? this.lastName,
      firstName: firstName ?? this.firstName,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'lastName': lastName,
      'firstName': firstName,
      'username': username,
      'email': email,
      'phone': phone,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      lastName: map['lastName'] as String,
      firstName: map['firstName'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      dateOfBirth: map['dateOfBirth'] != null
          ? DateTime.parse(map['dateOfBirth'] as String)
          : null,
      gender: map["gender"] ?? "",
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
