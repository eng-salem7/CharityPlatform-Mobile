import '../core/constants/api_constants.dart';

class ChatMessageModel {
  final int id;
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

  ChatMessageModel({
    required this.id,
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
  });

  String? get fullMediaUrl {
    if (mediaUrl == null || mediaUrl!.isEmpty) return null;
    if (mediaUrl!.startsWith('http://') ||
        mediaUrl!.startsWith('https://') ||
        mediaUrl!.startsWith('data:image')) {
      return mediaUrl;
    }
    if (mediaUrl!.startsWith('/')) {
      final baseHost = ApiConstants.baseUrl.replaceAll('/api', '');
      return '$baseHost$mediaUrl';
    }
    return mediaUrl;
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] ?? 0,
      requestId: json['requestId'] ?? 0,
      senderId: json['senderId'] ?? 0,
      senderName: json['senderName'] ?? '',
      senderAvatar: json['senderAvatar'],
      receiverId: json['receiverId'] ?? 0,
      content: json['content'],
      messageType: json['messageType'] ?? 'text',
      mediaUrl: json['mediaUrl'],
      duration: json['duration'],
      isViewOnce: json['isViewOnce'] ?? false,
      isOpened: json['isOpened'] ?? false,
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isMe: json['isMe'] ?? false,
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
      requestId: json['requestId'] ?? 0,
      donationId: json['donationId'] ?? 0,
      donationTitle: json['donationTitle'] ?? '',
      requestStatus: json['requestStatus'] ?? '',
      otherUserId: json['otherUserId'] ?? 0,
      otherUserName: json['otherUserName'] ?? '',
      otherUserAvatar: json['otherUserAvatar'],
      otherUserPhone: json['otherUserPhone'],
      otherUserRole: json['otherUserRole'] ?? '',
      lastMessage: json['lastMessage'],
      lastMessageTime: json['lastMessageTime'] != null
          ? DateTime.tryParse(json['lastMessageTime'].toString()) ?? DateTime.now()
          : DateTime.now(),
      unreadCount: json['unreadCount'] ?? 0,
    );
  }
}
