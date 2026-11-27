import '../core/firebase/firestore_service.dart';

class ChatMessageModel {
  final int id;

  /// Firestore document id — null for legacy data.
  final String? docId;
  final int requestId;
  final int senderId;
  final String senderName;
  final String? senderAvatar;
  final int receiverId;
  final String? content;
  final String messageType; // text, image, view_once, video, audio, sticker
  final String? mediaUrl;
  final int? duration;
  final bool isViewOnce;
  bool isOpened;
  final bool isRead;
  final DateTime createdAt;
  final bool isMe;

  /// Firebase Auth UID of the sender (used to compute [isMe]).
  final String? senderUid;

  ChatMessageModel({
    required this.id,
    this.docId,
    required this.requestId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.receiverId,
    this.content,
    this.messageType = 'text',
    this.mediaUrl,
    this.duration,
    this.isViewOnce = false,
    this.isOpened = false,
    this.isRead = false,
    required this.createdAt,
    required this.isMe,
    this.senderUid,
  });

  /// Media is stored as a Firebase Storage download URL (or a base64 data
  /// URI for locally cached media), so the stored value is used as-is.
  String? get fullMediaUrl => mediaUrl;

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: FirestoreService.parseInt(json['id']),
      docId: json['docId'] as String?,
      requestId: FirestoreService.parseInt(json['requestId']),
      senderId: FirestoreService.parseInt(json['senderId']),
      senderName: json['senderName'] ?? '',
      senderAvatar: json['senderAvatar'],
      receiverId: FirestoreService.parseInt(json['receiverId']),
      content: json['content'],
      messageType: json['messageType'] ?? 'text',
      mediaUrl: json['mediaUrl'],
      duration: json['duration'] is int
          ? json['duration'] as int
          : int.tryParse(json['duration']?.toString() ?? ''),
      isViewOnce: json['isViewOnce'] ?? false,
      isOpened: json['isOpened'] ?? false,
      isRead: json['isRead'] ?? false,
      createdAt: FirestoreService.parseDateOrNow(json['createdAt']),
      isMe: json['isMe'] ?? false,
      senderUid: json['senderUid'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requestId': requestId,
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'receiverId': receiverId,
      'content': content,
      'messageType': messageType,
      'mediaUrl': mediaUrl,
      'duration': duration,
      'isViewOnce': isViewOnce,
      'isOpened': isOpened,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
      'isMe': isMe,
      'senderUid': senderUid,
    };
  }
}

class ChatConversationModel {
  final int requestId;
  final int donationId;
  final String donationTitle;
  final String requestStatus;
  final int otherUserId;
  final String otherUserName;
  final String? otherUserAvatar;
  final String? otherUserPhone;
  final String otherUserRole;
  final String? lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatConversationModel({
    required this.requestId,
    required this.donationId,
    required this.donationTitle,
    required this.requestStatus,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserAvatar,
    this.otherUserPhone,
    required this.otherUserRole,
    this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    return ChatConversationModel(
      requestId: FirestoreService.parseInt(json['requestId']),
      donationId: FirestoreService.parseInt(json['donationId']),
      donationTitle: json['donationTitle'] ?? '',
      requestStatus: json['requestStatus'] ?? '',
      otherUserId: FirestoreService.parseInt(json['otherUserId']),
      otherUserName: json['otherUserName'] ?? '',
      otherUserAvatar: json['otherUserAvatar'],
      otherUserPhone: json['otherUserPhone'],
      otherUserRole: json['otherUserRole'] ?? '',
      lastMessage: json['lastMessage'],
      lastMessageTime:
          FirestoreService.parseDateOrNow(json['lastMessageTime']),
      unreadCount: FirestoreService.parseInt(json['unreadCount']),
    );
  }
}
