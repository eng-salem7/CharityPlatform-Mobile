import '../core/firebase/firestore_service.dart';

class NotificationModel {
  final int id;

  /// Firestore document id — null for legacy data.
  final String? docId;
  final int userId;

  /// Firebase Auth UID of the recipient (resolved from [userId] when
  /// the notification is created) — used by the Firestore security
  /// rules so only the recipient can read it.
  final String? recipientUid;
  final String title;
  final String message;
  final String type;
  final int? relatedId;
  final String? actionLocation;
  final String? contactPhone;
  bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    this.docId,
    required this.userId,
    this.recipientUid,
    required this.title,
    required this.message,
    this.type = 'General',
    this.relatedId,
    this.actionLocation,
    this.contactPhone,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: FirestoreService.parseInt(json['id']),
      docId: json['docId'] as String?,
      userId: FirestoreService.parseInt(json['userId']),
      recipientUid: json['recipientUid'] as String?,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'General',
      relatedId: json['relatedId'] is int
          ? json['relatedId'] as int
          : int.tryParse(json['relatedId']?.toString() ?? ''),
      actionLocation: json['actionLocation'],
      contactPhone: json['contactPhone'],
      isRead: json['isRead'] ?? false,
      createdAt: FirestoreService.parseDateOrNow(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'recipientUid': recipientUid,
      'title': title,
      'message': message,
      'type': type,
      'relatedId': relatedId,
      'actionLocation': actionLocation,
      'contactPhone': contactPhone,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
