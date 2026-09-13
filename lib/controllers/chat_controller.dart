import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_service.dart';
import '../models/chat_message_model.dart';

class ChatController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ChatMessageModel> _messages = [];
  List<ChatConversationModel> _conversations = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;
  int _unreadCount = 0;

  Timer? _pollingTimer;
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

  void startPolling(int requestId) {
    _activeRequestId = requestId;
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (_activeRequestId != null) {
        fetchMessages(_activeRequestId!, silent: true);
      }
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _activeRequestId = null;
  }

  Future<void> fetchMessages(int requestId, {bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await _apiService.get('${ApiConstants.chatRequest}/$requestId');
      if (response.isSuccess && response.data is List) {
        final newMessages = (response.data as List)
            .map((item) => ChatMessageModel.fromJson(item))
            .toList();

        // Only notify listeners if count or items changed
        if (_messages.length != newMessages.length ||
            (_messages.isNotEmpty && newMessages.isNotEmpty && _messages.last.id != newMessages.last.id)) {
          _messages = newMessages;
          notifyListeners();
        } else if (!silent) {
          _messages = newMessages;
          notifyListeners();
        }
      } else {
        if (!silent) _errorMessage = response.errorMessage;
      }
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
      final body = <String, dynamic>{
        'requestId': requestId,
        'content': content?.trim(),
        'messageType': isViewOnce ? 'view_once' : messageType,
        'mediaData': mediaData,
        'isViewOnce': isViewOnce,
        'duration': duration,
      };

      final response = await _apiService.post(ApiConstants.chatSend, body);
      if (response.isSuccess && response.data != null) {
        final sentMsg = ChatMessageModel.fromJson(response.data);
        _messages.add(sentMsg);
        _isSending = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر إرسال الرسالة';
        _isSending = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء إرسال الرسالة: $e';
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> openViewOnce(int messageId) async {
    try {
      // Optimistic update in UI
      final index = _messages.indexWhere((m) => m.id == messageId);
      if (index != -1) {
        _messages[index].isOpened = true;
        notifyListeners();
      }

      await _apiService.post('${ApiConstants.chatOpenViewOnce}/$messageId', {});
    } catch (_) {}
  }

  Future<void> fetchConversations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.chatConversations);
      if (response.isSuccess && response.data is List) {
        _conversations = (response.data as List)
            .map((item) => ChatConversationModel.fromJson(item))
            .toList();
      } else {
        _errorMessage = response.errorMessage;
      }
    } catch (e) {
      _errorMessage = 'خطأ في جلب المحادثات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUnreadCount() async {
    try {
      final response = await _apiService.get(ApiConstants.chatUnreadCount);
      if (response.isSuccess && response.data != null) {
        _unreadCount = response.data['count'] ?? 0;
        notifyListeners();
      }
    } catch (_) {}
  }
}
