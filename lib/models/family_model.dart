import '../core/constants/api_constants.dart';

class FamilyModel {
  final int id;
  final int charityOrganizationId;
  final String familyName;
  final int membersCount;
  final String? phone;
  final String? address;
  final String? idCardFrontImage;
  final String? idCardBackImage;
  final String status;
  final DateTime? createdAt;

  FamilyModel({
    required this.id,
    required this.charityOrganizationId,
    required this.familyName,
    this.membersCount = 1,
    this.phone,
    this.address,
    this.idCardFrontImage,
    this.idCardBackImage,
    this.status = 'Active',
    this.createdAt,
  });

  String? get fullFrontImageUrl => _resolveImageUrl(idCardFrontImage);
  String? get fullBackImageUrl => _resolveImageUrl(idCardBackImage);

  static String? _resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://') || path.startsWith('data:image')) {
      return path;
    }
    if (path.startsWith('/')) {
      final baseHost = ApiConstants.baseUrl.replaceAll('/api', '');
      return '$baseHost$path';
    }
    return path;
  }

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: json['id'] ?? 0,
      charityOrganizationId: json['charityOrganizationId'] ?? 0,
      familyName: json['familyName'] ?? '',
      membersCount: json['membersCount'] ?? 1,
      phone: json['phone'],
      address: json['address'],
      idCardFrontImage: json['idCardFrontImage'],
      idCardBackImage: json['idCardBackImage'],
      status: json['status'] ?? 'Active',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'charityOrganizationId': charityOrganizationId,
      'familyName': familyName,
      'membersCount': membersCount,
      'phone': phone,
      'address': address,
      'idCardFrontImage': idCardFrontImage,
      'idCardBackImage': idCardBackImage,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
