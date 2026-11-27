import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/firebase/firestore_service.dart';
import '../models/user_model.dart';

/// Authentication backed by Firebase Auth.
///
/// * Email/password sign-in and registration (as before).
/// * Google Sign-In via [signInWithGoogle] (new): the Firebase user is
///   linked to a `users/{uid}` Firestore document; a first-time Google user
///   is created with the requested [UserRole] (donor by default).
/// * The legacy ASP.NET token is no longer used — Firebase Auth manages
///   session tokens. The locally cached user JSON in SharedPreferences is
///   kept only for a fast offline start-up, and is refreshed from Firestore
///   whenever the user document is loaded.
///
/// Behaviour change: Firebase Auth has no "reset password with a code"
/// flow, so [resetPassword] sends a password-reset email link instead of
/// changing the password directly in the app.
class AuthController extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<User?>? _authSubscription;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserRole get currentRole => _currentUser?.role ?? UserRole.donor;

  AuthController() {
    _loadSavedUser();
    _authSubscription = _auth.authStateChanges().listen((user) {
      if (user == null) {
        if (_currentUser != null) {
          _currentUser = null;
          notifyListeners();
        }
      } else if (_currentUser?.uid != user.uid) {
        _loadUserFromFirestore(user);
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      FirestoreService.db.collection('users').doc(uid);

  Future<void> _loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');

    if (userJson != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(userJson));
        notifyListeners();
        // Background refresh from Firestore to ensure latest profile data.
        fetchProfile();
      } catch (_) {
        _currentUser = null;
      }
    } else {
      _currentUser = null;
    }
  }

  Future<UserModel?> _loadUserFromFirestore(
    User firebaseUser, {
    UserRole defaultRole = UserRole.donor,
    String? fullName,
  }) async {
    try {
      final doc = await _userDoc(firebaseUser.uid).get();
      if (doc.exists && doc.data() != null) {
        final data = Map<String, dynamic>.from(doc.data()!);
        data['docId'] = doc.id;
        data['uid'] = firebaseUser.uid;
        final user = UserModel.fromJson(data);
        await _saveUserSession(user);
        return user;
      }

      final user = UserModel(
        id: FirestoreService.stableIntId(firebaseUser.uid),
        docId: firebaseUser.uid,
        uid: firebaseUser.uid,
        fullName: fullName ??
            firebaseUser.displayName ??
            (firebaseUser.email?.split('@').first ?? ''),
        email: firebaseUser.email ?? '',
        phone: firebaseUser.phoneNumber,
        profileImage: firebaseUser.photoURL,
        role: defaultRole,
        createdAt: DateTime.now(),
      );
      await _userDoc(firebaseUser.uid).set(user.toJson());
      await _saveUserSession(user);
      return user;
    } catch (e) {
      _errorMessage = 'تعذر جلب بيانات المستخدم: $e';
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      final doc = await _userDoc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        final data = Map<String, dynamic>.from(doc.data()!);
        data['docId'] = doc.id;
        data['uid'] = user.uid;
        await _saveUserSession(UserModel.fromJson(data));
      }
    } catch (_) {}
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-email':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مسجل بالفعل';
      case 'weak-password':
        return 'كلمة المرور ضعيفة، اختر كلمة مرور أقوى';
      case 'network-request-failed':
        return 'تعذر الاتصال بالخادم، تحقق من اتصالك بالإنترنت';
      case 'too-many-requests':
        return 'محاولات كثيرة، حاول مرة أخرى لاحقاً';
      default:
        return e.message ?? 'حدث خطأ أثناء تسجيل الدخول';
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        _errorMessage = 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final loaded = await _loadUserFromFirestore(user);
      _isLoading = false;
      notifyListeners();
      return loaded != null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'تعذر الاتصال بالخادم: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign in with a Google account. A first-time Google user is created in
  /// Firestore with [role] (donor by default); existing users keep their
  /// stored role.
  Future<bool> signInWithGoogle({UserRole role = UserRole.donor}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await GoogleSignIn.instance.initialize();
      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate();
      final GoogleSignInAuthentication googleAuth = account.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        _errorMessage = 'تعذر تسجيل الدخول بحساب Google';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      final loaded =
          await _loadUserFromFirestore(user, defaultRole: role);
      _isLoading = false;
      notifyListeners();
      return loaded != null;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'تعذر تسجيل الدخول بحساب Google: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    required UserRole role,
    required String idFrontImagePath,
    required String idBackImagePath,
    required String selfieImagePath,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        _errorMessage = 'فشل إنشاء الحساب، يرجى المحاولة لاحقاً';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Upload the ID documents to Firebase Storage.
      final idFrontUrl = await FirestoreService.uploadImage(
        storagePath: 'users/${user.uid}/id_front.jpg',
        filePath: idFrontImagePath,
      );
      final idBackUrl = await FirestoreService.uploadImage(
        storagePath: 'users/${user.uid}/id_back.jpg',
        filePath: idBackImagePath,
      );
      final selfieUrl = await FirestoreService.uploadImage(
        storagePath: 'users/${user.uid}/selfie.jpg',
        filePath: selfieImagePath,
      );

      await user.updateDisplayName(fullName.trim());

      final userModel = UserModel(
        id: FirestoreService.stableIntId(user.uid),
        docId: user.uid,
        uid: user.uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone?.trim().isNotEmpty == true ? phone!.trim() : null,
        address: address?.trim().isNotEmpty == true ? address!.trim() : null,
        dateOfBirth: dateOfBirth,
        role: role,
        createdAt: DateTime.now(),
        idFrontImageUrl: idFrontUrl.isEmpty ? null : idFrontUrl,
        idBackImageUrl: idBackUrl.isEmpty ? null : idBackUrl,
        selfieImageUrl: selfieUrl.isEmpty ? null : selfieUrl,
      );
      await _userDoc(user.uid).set(userModel.toJson());
      await _saveUserSession(userModel);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء الاتصال بالخادم: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    String? profileImage,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      final current = _currentUser;
      if (user == null || current == null) {
        _errorMessage = 'يجب تسجيل الدخول أولاً';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      String? profileImageUrl = current.profileImage;
      if (profileImage != null && profileImage.isNotEmpty) {
        if (profileImage.startsWith('http://') ||
            profileImage.startsWith('https://')) {
          profileImageUrl = profileImage;
        } else {
          final uploaded = await FirestoreService.uploadImage(
            storagePath: 'users/${user.uid}/profile.jpg',
            base64Data: profileImage,
          );
          if (uploaded.isNotEmpty) profileImageUrl = uploaded;
        }
      }

      final body = <String, dynamic>{
        'fullName': fullName.trim(),
        'phone': phone?.trim(),
        'address': address?.trim(),
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'profileImage': profileImageUrl,
      };
      await _userDoc(user.uid).update(body);
      await user.updateDisplayName(fullName.trim());
      if (profileImageUrl != null &&
          (profileImageUrl.startsWith('http://') ||
              profileImageUrl.startsWith('https://'))) {
        await user.updatePhotoURL(profileImageUrl);
      }

      await fetchProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء تحديث البيانات: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final trimmed = email.trim();
      final existing = await FirestoreService.db
          .collection('users')
          .where('email', isEqualTo: trimmed)
          .limit(1)
          .get();
      if (existing.docs.isEmpty) {
        _errorMessage = 'لم يتم العثور على أي حساب مسجل بهذا البريد';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      await _auth.sendPasswordResetEmail(email: trimmed);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء الاتصال بالخادم: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Firebase Auth resets passwords through an email link, not with a
  /// verification code inside the app, so this sends a new reset email to
  /// [email]. The user sets the new password from that link.
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    String? verificationCode,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _authErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'تعذر تغيير كلمة المرور: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _saveUserSession(UserModel user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user.toJson()));
  }

  Future<void> logout() async {
    _currentUser = null;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    notifyListeners();
  }
}
