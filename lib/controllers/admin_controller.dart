import 'package:flutter/material.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/admin_stats_model.dart';
import '../models/user_model.dart';
import 'donation_controller.dart';

class AdminController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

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

  Future<void> fetchStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.adminStats);
      if (response.isSuccess && response.data != null) {
        _stats = AdminStatsModel.fromJson(response.data);
      } else {
        _errorMessage = response.errorMessage;
      }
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
      final response = await _apiService.get(ApiConstants.adminUsers);
      if (response.isSuccess && response.data is List) {
        _users = (response.data as List)
            .map((item) => UserModel.fromJson(item))
            .toList();
      } else {
        _errorMessage = response.errorMessage;
      }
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
      final response = await _apiService.delete('${ApiConstants.adminUsers}/$userId');
      if (response.isSuccess) {
        _users.removeWhere((u) => u.id == userId);
        await fetchStats();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر حذف المستخدم';
        _isLoading = false;
        notifyListeners();
        return false;
      }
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
      final response = await _apiService.delete('${ApiConstants.donations}/$donationId');
      if (response.isSuccess) {
        await fetchStats();
        return true;
      }
    } catch (_) {}
    return false;
  }
}
