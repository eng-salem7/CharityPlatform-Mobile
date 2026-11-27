import 'package:flutter/material.dart';

import '../core/firebase/firestore_service.dart';
import '../models/admin_stats_model.dart';
import '../models/user_model.dart';
import 'donation_controller.dart';

/// Admin statistics and user management backed by Firestore.
///
/// Statistics are computed with Firestore aggregate count queries over the
/// `users`, `donations` and `requests` collections. Deleting a user removes
/// their Firestore document only — Firebase Auth accounts of other users
/// cannot be deleted from a client app.
class AdminController extends ChangeNotifier {
  AdminStatsModel _stats = AdminStatsModel();
  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  AdminStatsModel get stats => _stats;
  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AdminController() {
    fetchStats();
    fetchUsers();
  }

  Future<int> _count(String collection,
      {String? field, Object? equals}) async {
    try {
      final query = field == null
          ? FirestoreService.db.collection(collection)
          : FirestoreService.db
              .collection(collection)
              .where(field, isEqualTo: equals);
      final snap = await query.count().get();
      return snap.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> fetchStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _count('users'),
        _count('users', field: 'role', equals: 'Donor'),
        _count('users', field: 'role', equals: 'Beneficiary'),
        _count('users', field: 'role', equals: 'Charity'),
        _count('donations'),
        _count('donations', field: 'status', equals: 'Available'),
        _count('donations', field: 'status', equals: 'Delivered'),
        _count('requests'),
        _count('requests', field: 'status', equals: 'Completed'),
      ]);
      _stats = AdminStatsModel(
        totalUsers: results[0],
        totalDonors: results[1],
        totalBeneficiaries: results[2],
        totalCharities: results[3],
        totalDonations: results[4],
        availableDonations: results[5],
        completedDonations: results[6],
        totalRequests: results[7],
        completedRequests: results[8],
      );
    } catch (e) {
      _errorMessage = 'خطأ في جلب الإحصائيات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snap = await FirestoreService.db
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();
      _users = snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['docId'] = doc.id;
        data['uid'] = doc.id;
        return UserModel.fromJson(data);
      }).toList();
    } catch (e) {
      _errorMessage = 'خطأ في جلب المستخدمين: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteUser(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? docId;
      for (final u in _users) {
        if (u.id == userId && u.docId != null) docId = u.docId;
      }
      docId ??= await FirestoreService.findDocId('users', userId);
      if (docId == null) {
        _errorMessage = 'تعذر العثور على المستخدم';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      await FirestoreService.db.collection('users').doc(docId).delete();
      _users.removeWhere((u) => u.id == userId);
      await fetchStats();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'خطأ أثناء حذف المستخدم: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDonation(int donationId, [DonationController? donationController]) async {
    if (donationController != null) {
      final success = await donationController.deleteDonation(donationId);
      if (success) {
        await fetchStats();
      }
      return success;
    }

    try {
      final docId =
          await FirestoreService.findDocId('donations', donationId);
      if (docId == null) return false;
      await FirestoreService.db.collection('donations').doc(docId).delete();
      await fetchStats();
      return true;
    } catch (_) {}
    return false;
  }
}
