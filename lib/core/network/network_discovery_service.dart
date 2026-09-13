import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class NetworkDiscoveryService {
  static final NetworkDiscoveryService _instance = NetworkDiscoveryService._internal();
  factory NetworkDiscoveryService() => _instance;
  NetworkDiscoveryService._internal();

  static const String _prefKey = 'custom_server_ip';
  static const int _serverPort = 7000;

  bool _isScanning = false;
  bool get isScanning => _isScanning;

  /// Test if a specific base URL is reachable and running CharityPlatform API
  Future<bool> pingServer(String baseUrl, {Duration timeout = const Duration(milliseconds: 600)}) async {
    try {
      final cleanBase = baseUrl.endsWith('/api') ? baseUrl : '$baseUrl/api';
      final healthUri = Uri.parse('$cleanBase/health');
      final response = await http.get(healthUri).timeout(timeout);
      if (response.statusCode == 200) {
        return true;
      }
    } catch (_) {
      // Fallback ping test on donations endpoint
      try {
        final cleanBase = baseUrl.endsWith('/api') ? baseUrl : '$baseUrl/api';
        final testUri = Uri.parse('$cleanBase/donations');
        final response = await http.get(testUri).timeout(timeout);
        if (response.statusCode == 200 || response.statusCode == 401) {
          return true;
        }
      } catch (_) {}
    }
    return false;
  }

  /// Get the saved custom server URL if configured
  Future<String?> getSavedServerUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_prefKey);
    } catch (_) {
      return null;
    }
  }

  /// Save discovered or custom server URL
  Future<void> saveServerUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cleanUrl = url.endsWith('/api') ? url : '$url/api';
      await prefs.setString(_prefKey, cleanUrl);
    } catch (_) {}
  }

  /// Automatically discover and return working server URL
  Future<String?> autoDiscoverServer({Function(String status)? onProgress}) async {
    if (_isScanning) return null;
    _isScanning = true;

    try {
      // 1. Try saved server URL first
      final savedUrl = await getSavedServerUrl();
      if (savedUrl != null && savedUrl.isNotEmpty) {
        onProgress?.call('فحص الخادم المحفوظ...');
        if (await pingServer(savedUrl, timeout: const Duration(seconds: 1))) {
          _isScanning = false;
          return savedUrl;
        }
      }

      // 2. Try common candidates (Emulator, known LAN, Localhost)
      final quickCandidates = [
        ApiConstants.lanBaseUrl,
        ApiConstants.emulatorBaseUrl,
        ApiConstants.baseUrl,
      ];

      for (final candidate in quickCandidates) {
        onProgress?.call('فحص $candidate...');
        if (await pingServer(candidate, timeout: const Duration(milliseconds: 700))) {
          await saveServerUrl(candidate);
          _isScanning = false;
          return candidate;
        }
      }

      // 3. Scan Local Subnet(s)
      onProgress?.call('جاري فحص الشبكة المحلية بحثاً عن السيرفر...');
      final subnets = await _getLocalSubnets();
      
      for (final subnet in subnets) {
        final found = await _scanSubnet(subnet, onProgress);
        if (found != null) {
          final foundUrl = 'http://$found:$_serverPort/api';
          await saveServerUrl(foundUrl);
          _isScanning = false;
          return foundUrl;
        }
      }

      _isScanning = false;
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error in autoDiscoverServer: $e');
      }
      _isScanning = false;
      return null;
    }
  }

  /// Get subnets of active network interfaces
  Future<List<String>> _getLocalSubnets() async {
    final List<String> subnets = [];
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );

      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final parts = addr.address.split('.');
          if (parts.length == 4) {
            final subnet = '${parts[0]}.${parts[1]}.${parts[2]}';
            if (!subnets.contains(subnet)) {
              subnets.add(subnet);
            }
          }
        }
      }
    } catch (_) {}

    // Add fallback subnets if none detected
    if (subnets.isEmpty) {
      subnets.addAll(['172.20.18', '192.168.1', '192.168.0', '10.0.2']);
    }

    return subnets;
  }

  /// Fast parallel scan of a subnet (1..254)
  Future<String?> _scanSubnet(String subnet, Function(String status)? onProgress) async {
    final completer = Completer<String?>();
    final List<int> hosts = List.generate(254, (i) => i + 1);
    
    // Sort hosts prioritizing common server addresses (.1, .132, .100-.150, etc.)
    hosts.sort((a, b) {
      if (a == 132) return -1;
      if (b == 132) return 1;
      if (a == 1) return -1;
      if (b == 1) return 1;
      return a.compareTo(b);
    });

    const batchSize = 30;
    for (int i = 0; i < hosts.length; i += batchSize) {
      if (completer.isCompleted) break;
      final batch = hosts.skip(i).take(batchSize).toList();

      await Future.wait(batch.map((host) async {
        if (completer.isCompleted) return;
        final ip = '$subnet.$host';
        final url = 'http://$ip:$_serverPort/api';
        
        final isAlive = await pingServer(url, timeout: const Duration(milliseconds: 350));
        if (isAlive && !completer.isCompleted) {
          completer.complete(ip);
        }
      }));

      if (completer.isCompleted) {
        return completer.future;
      }
    }

    return completer.isCompleted ? completer.future : null;
  }
}
