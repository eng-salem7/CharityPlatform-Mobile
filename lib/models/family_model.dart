import '../core/firebase/firestore_service.dart';

class FamilyModel {
  final int id;

  /// Firestore document id — null for legacy data.
  final String? docId;
  final int charityOrganizationId;

  /// Firebase Auth UID of the charity user who owns this family — used
  /// by the Firestore security rules (the integer
  /// [charityOrganizationId] alone cannot be compared with
  /// `request.auth.uid` in rules).
  final String? charityUid;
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
    this.docId,
    required this.charityOrganizationId,
    this.charityUid,
    required this.familyName,
    this.membersCount = 1,
    this.phone,
    this.address,
    this.idCardFrontImage,
    this.idCardBackImage,
    this.status = 'Active',
    this.createdAt,
  });

  /// ID images are stored as Firebase Storage download URLs, used as-is.
  String? get fullFrontImageUrl => idCardFrontImage;
  String? get fullBackImageUrl => idCardBackImage;

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: FirestoreService.parseInt(json['id']),
      docId: json['docId'] as String?,
      charityOrganizationId:
          FirestoreService.parseInt(json['charityOrganizationId']),
      charityUid: json['charityUid'] as String?,
      familyName: json['familyName'] ?? '',
      membersCount: FirestoreService.parseInt(json['membersCount'], 1),
      phone: json['phone'],
      address: json['address'],
      idCardFrontImage: json['idCardFrontImage'],
      idCardBackImage: json['idCardBackImage'],
      status: json['status'] ?? 'Active',
      createdAt: FirestoreService.parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'charityOrganizationId': charityOrganizationId,
      'charityUid': charityUid,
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
