import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Connection settings dialog.
///
/// The app used to connect to a local ASP.NET Core server on the LAN and
/// this dialog configured its IP address. The backend is now Firebase, so
/// there is no server address to configure: this dialog only shows the
/// Firebase connection status. It is kept (same class name and [show] API)
/// because the login screen still opens it.
class ServerConfigDialog extends StatelessWidget {
  const ServerConfigDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const ServerConfigDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final firebaseReady = Firebase.apps.isNotEmpty;
    final projectId = firebaseReady
        ? Firebase.app().options.projectId
        : null;
    final isConfigured =
        firebaseReady && projectId != null && !projectId.startsWith('TODO');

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
            child: const Icon(Icons.cloud_done_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Text(
            'إعدادات الاتصال',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'يتصل التطبيق الآن بقاعدة بيانات Firebase السحابية، ولا يحتاج إلى عنوان خادم محلي.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isConfigured ? AppColors.success : AppColors.info)
                  .withAlpha(25),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isConfigured ? AppColors.success : AppColors.info,
                width: 0.5,
              ),
            ),
            child: Text(
              isConfigured
                  ? 'متصل بمشروع Firebase: $projectId'
                  : 'لم يتم إعداد مشروع Firebase بعد. أكمل الإعداد في '
                      'lib/firebase_options.dart ثم أعد تشغيل التطبيق.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isConfigured ? AppColors.success : AppColors.info,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }
}
