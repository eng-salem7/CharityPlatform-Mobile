import '../core/constants/api_constants.dart';

enum UserRole {
  donor,
  beneficiary,
  charity,
  admin;

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'donor':
        return UserRole.donor;
      case 'beneficiary':
        return UserRole.beneficiary;
      case 'charity':
        return UserRole.charity;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.donor;
    }
  }

  String toApiString() {
    switch (this) {
      case UserRole.donor:
        return 'Donor';
      case UserRole.beneficiary:
        return 'Beneficiary';
      case UserRole.charity:
        return 'Charity';
      case UserRole.admin:
        return 'Admin';
    }
  }
}

class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? address;
  final DateTime? dateOfBirth;
  final String? profileImage;
  final UserRole role;
  final DateTime? createdAt;
  final String? token;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.address,
    this.dateOfBirth,
    this.profileImage,
    required this.role,
    this.createdAt,
    this.token,
  });

  String? get fullProfileImageUrl {
    if (profileImage == null || profileImage!.isEmpty) return null;
    if (profileImage!.startsWith('http://') ||
        profileImage!.startsWith('https://') ||
        profileImage!.startsWith('data:image')) {
      return profileImage;
    }
    if (profileImage!.startsWith('/')) {
      final baseHost = ApiConstants.baseUrl.replaceAll('/api', '');
      return '$baseHost$profileImage';
    }
    return profileImage;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['userId'] ?? 0,
      fullName: json['fullName'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.tryParse(json['dateOfBirth'].toString())
          : null,
      profileImage: json['profileImage'],
      role: UserRole.fromString(json['role'] ?? 'Donor'),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'profileImage': profileImage,
      'role': role.toApiString(),
      'createdAt': createdAt?.toIso8601String(),
      'token': token,
    };
  }

  UserModel copyWith({
    int? id,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    String? profileImage,
    UserRole? role,
    DateTime? createdAt,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      profileImage: profileImage ?? this.profileImage,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      token: token ?? this.token,
    );
  }
}
