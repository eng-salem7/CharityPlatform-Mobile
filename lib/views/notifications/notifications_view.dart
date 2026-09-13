import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/notification_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/notification_model.dart';
import '../widgets/empty_state.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final notificationController = context.watch<NotificationController>();
    final notifications = notificationController.notifications;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات والتنبيهات'),
        actions: [
          if (notifications.isNotEmpty)
            TextButton.icon(
              onPressed: () => notificationController.markAllAsRead(),
              icon: const Icon(Icons.done_all, size: 18),
              label: const Text('تحديد الكل كمقروء', style: TextStyle(fontSize: 12)),
            ),
        ],
      ),
      body: notificationController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? const EmptyState(
                  title: 'لا توجد إشعارات حالياً',
                  subtitle: 'عند وصول طلب جديد أو الموافقة على تبرعك، ستصلك الإشعارات والتنبيهات هنا فوراً',
                  icon: Icons.notifications_none_outlined,
                )
              : RefreshIndicator(
                  onRefresh: () => notificationController.fetchNotifications(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      return _buildNotificationCard(context, item, notificationController, isDark);
                    },
                  ),
                ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    NotificationModel item,
    NotificationController controller,
    bool isDark,
  ) {
    Color iconColor;
    IconData iconData;

    switch (item.type) {
      case 'RequestAccepted':
        iconColor = AppColors.success;
        iconData = Icons.check_circle_outline;
        break;
      case 'RequestCreated':
        iconColor = AppColors.primary;
        iconData = Icons.card_giftcard;
        break;
      case 'RequestRejected':
        iconColor = AppColors.error;
        iconData = Icons.cancel_outlined;
        break;
      case 'DeliveryCompleted':
        iconColor = AppColors.primaryDark;
        iconData = Icons.verified_outlined;
        break;
      default:
        iconColor = AppColors.info;
        iconData = Icons.notifications_active_outlined;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: item.isRead ? 0 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: item.isRead
              ? (isDark ? Colors.white10 : Colors.black12)
              : AppColors.primary.withAlpha(120),
          width: item.isRead ? 1 : 1.5,
        ),
      ),
      color: item.isRead
          ? (isDark ? AppColors.surfaceDark : Colors.white)
          : AppColors.primary.withAlpha(isDark ? 30 : 15),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          controller.markAsRead(item.id);
          if (item.actionLocation != null || item.contactPhone != null) {
            _showLocationAndContactModal(context, item);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: iconColor.withAlpha(25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(iconData, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            if (!item.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.message,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Location & Contact Quick Bar
              if (item.actionLocation != null || item.contactPhone != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (item.actionLocation != null)
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, size: 15, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item.actionLocation!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (item.contactPhone != null) ...[
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _copyPhone(context, item.contactPhone!),
                        icon: const Icon(Icons.phone, size: 14),
                        label: Text(
                          item.contactPhone!,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ],
                  ],
                ),
              ],

              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  DateFormatter.timeAgo(item.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _copyPhone(BuildContext context, String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ رقم الهاتف: $phone'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLocationAndContactModal(BuildContext context, NotificationModel item) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.success, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(item.message, style: const TextStyle(fontSize: 14, height: 1.4)),
                const SizedBox(height: 16),
                if (item.actionLocation != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.pin_drop, color: AppColors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('موقع استلام التبرع:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              Text(
                                item.actionLocation!,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, size: 18, color: AppColors.primary),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: item.actionLocation!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم نسخ الموقع بنجاح')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (item.contactPhone != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.secondary.withAlpha(50)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.phone_in_talk, color: AppColors.secondary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('رقم هاتف المتبرع للتنسيق:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              Text(
                                item.contactPhone!,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, size: 18, color: AppColors.secondary),
                          onPressed: () => _copyPhone(context, item.contactPhone!),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('حسناً، فهمت'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
