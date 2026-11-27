import '../core/firebase/firestore_service.dart';

enum DonationStatus {
  available,
  reserved,
  delivered,
  cancelled;

  static DonationStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'available':
        return DonationStatus.available;
      case 'reserved':
        return DonationStatus.reserved;
      case 'delivered':
        return DonationStatus.delivered;
      case 'cancelled':
        return DonationStatus.cancelled;
      default:
        return DonationStatus.available;
    }
  }

  String toApiString() {
    switch (this) {
      case DonationStatus.available:
        return 'Available';
      case DonationStatus.reserved:
        return 'Reserved';
      case DonationStatus.delivered:
        return 'Delivered';
      case DonationStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class DonationImageModel {
  final int id;
  final int donationId;
  final String imageUrl;
  final bool isPrimary;
  final DateTime? createdAt;

  DonationImageModel({
    required this.id,
    required this.donationId,
    required this.imageUrl,
    this.isPrimary = false,
    this.createdAt,
  });

  /// Images are stored as Firebase Storage download URLs (or base64 data
  /// URIs for locally cached images), so the stored value is used as-is.
  String get fullImageUrl => imageUrl;

  factory DonationImageModel.fromJson(Map<String, dynamic> json) {
    return DonationImageModel(
      id: FirestoreService.parseInt(json['id']),
      donationId: FirestoreService.parseInt(json['donationId']),
      imageUrl: json['imageUrl'] ?? '',
      isPrimary: json['isPrimary'] ?? false,
      createdAt: FirestoreService.parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donationId': donationId,
      'imageUrl': imageUrl,
      'isPrimary': isPrimary,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}

class DonationModel {
  final int id;

  /// Firestore document id — null for legacy data.
  final String? docId;
  final String productName;
  final String? description;
  final int quantity;
  final DateTime? expiryDate;
  final String? pickupLocation;
  final DateTime? pickupTime;
  final DonationStatus status;
  final int donorId;
  final String donorName;

  /// Firebase Auth UID of the donor — used by the Firestore security
  /// rules to prove ownership (the legacy integer [donorId] alone
  /// cannot be compared with `request.auth.uid` in rules).
  final String? donorUid;
  final DateTime createdAt;
  final List<DonationImageModel> images;

  DonationModel({
    required this.id,
    this.docId,
    required this.productName,
    this.description,
    this.quantity = 1,
    this.expiryDate,
    this.pickupLocation,
    this.pickupTime,
    this.status = DonationStatus.available,
    required this.donorId,
    this.donorName = '',
    this.donorUid,
    required this.createdAt,
    this.images = const [],
  });

  factory DonationModel.fromJson(Map<String, dynamic> json) {
    var imagesList = <DonationImageModel>[];
    if (json['images'] != null && json['images'] is List) {
      imagesList = (json['images'] as List)
          .map((img) => DonationImageModel.fromJson(
              (img as Map).cast<String, dynamic>()))
          .toList();
    }

    return DonationModel(
      id: FirestoreService.parseInt(json['id']),
      docId: json['docId'] as String?,
      productName: json['productName'] ?? '',
      description: json['description'],
      quantity: FirestoreService.parseInt(json['quantity'], 1),
      expiryDate: FirestoreService.parseDate(json['expiryDate']),
      pickupLocation: json['pickupLocation'],
      pickupTime: FirestoreService.parseDate(json['pickupTime']),
      status: DonationStatus.fromString(json['status']),
      donorId: FirestoreService.parseInt(json['donorId']),
      donorName: json['donorName'] ?? '',
      donorUid: json['donorUid'] as String?,
      createdAt: FirestoreService.parseDateOrNow(json['createdAt']),
      images: imagesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productName': productName,
      'description': description,
      'quantity': quantity,
      'expiryDate': expiryDate?.toIso8601String(),
      'pickupLocation': pickupLocation,
      'pickupTime': pickupTime?.toIso8601String(),
      'status': status.toApiString(),
      'donorId': donorId,
      'donorName': donorName,
      'donorUid': donorUid,
      'createdAt': createdAt.toIso8601String(),
      'images': images.map((e) => e.toJson()).toList(),
    };
  }

  String get primaryImageUrl {
    if (images.isEmpty) return '';
    final primary = images.firstWhere(
      (img) => img.isPrimary,
      orElse: () => images.first,
    );
    return primary.fullImageUrl;
  }
}
