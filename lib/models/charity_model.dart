import '../core/firebase/firestore_service.dart';

class CharityModel {
  final int id;

  /// Firestore document id — null for legacy data.
  final String? docId;
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String licenseNumber;
  final String? description;
  final DateTime? createdAt;

  CharityModel({
    required this.id,
    this.docId,
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    required this.licenseNumber,
    this.description,
    this.createdAt,
  });

  factory CharityModel.fromJson(Map<String, dynamic> json) {
    return CharityModel(
      id: FirestoreService.parseInt(json['id']),
      docId: json['docId'] as String?,
      userId: FirestoreService.parseInt(json['userId']),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      licenseNumber: json['licenseNumber'] ?? '',
      description: json['description'],
      createdAt: FirestoreService.parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'licenseNumber': licenseNumber,
      'description': description,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
