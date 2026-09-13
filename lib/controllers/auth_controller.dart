import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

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
  }

  Future<void> _loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    final token = prefs.getString('auth_token');

    if (userJson != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(userJson));
        if (token != null) {
          _apiService.setToken(token);
        }
        notifyListeners();
        // Background refresh from server to ensure latest profile data
        fetchProfile();
      } catch (_) {
        _currentUser = null;
      }
    } else {
      _currentUser = null;
    }
  }

  Future<void> fetchProfile() async {
    try {
      final response = await _apiService.get('/users/profile');
      if (response.isSuccess && response.data != null) {
        final token = _currentUser?.token;
        _currentUser = UserModel.fromJson(response.data);
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(ApiConstants.login, {
        'email': email.trim(),
        'password': password,
      });

      if (response.isSuccess && response.data != null) {
        final data = response.data;
        final token = data['token'] ?? '';
        final user = UserModel.fromJson(data);

        await _saveUserSession(user, token);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'تعذر الاتصال بالخادم: $e';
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
      final fields = {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        'role': role.toApiString(),
      };
      
      if (phone != null && phone.trim().isNotEmpty) {
        fields['phone'] = phone.trim();
      }
      if (address != null && address.trim().isNotEmpty) {
        fields['address'] = address.trim();
      }
      if (dateOfBirth != null) {
        fields['dateOfBirth'] = dateOfBirth.toIso8601String();
      }

      final files = {
        'IdFrontImage': idFrontImagePath,
        'IdBackImage': idBackImagePath,
        'SelfieWithIdImage': selfieImagePath,
      };

      final response = await _apiService.postMultipart(ApiConstants.register, fields, files);

      if (response.isSuccess && response.data != null) {
        final data = response.data;
        final token = data['token'] ?? '';
        final user = UserModel.fromJson(data);

        await _saveUserSession(user, token);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'فشل إنشاء الحساب، يرجى المحاولة لاحقاً';
        _isLoading = false;
        notifyListeners();
        return false;
      }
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
      final body = <String, dynamic>{
        'fullName': fullName.trim(),
        'phone': phone?.trim(),
        'address': address?.trim(),
        'dateOfBirth': dateOfBirth?.toIso8601String(),
      };
      if (profileImage != null) {
        body['profileImage'] = profileImage;
      }

      final response = await _apiService.put('/users/profile', body);

      if (response.isSuccess && response.data != null) {
        final token = _currentUser?.token;
        _currentUser = UserModel.fromJson(response.data);
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر تحديث الملف الشخصي';
        _isLoading = false;
        notifyListeners();
        return false;
      }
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
      final response = await _apiService.post(ApiConstants.forgotPassword, {
        'email': email.trim(),
      });

      if (response.isSuccess) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'لم يتم العثور على أي حساب مسجل بهذا البريد';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء الاتصال بالخادم: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    String? verificationCode,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(ApiConstants.resetPassword, {
        'email': email.trim(),
        'newPassword': newPassword,
        'verificationCode': verificationCode,
      });

      if (response.isSuccess) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'تعذر تغيير كلمة المرور';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'حدث خطأ أثناء الاتصال بالخادم: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _saveUserSession(UserModel user, String token) async {
    _currentUser = user;
    _apiService.setToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user.toJson()));
    await prefs.setString('auth_token', token);
  }

  Future<void> logout() async {
    _currentUser = null;
    await _apiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    await prefs.remove('auth_token');
    notifyListeners();
  }
}
