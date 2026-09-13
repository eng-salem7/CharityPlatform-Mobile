class NotificationModel {
  final int id;
  final int userId;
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
    required this.userId,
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
      id: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'General',
      relatedId: json['relatedId'],
      actionLocation: json['actionLocation'],
      contactPhone: json['contactPhone'],
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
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
