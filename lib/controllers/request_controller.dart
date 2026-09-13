import 'package:flutter/material.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/request_model.dart';
import 'donation_controller.dart';

class RequestController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<RequestModel> _myRequests = [];
  List<RequestModel> _donorRequests = [];
  List<RequestModel> _allRequests = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<RequestModel> get myRequests => _myRequests;
  List<RequestModel> get donorRequests => _donorRequests.isNotEmpty ? _donorRequests : _allRequests;
  List<RequestModel> get allRequests => _allRequests;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RequestController() {
    fetchAllRequests();
    fetchMyRequests();
    fetchDonorRequests();
  }

  List<RequestModel> getRequestsForDonations(List<int> donationIds) {
    if (_donorRequests.isNotEmpty) return _donorRequests;
    return _allRequests.where((r) => donationIds.contains(r.donationId)).toList();
  }

  Future<void> fetchAllRequests() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.requests);
      if (response.isSuccess && response.data is List) {
        _allRequests = (response.data as List)
            .map((item) => RequestModel.fromJson(item))
            .toList();
        _donorRequests = _allRequests;
      }
    } catch (e) {
      _errorMessage = 'خطأ في جلب الطلبات: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchDonorRequests() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('${ApiConstants.requests}/donor');
      if (response.isSuccess && response.data is List) {
        _donorRequests = (response.data as List)
            .map((item) => RequestModel.fromJson(item))
            .toList();
      } else {
        await fetchAllRequests();
      }
    } catch (e) {
      await fetchAllRequests();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyRequests([int? beneficiaryId]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiConstants.myRequests);
      if (response.isSuccess && response.data is List) {
        _myRequests = (response.data as List)
            .map((item) => RequestModel.fromJson(item))
            .toList();
      } else if (beneficiaryId != null) {
        _myRequests = _allRequests.where((r) => r.beneficiaryId == beneficiaryId).toList();
      }
    } catch (e) {
      if (beneficiaryId != null) {
        _myRequests = _allRequests.where((r) => r.beneficiaryId == beneficiaryId).toList();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRequest({
    required int donationId,
    required String donationProductName,
    required int beneficiaryId,
    required String beneficiaryName,
    String? notes,
    required DonationController donationController,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final body = {
        'donationId': donationId,
        'notes': notes,
      };

      final response = await _apiService.post(ApiConstants.requests, body);
      if (response.isSuccess) {
        await fetchMyRequests(beneficiaryId);
        await fetchAllRequests();
        await fetchDonorRequests();
        await donationController.fetchDonations();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر إرسال الطلب إلى قاعدة البيانات';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء إنشاء الطلب: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> acceptRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _callEndpoint(
      '${ApiConstants.requests}/$requestId/accept',
      donationController,
      'تم قبول الطلب بنجاح',
    );
  }

  Future<bool> rejectRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _callEndpoint(
      '${ApiConstants.requests}/$requestId/reject',
      donationController,
      'تم رفض الطلب',
    );
  }

  Future<bool> cancelRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _callEndpoint(
      '${ApiConstants.requests}/$requestId/cancel',
      donationController,
      'تم إلغاء الطلب',
    );
  }

  Future<bool> completeRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _callEndpoint(
      '${ApiConstants.requests}/$requestId/complete',
      donationController,
      'تم تأكيد تسليم/استلام التبرع بنجاح',
    );
  }

  Future<bool> _callEndpoint(
    String endpoint,
    DonationController donationController,
    String successMsg,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put(endpoint, {});
      if (response.isSuccess) {
        await fetchDonorRequests();
        await fetchAllRequests();
        await fetchMyRequests();
        await donationController.fetchDonations();
        await donationController.fetchMyDonations();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر إتمام العملية';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'خطأ أثناء تنفيذ العملية: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
