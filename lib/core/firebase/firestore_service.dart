import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Shared helpers for the Firebase backend.
///
/// Firestore schema used by this app:
///
/// * `users` — document id = Firebase Auth UID. Fields are the
///   [UserModel] JSON fields (`id` is a stable integer derived from the UID,
///   `role` is `Donor` / `Beneficiary` / `Charity` / `Admin`).
/// * `donations` — auto-id documents, one `DonationModel` JSON per document.
///   The donation images are embedded as a list of `DonationImageModel`
///   JSON objects whose `imageUrl` is a Firebase Storage download URL.
/// * `requests` — auto-id documents, one `RequestModel` JSON per document.
/// * `charities` — auto-id documents, one `CharityModel` JSON per document.
/// * `families` — auto-id documents, one `FamilyModel` JSON per document.
/// * `notifications` — auto-id documents, one `NotificationModel` JSON per
///   document. `userId` is the integer id of the recipient user.
/// * `distributions` — auto-id documents created when a charity distributes
///   a donation to a family: `{donationId, familyId, charityOrganizationId,
///   distributionNotes, createdAt}`.
/// * `chats/{requestId}/messages` — one subcollection per donation request;
///   each document is a `ChatMessageModel` JSON object. The message
///   `mediaUrl` is a Firebase Storage download URL when media was sent.
///
/// All documents also keep their legacy integer `id` field (used by the UI),
/// while the Firestore document id is exposed to the models as `docId`.
class FirestoreService {
  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;
  static FirebaseAuth get auth => FirebaseAuth.instance;

  static String? get currentUid => auth.currentUser?.uid;

  /// Parse a date stored either as a Firestore [Timestamp], a [DateTime],
  /// a millisecond epoch, or an ISO-8601 string (the legacy format).
  static DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is double) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    return DateTime.tryParse(value.toString());
  }

  static DateTime parseDateOrNow(dynamic value) =>
      parseDate(value) ?? DateTime.now();

  static int parseInt(dynamic value, [int fallback = 0]) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  /// A new unique integer id for a document (milliseconds since epoch).
  static int newIntId() => DateTime.now().millisecondsSinceEpoch;

  /// A stable positive integer id derived from a Firebase UID (FNV-1a hash),
  /// so the same user always gets the same integer id across logins.
  static int stableIntId(String uid) {
    var hash = 0x811c9dc5;
    for (final unit in uid.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF;
  }

  /// The integer `id` of the currently signed-in user, from `users/{uid}`.
  static Future<int?> currentUserIntId() async {
    final uid = currentUid;
    if (uid == null) return null;
    try {
      final doc = await db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return parseInt(doc.data()?['id']);
    } catch (_) {
      return null;
    }
  }

  /// Find a document id in [collection] by its legacy integer `id` field.
  static Future<String?> findDocId(String collection, int intId) async {
    try {
      final snap = await db
          .collection(collection)
          .where('id', isEqualTo: intId)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return snap.docs.first.id;
    } catch (_) {
      return null;
    }
  }

  /// Upload an image / media item to Firebase Storage and return its
  /// download URL.
  ///
  /// [base64Data] is a `data:<mime>;base64,...` string (the format the
  /// views already produce) or a plain base64 string; [filePath] is a
  /// local file path. An existing `http(s)` URL is returned unchanged.
  static Future<String> uploadImage({
    required String storagePath,
    String? filePath,
    String? base64Data,
  }) async {
    if (base64Data != null && base64Data.isNotEmpty) {
      if (base64Data.startsWith('http://') ||
          base64Data.startsWith('https://')) {
        return base64Data;
      }
      final mime = base64Data.contains('data:')
          ? base64Data.split(';').first.replaceFirst('data:', '')
          : 'image/jpeg';
      final raw = base64Data.contains(',')
          ? base64Data.split(',').last
          : base64Data;
      final bytes = base64Decode(raw.trim());
      final ref = storage.ref().child(storagePath);
      await ref.putData(bytes, SettableMetadata(contentType: mime));
      return ref.getDownloadURL();
    }
    if (filePath != null && filePath.isNotEmpty) {
      if (filePath.startsWith('http://') ||
          filePath.startsWith('https://')) {
        return filePath;
      }
      final ref = storage.ref().child(storagePath);
      await ref.putFile(File(filePath));
      return ref.getDownloadURL();
    }
    return '';
  }

  /// Create a notification document for a user (by integer user id).
  /// The recipient's Firebase UID is resolved from the `users`
  /// collection so the security rules can restrict reads to them.
  static Future<void> createNotification({
    required int userId,
    required String title,
    required String message,
    String type = 'General',
    int? relatedId,
    String? actionLocation,
    String? contactPhone,
  }) async {
    try {
      String? recipientUid;
      try {
        final userSnap = await db
            .collection('users')
            .where('id', isEqualTo: userId)
            .limit(1)
            .get();
        if (userSnap.docs.isNotEmpty) {
          recipientUid = userSnap.docs.first.id;
        }
      } catch (_) {
        recipientUid = null;
      }
      await db.collection('notifications').add({
        'id': newIntId(),
        'userId': userId,
        'recipientUid': recipientUid,
        'title': title,
        'message': message,
        'type': type,
        'relatedId': relatedId,
        'actionLocation': actionLocation,
        'contactPhone': contactPhone,
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Notifications are best-effort; never fail the main operation.
    }
  }
}
