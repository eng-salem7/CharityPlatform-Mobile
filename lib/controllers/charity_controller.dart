import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/firebase/firestore_service.dart';
import '../models/charity_model.dart';
import '../models/donation_model.dart';
import '../models/family_model.dart';
import 'donation_controller.dart';

/// Charity profile, families and distributions backed by Firestore
/// collections `charities`, `families` and `distributions`.
class CharityController extends ChangeNotifier {
  CharityModel? _charityProfile;
  List<FamilyModel> _families = [];
  bool _isLoading = false;
  String? _errorMessage;

  CharityModel? get charityProfile => _charityProfile;
  List<FamilyModel> get families => _families;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CharityController() {
    _init();
  }

  Future<void> _init() async {
    await fetchCharityProfile();
    await fetchFamilies();
  }

  Future<void> fetchCharityProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final myId = await FirestoreService.currentUserIntId();
      if (myId == null) {
        _charityProfile = null;
      } else {
        final snap = await FirestoreService.db
            .collection('charities')
            .where('userId', isEqualTo: myId)
            .limit(1)
            .get();
        if (snap.docs.isNotEmpty) {
          final data = Map<String, dynamic>.from(snap.docs.first.data());
          data['docId'] = snap.docs.first.id;
          _charityProfile = CharityModel.fromJson(data);
        } else {
          _charityProfile = null;
        }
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
      Query<Map<String, dynamic>> query =
          FirestoreService.db.collection('families');
      final profileId = _charityProfile?.id;
      if (profileId != null) {
        query = query.where('charityOrganizationId', isEqualTo: profileId);
      }
      final snap = await query.orderBy('createdAt', descending: true).get();
      _families = snap.docs.map((doc) {
        final data = Map<String, dynamic>.from(doc.data());
        data['docId'] = doc.id;
        return FamilyModel.fromJson(data);
      }).toList();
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
      final docRef = FirestoreService.db.collection('families').doc();
      final frontUrl = await FirestoreService.uploadImage(
        storagePath: 'families/${docRef.id}/id_front.jpg',
        base64Data: idCardFrontImage,
      );
      final backUrl = await FirestoreService.uploadImage(
        storagePath: 'families/${docRef.id}/id_back.jpg',
        base64Data: idCardBackImage,
      );

      final family = FamilyModel(
        id: FirestoreService.newIntId(),
        docId: docRef.id,
        charityOrganizationId: charityId ?? _charityProfile?.id ?? 1,
        charityUid: FirestoreService.currentUid,
        familyName: familyName,
        membersCount: membersCount,
        phone: phone?.trim(),
        address: address?.trim(),
        idCardFrontImage:
            frontUrl.isEmpty ? idCardFrontImage : frontUrl,
        idCardBackImage: backUrl.isEmpty ? idCardBackImage : backUrl,
        status: status,
        createdAt: DateTime.now(),
      );
      await docRef.set(family.toJson());
      await fetchFamilies();
      _isLoading = false;
      notifyListeners();
      return true;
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
      String? docId;
      for (final f in _families) {
        if (f.id == familyId && f.docId != null) docId = f.docId;
      }
      docId ??= await FirestoreService.findDocId('families', familyId);
      if (docId == null) {
        _errorMessage = 'تعذر العثور على الأسرة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      await FirestoreService.db.collection('families').doc(docId).delete();
      _families.removeWhere((f) => f.id == familyId);
      _isLoading = false;
      notifyListeners();
      return true;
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
      final charityOrganizationId = charityId ?? _charityProfile?.id ?? 1;
      await FirestoreService.db.collection('distributions').add({
        'id': FirestoreService.newIntId(),
        'donationId': donationId,
        'familyId': familyId,
        'charityOrganizationId': charityOrganizationId,
        'distributionNotes': distributionNotes ?? notes,
        'createdAt': DateTime.now().toIso8601String(),
      });

      final donationDocId =
          await FirestoreService.findDocId('donations', donationId);
      if (donationDocId != null) {
        await FirestoreService.db
            .collection('donations')
            .doc(donationDocId)
            .update({'status': DonationStatus.delivered.toApiString()});
      }

      await donationController.fetchDonations();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'خطأ أثناء توزيع التبرع: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
