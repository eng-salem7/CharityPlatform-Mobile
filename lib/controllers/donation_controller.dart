import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/firebase/firestore_service.dart';
import '../models/donation_model.dart';

/// Donations backed by the `donations` Firestore collection.
/// Donation images are uploaded to Firebase Storage under
/// `donations/{documentId}/image_{index}.jpg` and their download URLs are
/// stored in the embedded `images` list of the donation document.
class DonationController extends ChangeNotifier {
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

  static DonationModel _fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data() ?? {});
    data['docId'] = doc.id;
    return DonationModel.fromJson(data);
  }

  Future<String?> _docIdFor(int donationId) async {
    final local = _donations.where((d) => d.id == donationId).toList();
    if (local.isNotEmpty && local.first.docId != null) {
      return local.first.docId;
    }
    final mine = _myDonations.where((d) => d.id == donationId).toList();
    if (mine.isNotEmpty && mine.first.docId != null) {
      return mine.first.docId;
    }
    return FirestoreService.findDocId('donations', donationId);
  }

  Future<void> fetchDonations() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snap = await FirestoreService.db
          .collection('donations')
          .orderBy('createdAt', descending: true)
          .get();
      _donations = snap.docs.map(_fromDoc).toList();
    } catch (e) {
      _errorMessage = 'تعذر جلب التبرعات من قاعدة البيانات: $e';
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
      final id = donorId ?? await FirestoreService.currentUserIntId();
      if (id == null) {
        _myDonations = [];
      } else {
        final snap = await FirestoreService.db
            .collection('donations')
            .where('donorId', isEqualTo: id)
            .orderBy('createdAt', descending: true)
            .get();
        _myDonations = snap.docs.map(_fromDoc).toList();
      }
    } catch (e) {
      if (donorId != null) {
        _myDonations = _donations.where((d) => d.donorId == donorId).toList();
      } else {
        _errorMessage = 'تعذر جلب تبرعاتي: $e';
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
      final docRef =
          FirestoreService.db.collection('donations').doc();
      final rawImages = <String>[];
      if (imageUrl != null && imageUrl.isNotEmpty) {
        rawImages.add(imageUrl);
      }
      if (imageBase64List != null) {
        rawImages.addAll(imageBase64List);
      }

      final images = <DonationImageModel>[];
      final donationId = FirestoreService.newIntId();
      for (var i = 0; i < rawImages.length; i++) {
        final uploaded = await FirestoreService.uploadImage(
          storagePath: 'donations/${docRef.id}/image_$i.jpg',
          base64Data: rawImages[i],
        );
        images.add(DonationImageModel(
          id: i + 1,
          donationId: donationId,
          imageUrl: uploaded.isEmpty ? rawImages[i] : uploaded,
          isPrimary: i == 0,
          createdAt: DateTime.now(),
        ));
      }

      final donation = DonationModel(
        id: donationId,
        docId: docRef.id,
        productName: productName,
        description: description,
        quantity: quantity,
        expiryDate: expiryDate,
        pickupLocation: pickupLocation,
        pickupTime: pickupTime,
        status: DonationStatus.available,
        donorId: donorId,
        donorName: donorName,
        donorUid: FirestoreService.currentUid,
        createdAt: DateTime.now(),
        images: images,
      );
      await docRef.set(donation.toJson());
      await fetchDonations();
      await fetchMyDonations(donorId);
      _isLoading = false;
      notifyListeners();
      return true;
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
      final docId = await _docIdFor(donationId);
      if (docId == null) {
        _errorMessage = 'تعذر العثور على التبرع';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      await FirestoreService.db
          .collection('donations')
          .doc(docId)
          .update({'status': newStatus.toApiString()});
      await fetchDonations();
      _isLoading = false;
      notifyListeners();
      return true;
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
      final docId = await _docIdFor(donationId);
      if (docId == null) {
        _errorMessage = 'تعذر العثور على التبرع';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      await FirestoreService.db.collection('donations').doc(docId).delete();
      _donations.removeWhere((d) => d.id == donationId);
      _myDonations.removeWhere((d) => d.id == donationId);
      _isLoading = false;
      notifyListeners();
      return true;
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
