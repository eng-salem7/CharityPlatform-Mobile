import 'package:flutter/material.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/donation_model.dart';

class DonationController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<DonationModel> _donations = [];
  List<DonationModel> _myDonations = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  DonationStatus? _selectedStatusFilter;

  List<DonationModel> get donations {
    return _donations.where((donation) {
      final matchesSearch = donation.productName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (donation.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (donation.pickupLocation?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      final matchesStatus = _selectedStatusFilter == null || donation.status == _selectedStatusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  List<DonationModel> get myDonations => _myDonations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  DonationStatus? get selectedStatusFilter => _selectedStatusFilter;

  DonationController() {
    fetchDonations();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(DonationStatus? status) {
    _selectedStatusFilter = status;
    notifyListeners();
  }

  Future<void> fetchDonations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.donations);
      if (response.isSuccess && response.data is List) {
        _donations = (response.data as List)
            .map((item) => DonationModel.fromJson(item))
            .toList();
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر جلب التبرعات من قاعدة البيانات';
      }
    } catch (e) {
      _errorMessage = 'خطأ في الاتصال بالخادم: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyDonations([int? donorId]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.myDonations);
      if (response.isSuccess && response.data is List) {
        _myDonations = (response.data as List)
            .map((item) => DonationModel.fromJson(item))
            .toList();
      } else if (donorId != null) {
        _myDonations = _donations.where((d) => d.donorId == donorId).toList();
      }
    } catch (e) {
      if (donorId != null) {
        _myDonations = _donations.where((d) => d.donorId == donorId).toList();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createDonation({
    required String productName,
    required String? description,
    required int quantity,
    required DateTime? expiryDate,
    required String? pickupLocation,
    required DateTime? pickupTime,
    required int donorId,
    required String donorName,
    String? imageUrl,
    List<String>? imageBase64List,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final images = <String>[];
      if (imageUrl != null && imageUrl.isNotEmpty) {
        images.add(imageUrl);
      }
      if (imageBase64List != null) {
        images.addAll(imageBase64List);
      }

      final body = {
        'productName': productName,
        'description': description,
        'quantity': quantity,
        'expiryDate': expiryDate?.toIso8601String(),
        'pickupLocation': pickupLocation,
        'pickupTime': pickupTime?.toIso8601String(),
        'donorId': donorId,
        'donorName': donorName,
        'images': images,
      };

      final response = await _apiService.post(ApiConstants.donations, body);
      if (response.isSuccess) {
        await fetchDonations();
        await fetchMyDonations(donorId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر حفظ التبرع في قاعدة البيانات';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء إضافة التبرع: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDonationStatus(int donationId, DonationStatus newStatus) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put(
        '${ApiConstants.donations}/$donationId/status',
        {'status': newStatus.name},
      );

      if (response.isSuccess) {
        await fetchDonations();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر تحديث حالة التبرع';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء تحديث التبرع: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDonation(int donationId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('${ApiConstants.donations}/$donationId');
      if (response.isSuccess) {
        _donations.removeWhere((d) => d.id == donationId);
        _myDonations.removeWhere((d) => d.id == donationId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر حذف التبرع';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء حذف التبرع: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  DonationModel? getDonationById(int id) {
    try {
      return _donations.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }
}
