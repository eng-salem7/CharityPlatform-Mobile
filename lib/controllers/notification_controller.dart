import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/firebase/firestore_service.dart';
import '../models/notification_model.dart';

/// Notifications backed by the `notifications` Firestore collection.
/// Only the signed-in user's notifications are fetched — by their
/// Firebase UID (`recipientUid`), which is also what the Firestore
/// security rules check, so the query is provably allowed by the rules.
/// (Documents created before `recipientUid` existed are not listed.)
class NotificationController extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  NotificationController() {
    fetchNotifications();
  }

  static NotificationModel _fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data() ?? {});
    data['docId'] = doc.id;
    return NotificationModel.fromJson(data);
  }

  Future<String?> _docIdFor(int notificationId) async {
    for (final n in _notifications) {
      if (n.id == notificationId && n.docId != null) return n.docId;
    }
    return FirestoreService.findDocId('notifications', notificationId);
  }

  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final uid = FirestoreService.currentUid;
      if (uid == null) {
        _notifications = [];
        _unreadCount = 0;
      } else {
        final snap = await FirestoreService.db
            .collection('notifications')
            .where('recipientUid', isEqualTo: uid)
            .orderBy('createdAt', descending: true)
            .get();
        _notifications = snap.docs.map(_fromDoc).toList();
        _unreadCount = _notifications.where((n) => !n.isRead).length;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1 && !_notifications[idx].isRead) {
      _notifications[idx].isRead = true;
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      notifyListeners();

      try {
        final docId = await _docIdFor(notificationId);
        if (docId != null) {
          await FirestoreService.db
              .collection('notifications')
              .doc(docId)
              .update({'isRead': true});
        }
      } catch (_) {}
    }
  }

  Future<void> markAllAsRead() async {
    for (var n in _notifications) {
      n.isRead = true;
    }
    _unreadCount = 0;
    notifyListeners();

    try {
      final batch = FirestoreService.db.batch();
      for (final n in _notifications) {
        final docId = await _docIdFor(n.id);
        if (docId != null) {
          batch.update(
            FirestoreService.db.collection('notifications').doc(docId),
            {'isRead': true},
          );
        }
      }
      await batch.commit();
    } catch (_) {}
  }

  Future<void> deleteNotification(int notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    _unreadCount = _notifications.where((n) => !n.isRead).length;
    notifyListeners();

    try {
      final docId = await _docIdFor(notificationId);
      if (docId != null) {
        await FirestoreService.db
            .collection('notifications')
            .doc(docId)
            .delete();
      }
    } catch (_) {}
  }
}
