import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/firebase/firestore_service.dart';
import '../models/chat_message_model.dart';
import '../models/request_model.dart';

/// Chat backed by Firestore: one `chats/{requestId}/messages` subcollection
/// per donation request. Messages are delivered live through a Firestore
/// snapshot listener (replacing the old 2-second HTTP polling), and media
/// is uploaded to Firebase Storage under `chats/{requestId}/{messageId}/`.
class ChatController extends ChangeNotifier {
  List<ChatMessageModel> _messages = [];
  List<ChatConversationModel> _conversations = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;
  int _unreadCount = 0;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  int? _activeRequestId;

  List<ChatMessageModel> get messages => _messages;
  List<ChatConversationModel> get conversations => _conversations;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _unreadCount;

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }

  CollectionReference<Map<String, dynamic>> _messagesRef(int requestId) =>
      FirestoreService.db
          .collection('chats')
          .doc('request_$requestId')
          .collection('messages');

  Future<int?> _myIntId() => FirestoreService.currentUserIntId();

  ChatMessageModel _fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    int? myIntId,
  ) {
    final data = Map<String, dynamic>.from(doc.data() ?? {});
    data['docId'] = doc.id;
    final senderUid = data['senderUid'] as String?;
    final isMe = (senderUid != null &&
            senderUid == FirestoreService.currentUid) ||
        (myIntId != null &&
            FirestoreService.parseInt(data['senderId']) == myIntId);
    data['isMe'] = isMe;
    return ChatMessageModel.fromJson(data);
  }

  /// Starts the live Firestore listener for a request's chat (kept the
  /// old `startPolling` name so the views do not change).
  void startPolling(int requestId) {
    _activeRequestId = requestId;
    _subscription?.cancel();
    _subscription = _messagesRef(requestId)
        .orderBy('createdAt')
        .snapshots()
        .listen((snap) async {
      final myId = await _myIntId();
      final newMessages =
          snap.docs.map((doc) => _fromDoc(doc, myId)).toList();
      if (_messages.length != newMessages.length ||
          (_messages.isNotEmpty &&
              newMessages.isNotEmpty &&
              _messages.last.id != newMessages.last.id)) {
        _messages = newMessages;
        notifyListeners();
      }
    }, onError: (Object e) {
      _errorMessage = 'خطأ في جلب الرسائل: $e';
      notifyListeners();
    });
    fetchMessages(requestId, silent: true);
  }

  void stopPolling() {
    _subscription?.cancel();
    _subscription = null;
    _activeRequestId = null;
  }

  Future<void> fetchMessages(int requestId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final myId = await _myIntId();
      final snap =
          await _messagesRef(requestId).orderBy('createdAt').get();
      _messages = snap.docs.map((doc) => _fromDoc(doc, myId)).toList();
      if (!silent) notifyListeners();
    } catch (e) {
      if (!silent) _errorMessage = 'خطأ في جلب الرسائل: $e';
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> sendMessage({
    required int requestId,
    String? content,
    String messageType = 'text',
    String? mediaData,
    bool isViewOnce = false,
    int? duration,
  }) async {
    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final myId = await _myIntId();
      final uid = FirestoreService.currentUid;
      String senderName = '';
      String? senderAvatar;
      if (uid != null) {
        final userDoc = await FirestoreService.db
            .collection('users')
            .doc(uid)
            .get();
        senderName = userDoc.data()?['fullName'] as String? ?? '';
        senderAvatar = userDoc.data()?['profileImage'] as String?;
      }

      // The other party is the other side of the request.
      int receiverId = 0;
      String? donorUid;
      String? beneficiaryUid;
      final requestDoc = await FirestoreService.db
          .collection('requests')
          .where('id', isEqualTo: requestId)
          .limit(1)
          .get();
      if (requestDoc.docs.isNotEmpty) {
        final data = requestDoc.docs.first.data();
        final donorId = FirestoreService.parseInt(data['donorId']);
        final beneficiaryId =
            FirestoreService.parseInt(data['beneficiaryId']);
        receiverId = (myId == donorId) ? beneficiaryId : donorId;
        donorUid = data['donorUid'] as String?;
        beneficiaryUid = data['beneficiaryUid'] as String?;
      }

      // Stamp the chat document with the two participants so the
      // Firestore security rules can restrict this chat to them.
      // (Legacy chats without this document stay readable, see rules.)
      final participants = <String>{
        if (uid != null) uid,
        if (donorUid != null) donorUid,
        if (beneficiaryUid != null) beneficiaryUid,
      }.toList();
      if (participants.isNotEmpty) {
        await FirestoreService.db
            .collection('chats')
            .doc('request_$requestId')
            .set(
          {
            'requestId': requestId,
            'participantUids': participants,
            'updatedAt': DateTime.now().toIso8601String(),
          },
          SetOptions(merge: true),
        );
      }

      final messageId = FirestoreService.newIntId();
      String? mediaUrl;
      if (mediaData != null && mediaData.isNotEmpty) {
        final mime = mediaData.contains('data:')
            ? mediaData.split(';').first.replaceFirst('data:', '')
            : 'image/jpeg';
        final ext = mime.contains('video')
            ? 'mp4'
            : mime.contains('audio')
                ? 'm4a'
                : 'jpg';
        mediaUrl = await FirestoreService.uploadImage(
          storagePath: 'chats/request_$requestId/$messageId.$ext',
          base64Data: mediaData,
        );
        if (mediaUrl.isEmpty) mediaUrl = mediaData;
      }

      final message = ChatMessageModel(
        id: messageId,
        requestId: requestId,
        senderId: myId ?? 0,
        senderName: senderName,
        senderAvatar: senderAvatar,
        receiverId: receiverId,
        content: content?.trim(),
        messageType: isViewOnce ? 'view_once' : messageType,
        mediaUrl: mediaUrl,
        duration: duration,
        isViewOnce: isViewOnce,
        isOpened: false,
        isRead: false,
        createdAt: DateTime.now(),
        isMe: true,
        senderUid: uid,
      );
      await _messagesRef(requestId).add(message.toJson());
      _messages.add(message);
      _isSending = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'خطأ أثناء إرسال الرسالة: $e';
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> openViewOnce(int messageId) async {
    try {
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _messages[index].isOpened = true;
        notifyListeners();
      }
      if (_activeRequestId == null) return;
      final snap = await _messagesRef(_activeRequestId!)
          .where('id', isEqualTo: messageId)
          .limit(1)
          .get();
      for (final doc in snap.docs) {
        await doc.reference.update({'isOpened': true});
      }
    } catch (_) {}
  }

  Future<void> fetchConversations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final myId = await _myIntId();
      final requestsSnap = await FirestoreService.db
          .collection('requests')
          .orderBy('createdAt', descending: true)
          .get();
      final conversations = <ChatConversationModel>[];

      for (final reqDoc in requestsSnap.docs) {
        final reqData = Map<String, dynamic>.from(reqDoc.data());
        reqData['docId'] = reqDoc.id;
        final request = RequestModel.fromJson(reqData);
        final donorId = FirestoreService.parseInt(reqData['donorId']);
        final isMineAsDonor = myId != null && donorId == myId;
        final isMineAsBeneficiary =
            myId != null && request.beneficiaryId == myId;
        if (!isMineAsDonor && !isMineAsBeneficiary) continue;

        final otherUserId =
            isMineAsDonor ? request.beneficiaryId : donorId;
        String otherUserName = isMineAsDonor
            ? request.beneficiaryName
            : (request.donorName ?? '');
        String? otherUserAvatar;
        String? otherUserPhone;
        String otherUserRole = isMineAsDonor ? 'Beneficiary' : 'Donor';
        final userSnap = await FirestoreService.db
            .collection('users')
            .where('id', isEqualTo: otherUserId)
            .limit(1)
            .get();
        if (userSnap.docs.isNotEmpty) {
          final u = userSnap.docs.first.data();
          otherUserName = u['fullName'] as String? ?? otherUserName;
          otherUserAvatar = u['profileImage'] as String?;
          otherUserPhone = u['phone'] as String?;
          otherUserRole = u['role'] as String? ?? otherUserRole;
        }

        String donationTitle = request.donationProductName;
        final donationDocId = await FirestoreService.findDocId(
            'donations', request.donationId);
        if (donationDocId != null) {
          final donationDoc = await FirestoreService.db
              .collection('donations')
              .doc(donationDocId)
              .get();
          donationTitle = donationDoc.data()?['productName'] as String? ??
              donationTitle;
        }

        String? lastMessage;
        DateTime lastMessageTime = request.createdAt;
        int unread = 0;
        final messagesSnap = await _messagesRef(request.id)
            .orderBy('createdAt', descending: true)
            .limit(1)
            .get();
        if (messagesSnap.docs.isNotEmpty) {
          final m = messagesSnap.docs.first.data();
          lastMessage = m['content'] as String?;
          lastMessageTime =
              FirestoreService.parseDateOrNow(m['createdAt']);
        }
        final unreadSnap = await _messagesRef(request.id)
            .where('receiverId', isEqualTo: myId)
            .get();
        unread = unreadSnap.docs
            .where((d) => d.data()['isRead'] != true)
            .length;

        conversations.add(ChatConversationModel(
          requestId: request.id,
          donationId: request.donationId,
          donationTitle: donationTitle,
          requestStatus: request.status.toApiString(),
          otherUserId: otherUserId,
          otherUserName: otherUserName,
          otherUserAvatar: otherUserAvatar,
          otherUserPhone: otherUserPhone,
          otherUserRole: otherUserRole,
          lastMessage: lastMessage,
          lastMessageTime: lastMessageTime,
          unreadCount: unread,
        ));
      }

      _conversations = conversations;
    } catch (e) {
      _errorMessage = 'خطأ في جلب المحادثات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUnreadCount() async {
    try {
      final myId = await _myIntId();
      if (myId == null) {
        _unreadCount = 0;
        return;
      }
      final groupSnap = await FirestoreService.db
          .collectionGroup('messages')
          .where('receiverId', isEqualTo: myId)
          .get();
      _unreadCount =
          groupSnap.docs.where((d) => d.data()['isRead'] != true).length;
      notifyListeners();
    } catch (_) {}
  }
}
