import 'package:flutter/material.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/charity_model.dart';
import '../models/family_model.dart';
import 'donation_controller.dart';

class CharityController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  CharityModel? _charityProfile;
  List<FamilyModel> _families = [];
  bool _isLoading = false;
  String? _errorMessage;

  CharityModel? get charityProfile => _charityProfile;
  List<FamilyModel> get families => _families;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CharityController() {
    fetchCharityProfile();
    fetchFamilies();
  }

  Future<void> fetchCharityProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.charityProfile);
      if (response.isSuccess && response.data != null) {
        _charityProfile = CharityModel.fromJson(response.data);
      } else {
        _errorMessage = response.errorMessage;
      }
    } catch (e) {
      _errorMessage = 'خطأ في جلب بيانات الجمعية: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFamilies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.families);
      if (response.isSuccess && response.data is List) {
        _families = (response.data as List)
            .map((item) => FamilyModel.fromJson(item))
            .toList();
      } else {
        _errorMessage = response.errorMessage;
      }
    } catch (e) {
      _errorMessage = 'خطأ في جلب الأسر المستفيدة: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addFamily({
    required String familyName,
    required int membersCount,
    required String status,
    String? phone,
    String? address,
    String? idCardFrontImage,
    String? idCardBackImage,
    int? charityId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = <String, dynamic>{
        'familyName': familyName,
        'membersCount': membersCount,
        'status': status,
        'phone': phone?.trim(),
        'address': address?.trim(),
        'idCardFrontImage': idCardFrontImage,
        'idCardBackImage': idCardBackImage,
        'charityOrganizationId': charityId ?? _charityProfile?.id ?? 1,
      };

      final response = await _apiService.post(ApiConstants.families, body);
      if (response.isSuccess) {
        await fetchFamilies();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر إضافة الأسرة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء إضافة الأسرة: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteFamily(int familyId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('${ApiConstants.families}/$familyId');
      if (response.isSuccess) {
        _families.removeWhere((f) => f.id == familyId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر حذف الأسرة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء حذف الأسرة: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> distributeDonation({
    required int donationId,
    required int familyId,
    int? charityId,
    String? notes,
    String? distributionNotes,
    required DonationController donationController,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = {
        'donationId': donationId,
        'familyId': familyId,
        'charityOrganizationId': charityId ?? _charityProfile?.id ?? 1,
        'distributionNotes': distributionNotes ?? notes,
      };

      final response = await _apiService.post(ApiConstants.distribute, body);
      if (response.isSuccess) {
        await donationController.fetchDonations();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر تسجيل التوزيع';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء توزيع التبرع: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
