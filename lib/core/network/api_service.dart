import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import 'network_discovery_service.dart';

class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final int statusCode;

  ApiResponse({
    required this.isSuccess,
    this.data,
    this.errorMessage,
    required this.statusCode,
  });

  factory ApiResponse.success(T data, {int statusCode = 200}) {
    return ApiResponse(
      isSuccess: true,
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error(String message, {int statusCode = 400}) {
    return ApiResponse(
      isSuccess: false,
      errorMessage: message,
      statusCode: statusCode,
    );
  }
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;
  String _activeBaseUrl = ApiConstants.lanBaseUrl;

  String get baseUrl => _activeBaseUrl;

  void setToken(String? token) {
    _token = token;
  }

  void setBaseUrl(String url) {
    final cleanUrl = url.endsWith('/api') ? url : '$url/api';
    _activeBaseUrl = cleanUrl;
    NetworkDiscoveryService().saveServerUrl(cleanUrl);
  }

  Future<void> initBaseUrl() async {
    final saved = await NetworkDiscoveryService().getSavedServerUrl();
    if (saved != null && saved.isNotEmpty) {
      _activeBaseUrl = saved;
    }
  }

  Future<void> initToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    await initBaseUrl();
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<ApiResponse<dynamic>> _executeWithFallback(
    Future<http.Response> Function(String baseUrl) requestFn,
  ) async {
    // 1. Build candidates list with activeBaseUrl first
    final savedUrl = await NetworkDiscoveryService().getSavedServerUrl();
    List<String> candidates = [
      if (savedUrl != null && savedUrl.isNotEmpty) savedUrl,
      _activeBaseUrl,
      ...ApiConstants.candidateUrls,
    ];
    // Deduplicate maintaining order
    candidates = candidates.toSet().toList();

    dynamic lastError;
    for (final base in candidates) {
      try {
        final response = await requestFn(base).timeout(ApiConstants.connectTimeout);
        _activeBaseUrl = base; // Cache successful endpoint
        NetworkDiscoveryService().saveServerUrl(base);
        return _processResponse(response);
      } catch (e) {
        lastError = e;
        continue; // Try next candidate
      }
    }

    // 2. If all static candidates failed, perform auto-discovery on the LAN subnet
    try {
      final discoveredUrl = await NetworkDiscoveryService().autoDiscoverServer();
      if (discoveredUrl != null) {
        _activeBaseUrl = discoveredUrl;
        final response = await requestFn(discoveredUrl).timeout(ApiConstants.connectTimeout);
        return _processResponse(response);
      }
    } catch (e) {
      lastError = e;
    }

    return ApiResponse.error(
      'تعذر الاتصال بالخادم. يرجى التأكد من تشغيل السيرفر أو فحص الشبكة ($lastError)',
      statusCode: 500,
    );
  }

  Future<ApiResponse<dynamic>> get(String endpoint) async {
    return _executeWithFallback((base) {
      final uri = Uri.parse('$base$endpoint');
      return http.get(uri, headers: _getHeaders());
    });
  }

  Future<ApiResponse<dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    return _executeWithFallback((base) {
      final uri = Uri.parse('$base$endpoint');
      return http.post(uri, headers: _getHeaders(), body: jsonEncode(body));
    });
  }

  Future<ApiResponse<dynamic>> postMultipart(
      String endpoint, Map<String, String> fields, Map<String, String> filePaths) async {
    return _executeWithFallback((base) async {
      final uri = Uri.parse('$base$endpoint');
      var request = http.MultipartRequest('POST', uri);
      
      // Add headers
      var headers = _getHeaders();
      headers.remove('Content-Type'); // Let MultipartRequest handle it
      request.headers.addAll(headers);

      // Add fields
      request.fields.addAll(fields);

      // Add files
      for (var entry in filePaths.entries) {
        if (entry.value.isNotEmpty) {
          var file = await http.MultipartFile.fromPath(entry.key, entry.value);
          request.files.add(file);
        }
      }

      var streamedResponse = await request.send();
      return await http.Response.fromStream(streamedResponse);
    });
  }

  Future<ApiResponse<dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    return _executeWithFallback((base) {
      final uri = Uri.parse('$base$endpoint');
      return http.put(uri, headers: _getHeaders(), body: jsonEncode(body));
    });
  }

  Future<ApiResponse<dynamic>> delete(String endpoint) async {
    return _executeWithFallback((base) {
      final uri = Uri.parse('$base$endpoint');
      return http.delete(uri, headers: _getHeaders());
    });
  }

  ApiResponse<dynamic> _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return ApiResponse.success(null, statusCode: response.statusCode);
      }
      try {
        final decoded = jsonDecode(response.body);
        return ApiResponse.success(decoded, statusCode: response.statusCode);
      } catch (e) {
        return ApiResponse.success(response.body, statusCode: response.statusCode);
      }
    } else {
      String errorMessage = 'حدث خطأ غير متوقع';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded.containsKey('message')) {
          errorMessage = decoded['message'];
        }
      } catch (_) {
        errorMessage = 'خطأ (${response.statusCode}): ${response.reasonPhrase}';
      }
      return ApiResponse.error(errorMessage, statusCode: response.statusCode);
    }
  }
}
