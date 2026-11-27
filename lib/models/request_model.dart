import '../core/firebase/firestore_service.dart';

enum RequestStatus {
  pending,
  accepted,
  rejected,
  completed,
  cancelled;

  static RequestStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return RequestStatus.pending;
      case 'accepted':
        return RequestStatus.accepted;
      case 'rejected':
        return RequestStatus.rejected;
      case 'completed':
        return RequestStatus.completed;
      case 'cancelled':
        return RequestStatus.cancelled;
      default:
        return RequestStatus.pending;
    }
  }

  String toApiString() {
    switch (this) {
      case RequestStatus.pending:
        return 'Pending';
      case RequestStatus.accepted:
        return 'Accepted';
      case RequestStatus.rejected:
        return 'Rejected';
      case RequestStatus.completed:
        return 'Completed';
      case RequestStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class RequestModel {
  final int id;

  /// Firestore document id — null for legacy data.
  final String? docId;
  final int donationId;
  final String donationProductName;
  final int beneficiaryId;
  final String beneficiaryName;

  /// Firebase Auth UIDs of the two parties — used by the Firestore
  /// security rules to prove who may read / update a request.
  final String? beneficiaryUid;
  final String? donorUid;
  final String? beneficiaryPhone;
  final String? donorName;
  final String? donorPhone;
  final String? pickupLocation;
  final DateTime? pickupTime;
  final DateTime requestDate;
  final RequestStatus status;
  final String? notes;
  final DateTime createdAt;

  RequestModel({
    required this.id,
    this.docId,
    required this.donationId,
    this.donationProductName = '',
    required this.beneficiaryId,
    this.beneficiaryName = '',
    this.beneficiaryUid,
    this.donorUid,
    this.beneficiaryPhone,
    this.donorName,
    this.donorPhone,
    this.pickupLocation,
    this.pickupTime,
    required this.requestDate,
    this.status = RequestStatus.pending,
    this.notes,
    required this.createdAt,
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: FirestoreService.parseInt(json['id']),
      docId: json['docId'] as String?,
      donationId: FirestoreService.parseInt(json['donationId']),
      donationProductName:
          json['donationProductName'] ?? json['productName'] ?? '',
      beneficiaryId: FirestoreService.parseInt(json['beneficiaryId']),
      beneficiaryName: json['beneficiaryName'] ?? '',
      beneficiaryUid: json['beneficiaryUid'] as String?,
      donorUid: json['donorUid'] as String?,
      beneficiaryPhone: json['beneficiaryPhone'],
      donorName: json['donorName'],
      donorPhone: json['donorPhone'],
      pickupLocation: json['pickupLocation'],
      pickupTime: FirestoreService.parseDate(json['pickupTime']),
      requestDate: FirestoreService.parseDateOrNow(json['requestDate']),
      status: RequestStatus.fromString(json['status']),
      notes: json['notes'],
      createdAt: FirestoreService.parseDateOrNow(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donationId': donationId,
      'donationProductName': donationProductName,
      'beneficiaryId': beneficiaryId,
      'beneficiaryName': beneficiaryName,
      'beneficiaryUid': beneficiaryUid,
      'donorUid': donorUid,
      'beneficiaryPhone': beneficiaryPhone,
      'donorName': donorName,
      'donorPhone': donorPhone,
      'pickupLocation': pickupLocation,
      'pickupTime': pickupTime?.toIso8601String(),
      'requestDate': requestDate.toIso8601String(),
      'status': status.toApiString(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
