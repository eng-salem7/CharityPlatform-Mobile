import '../core/firebase/firestore_service.dart';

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
  /// Legacy integer id used by the UI (stable per Firebase UID).
  final int id;

  /// Firestore document id (`users/{uid}`) — null for legacy data.
  final String? docId;

  /// Firebase Auth UID.
  final String? uid;
  final String fullName;
  final String email;
  final String? phone;
  final String? address;
  final DateTime? dateOfBirth;
  final String? profileImage;
  final UserRole role;
  final DateTime? createdAt;
  final String? token;

  /// Firebase Storage download URLs of the ID documents uploaded at
  /// registration (kept for the charity/admin verification flow).
  final String? idFrontImageUrl;
  final String? idBackImageUrl;
  final String? selfieImageUrl;

  UserModel({
    required this.id,
    this.docId,
    this.uid,
    required this.fullName,
    required this.email,
    this.phone,
    this.address,
    this.dateOfBirth,
    this.profileImage,
    required this.role,
    this.createdAt,
    this.token,
    this.idFrontImageUrl,
    this.idBackImageUrl,
    this.selfieImageUrl,
  });

  /// The profile image is stored as a Firebase Storage download URL (or a
  /// base64 data URI for locally cached images), so it is used as-is.
  String? get fullProfileImageUrl => profileImage;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: FirestoreService.parseInt(json['id'] ?? json['userId']),
      docId: json['docId'] as String?,
      uid: json['uid'] as String?,
      fullName: json['fullName'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      dateOfBirth: FirestoreService.parseDate(json['dateOfBirth']),
      profileImage: json['profileImage'],
      role: UserRole.fromString(json['role'] ?? 'Donor'),
      createdAt: FirestoreService.parseDate(json['createdAt']),
      token: json['token'],
      idFrontImageUrl: json['idFrontImageUrl'],
      idBackImageUrl: json['idBackImageUrl'],
      selfieImageUrl: json['selfieImageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'profileImage': profileImage,
      'role': role.toApiString(),
      'createdAt': createdAt?.toIso8601String(),
      'token': token,
      'idFrontImageUrl': idFrontImageUrl,
      'idBackImageUrl': idBackImageUrl,
      'selfieImageUrl': selfieImageUrl,
    };
  }

  UserModel copyWith({
    int? id,
    String? docId,
    String? uid,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    String? profileImage,
    UserRole? role,
    DateTime? createdAt,
    String? token,
    String? idFrontImageUrl,
    String? idBackImageUrl,
    String? selfieImageUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      docId: docId ?? this.docId,
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      profileImage: profileImage ?? this.profileImage,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      token: token ?? this.token,
      idFrontImageUrl: idFrontImageUrl ?? this.idFrontImageUrl,
      idBackImageUrl: idBackImageUrl ?? this.idBackImageUrl,
      selfieImageUrl: selfieImageUrl ?? this.selfieImageUrl,
    );
  }
}
