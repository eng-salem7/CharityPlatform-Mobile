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
  final int donationId;
  final String donationProductName;
  final int beneficiaryId;
  final String beneficiaryName;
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
    required this.donationId,
    this.donationProductName = '',
    required this.beneficiaryId,
    this.beneficiaryName = '',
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
      id: json['id'] ?? 0,
      donationId: json['donationId'] ?? 0,
      donationProductName: json['donationProductName'] ?? json['productName'] ?? '',
      beneficiaryId: json['beneficiaryId'] ?? 0,
      beneficiaryName: json['beneficiaryName'] ?? '',
      beneficiaryPhone: json['beneficiaryPhone'],
      donorName: json['donorName'],
      donorPhone: json['donorPhone'],
      pickupLocation: json['pickupLocation'],
      pickupTime: json['pickupTime'] != null
          ? DateTime.tryParse(json['pickupTime'].toString())
          : null,
      requestDate: json['requestDate'] != null
          ? DateTime.parse(json['requestDate'].toString())
          : DateTime.now(),
      status: RequestStatus.fromString(json['status']),
      notes: json['notes'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'donationId': donationId,
      'donationProductName': donationProductName,
      'beneficiaryId': beneficiaryId,
      'beneficiaryName': beneficiaryName,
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
