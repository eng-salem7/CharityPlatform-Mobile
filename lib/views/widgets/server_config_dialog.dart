import 'package:flutter/material.dart';
import '../../core/network/api_service.dart';
import '../../core/network/network_discovery_service.dart';
import '../../core/constants/app_colors.dart';

class ServerConfigDialog extends StatefulWidget {
  const ServerConfigDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const ServerConfigDialog(),
    );
  }

  @override
  State<ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<ServerConfigDialog> {
  final _ipController = TextEditingController();
  bool _isScanning = false;
  String _statusMessage = '';
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _ipController.text = ApiService().baseUrl;
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _startAutoDiscovery() async {
    setState(() {
      _isScanning = true;
      _statusMessage = 'جاري البحث التلقائي عن الخادم في الشبكة...';
      _isSuccess = false;
    });

    final foundUrl = await NetworkDiscoveryService().autoDiscoverServer(
      onProgress: (status) {
        if (mounted) {
          setState(() {
            _statusMessage = status;
          });
        }
      },
    );

    if (mounted) {
      setState(() {
        _isScanning = false;
        if (foundUrl != null) {
          _isSuccess = true;
          _ipController.text = foundUrl;
          ApiService().setBaseUrl(foundUrl);
          _statusMessage = 'تم العثور على الخادم بنجاح والاتصال به!';
        } else {
          _statusMessage = 'لم يتم العثور على سيرفر مشغل على المنفذ 7000 في الشبكة.';
        }
      });
    }
  }

  Future<void> _testAndSaveManual() async {
    final input = _ipController.text.trim();
    if (input.isEmpty) return;

    String cleanUrl = input;
    if (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://')) {
      cleanUrl = 'http://$cleanUrl';
    }
    if (!cleanUrl.contains(':7000') && !cleanUrl.contains(':5237')) {
      cleanUrl = '$cleanUrl:7000';
    }
    if (!cleanUrl.endsWith('/api')) {
      cleanUrl = '$cleanUrl/api';
    }

    setState(() {
      _isScanning = true;
      _statusMessage = 'جاري التحقق من الاتصال بالخادم...';
      _isSuccess = false;
    });

    final isAlive = await NetworkDiscoveryService().pingServer(cleanUrl);

    if (mounted) {
      setState(() {
        _isScanning = false;
        if (isAlive) {
          _isSuccess = true;
          _ipController.text = cleanUrl;
          ApiService().setBaseUrl(cleanUrl);
          _statusMessage = 'الاتصال ناجح! تم حفظ عنوان الخادم.';
        } else {
          _statusMessage = 'تعذر الوصول إلى هذا العنوان. تأكد من تشغيل السيرفر وجدار الحماية.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(30),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.wifi_tethering_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Text(
            'إعدادات اتصال السيرفر',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'يبحث التطبيق تلقائياً عن كمبيوترك في الشبكة المحلية (Wi-Fi) ويتصل به مباشرة.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            
            // Auto Scan Button
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _startAutoDiscovery,
              icon: _isScanning
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.radar_rounded, color: Colors.white),
              label: Text(
                _isScanning ? 'جاري الفحص التلقائي...' : '🔍 بحث تلقائي في الشبكة',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),

            // Status message
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isSuccess
                      ? AppColors.success.withAlpha(25)
                      : (_isScanning ? AppColors.info.withAlpha(25) : AppColors.error.withAlpha(25)),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isSuccess
                        ? AppColors.success
                        : (_isScanning ? AppColors.info : AppColors.error),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  _statusMessage,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _isSuccess
                        ? AppColors.success
                        : (_isScanning ? AppColors.info : AppColors.error),
                  ),
                ),
              ),
            const SizedBox(height: 14),

            // Manual URL input
            const Text(
              'أو أدخل عنوان الخادم يدوياً:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _ipController,
              decoration: InputDecoration(
                hintText: 'مثال: http://192.168.1.50:7000/api',
                hintStyle: const TextStyle(fontSize: 12),
                filled: true,
                fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              style: const TextStyle(fontSize: 13, fontFamily: 'Courier'),
              textDirection: TextDirection.ltr,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
        ElevatedButton(
          onPressed: _isScanning ? null : _testAndSaveManual,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.secondary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('اختبار وحفظ', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
