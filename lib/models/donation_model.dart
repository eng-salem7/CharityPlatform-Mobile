import '../core/network/api_service.dart';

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

  String get fullImageUrl {
    if (imageUrl.isEmpty) return '';
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    if (imageUrl.startsWith('data:image') || !imageUrl.contains('/')) {
      return imageUrl; // Raw base64 or data URI
    }
    // Relative path on backend like /uploads/donations/xyz.jpg
    final serverRoot = ApiService().baseUrl.replaceAll(RegExp(r'/api/?$'), '');
    final cleanPath = imageUrl.startsWith('/') ? imageUrl : '/$imageUrl';
    return '$serverRoot$cleanPath';
  }

  factory DonationImageModel.fromJson(Map<String, dynamic> json) {
    return DonationImageModel(
      id: json['id'] ?? 0,
      donationId: json['donationId'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      isPrimary: json['isPrimary'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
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
  final String productName;
  final String? description;
  final int quantity;
  final DateTime? expiryDate;
  final String? pickupLocation;
  final DateTime? pickupTime;
  final DonationStatus status;
  final int donorId;
  final String donorName;
  final DateTime createdAt;
  final List<DonationImageModel> images;

  DonationModel({
    required this.id,
    required this.productName,
    this.description,
    this.quantity = 1,
    this.expiryDate,
    this.pickupLocation,
    this.pickupTime,
    this.status = DonationStatus.available,
    required this.donorId,
    this.donorName = '',
    required this.createdAt,
    this.images = const [],
  });

  factory DonationModel.fromJson(Map<String, dynamic> json) {
    var imagesList = <DonationImageModel>[];
    if (json['images'] != null && json['images'] is List) {
      imagesList = (json['images'] as List)
          .map((img) => DonationImageModel.fromJson(img))
          .toList();
    }

    return DonationModel(
      id: json['id'] ?? 0,
      productName: json['productName'] ?? '',
      description: json['description'],
      quantity: json['quantity'] ?? 1,
      expiryDate: json['expiryDate'] != null
          ? DateTime.tryParse(json['expiryDate'].toString())
          : null,
      pickupLocation: json['pickupLocation'],
      pickupTime: json['pickupTime'] != null
          ? DateTime.tryParse(json['pickupTime'].toString())
          : null,
      status: DonationStatus.fromString(json['status']),
      donorId: json['donorId'] ?? 0,
      donorName: json['donorName'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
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
