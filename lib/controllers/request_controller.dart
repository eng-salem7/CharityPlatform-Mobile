import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/firebase/firestore_service.dart';
import '../models/donation_model.dart';
import '../models/request_model.dart';
import 'donation_controller.dart';

/// Donation requests backed by the `requests` Firestore collection.
///
/// Status transitions also update the related donation, matching the old
/// server behaviour: accepting reserves the donation, completing marks it
/// delivered, rejecting / cancelling releases it back to available.
class RequestController extends ChangeNotifier {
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

  static RequestModel _fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data() ?? {});
    data['docId'] = doc.id;
    return RequestModel.fromJson(data);
  }

  Future<String?> _docIdFor(int requestId) async {
    for (final list in [_allRequests, _myRequests, _donorRequests]) {
      for (final r in list) {
        if (r.id == requestId && r.docId != null) return r.docId;
      }
    }
    return FirestoreService.findDocId('requests', requestId);
  }

  Future<void> fetchAllRequests() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snap = await FirestoreService.db
          .collection('requests')
          .orderBy('createdAt', descending: true)
          .get();
      _allRequests = snap.docs.map(_fromDoc).toList();
      _donorRequests = _allRequests;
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
      final myId = await FirestoreService.currentUserIntId();
      if (myId == null) {
        await fetchAllRequests();
        return;
      }
      final donationsSnap = await FirestoreService.db
          .collection('donations')
          .where('donorId', isEqualTo: myId)
          .get();
      final myDonationIds = donationsSnap.docs
          .map((d) => FirestoreService.parseInt(d.data()['id']))
          .toSet();
      await fetchAllRequests();
      _donorRequests = _allRequests
          .where((r) => myDonationIds.contains(r.donationId))
          .toList();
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
      final id = beneficiaryId ?? await FirestoreService.currentUserIntId();
      if (id == null) {
        _myRequests = [];
      } else {
        final snap = await FirestoreService.db
            .collection('requests')
            .where('beneficiaryId', isEqualTo: id)
            .orderBy('createdAt', descending: true)
            .get();
        _myRequests = snap.docs.map(_fromDoc).toList();
      }
    } catch (e) {
      if (beneficiaryId != null) {
        _myRequests =
            _allRequests.where((r) => r.beneficiaryId == beneficiaryId).toList();
      } else {
        _errorMessage = 'خطأ في جلب طلباتي: $e';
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
      // Fill in donor / pickup details from the donation document, as the
      // old server did.
      DonationModel? donation = donationController.getDonationById(donationId);
      String? beneficiaryPhone;
      final uid = FirestoreService.currentUid;
      if (uid != null) {
        final userDoc = await FirestoreService.db
            .collection('users')
            .doc(uid)
            .get();
        beneficiaryPhone = userDoc.data()?['phone'] as String?;
      }
      if (donation == null) {
        final docId =
            await FirestoreService.findDocId('donations', donationId);
        if (docId != null) {
          final doc = await FirestoreService.db
              .collection('donations')
              .doc(docId)
              .get();
          if (doc.exists && doc.data() != null) {
            final data = Map<String, dynamic>.from(doc.data()!);
            data['docId'] = doc.id;
            donation = DonationModel.fromJson(data);
          }
        }
      }

      final request = RequestModel(
        id: FirestoreService.newIntId(),
        donationId: donationId,
        donationProductName: donationProductName.isNotEmpty
            ? donationProductName
            : (donation?.productName ?? ''),
        beneficiaryId: beneficiaryId,
        beneficiaryName: beneficiaryName,
        beneficiaryUid: uid,
        donorUid: donation?.donorUid,
        beneficiaryPhone: beneficiaryPhone,
        donorName: donation?.donorName,
        donorPhone: null,
        pickupLocation: donation?.pickupLocation,
        pickupTime: donation?.pickupTime,
        requestDate: DateTime.now(),
        status: RequestStatus.pending,
        notes: notes,
        createdAt: DateTime.now(),
      );
      await FirestoreService.db
          .collection('requests')
          .add(request.toJson());

      if (donation != null) {
        await FirestoreService.createNotification(
          userId: donation.donorId,
          title: 'طلب جديد على تبرعك',
          message: 'طلب $beneficiaryName التبرع "${request.donationProductName}"',
          type: 'Request',
          relatedId: request.id,
        );
      }

      await fetchMyRequests(beneficiaryId);
      await fetchAllRequests();
      await fetchDonorRequests();
      await donationController.fetchDonations();
      _isLoading = false;
      notifyListeners();
      return true;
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
    return _updateRequestStatus(
      requestId,
      RequestStatus.accepted,
      DonationStatus.reserved,
      donationController,
    );
  }

  Future<bool> rejectRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _updateRequestStatus(
      requestId,
      RequestStatus.rejected,
      DonationStatus.available,
      donationController,
    );
  }

  Future<bool> cancelRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _updateRequestStatus(
      requestId,
      RequestStatus.cancelled,
      DonationStatus.available,
      donationController,
    );
  }

  Future<bool> completeRequest(
    int requestId, {
    required DonationController donationController,
  }) async {
    return _updateRequestStatus(
      requestId,
      RequestStatus.completed,
      DonationStatus.delivered,
      donationController,
    );
  }

  Future<bool> _updateRequestStatus(
    int requestId,
    RequestStatus newStatus,
    DonationStatus? newDonationStatus,
    DonationController donationController,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final docId = await _docIdFor(requestId);
      if (docId == null) {
        _errorMessage = 'تعذر العثور على الطلب';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final requestDoc = await FirestoreService.db
          .collection('requests')
          .doc(docId)
          .get();
      final requestData = requestDoc.data();
      await FirestoreService.db
          .collection('requests')
          .doc(docId)
          .update({'status': newStatus.toApiString()});

      if (newDonationStatus != null && requestData != null) {
        final donationId =
            FirestoreService.parseInt(requestData['donationId']);
        final donationDocId =
            await FirestoreService.findDocId('donations', donationId);
        if (donationDocId != null) {
          await FirestoreService.db
              .collection('donations')
              .doc(donationDocId)
              .update({'status': newDonationStatus.toApiString()});
        }
        // Notify the beneficiary about the status change.
        final beneficiaryId =
            FirestoreService.parseInt(requestData['beneficiaryId']);
        if (beneficiaryId != 0) {
          await FirestoreService.createNotification(
            userId: beneficiaryId,
            title: 'تحديث على طلبك',
            message: 'تم تحديث حالة طلبك إلى ${newStatus.toApiString()}',
            type: 'Request',
            relatedId: requestId,
          );
        }
      }

      await fetchDonorRequests();
      await fetchAllRequests();
      await fetchMyRequests();
      await donationController.fetchDonations();
      await donationController.fetchMyDonations();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'خطأ أثناء تنفيذ العملية: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
