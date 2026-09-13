import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../models/request_model.dart';
import '../chat/chat_view.dart';
import 'status_badge.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;
  final bool isDonorView;

  const RequestCard({
    super.key,
    required this.request,
    this.onAccept,
    this.onReject,
    this.onComplete,
    this.onCancel,
    this.isDonorView = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final isConfirmed = request.status == RequestStatus.accepted || request.status == RequestStatus.completed;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Product Name & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    request.donationProductName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                StatusBadge(
                  status: request.status.toApiString(),
                  isDonation: false,
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Metadata Row
            Row(
              children: [
                Icon(
                  isDonorView ? Icons.person_outline : Icons.volunteer_activism_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isDonorView
                        ? 'مقدم الطلب: ${request.beneficiaryName}'
                        : 'المتبرع: ${request.donorName ?? "فاعل خير"}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ],
            ),

            // Notes if available
            if (request.notes != null && request.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ملاحظات: ${request.notes}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],

            // 📍 Donor Location & Coordination Box (Shown when Accepted)
            if (request.status == RequestStatus.accepted) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.success.withAlpha(60)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, size: 16, color: AppColors.success),
                        SizedBox(width: 6),
                        Text(
                          'تم قبول الطلب وجاهز للاستلام والتسليم',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.success),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Pickup Location
                    if (request.pickupLocation != null && request.pickupLocation!.isNotEmpty) ...[
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 15, color: AppColors.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'موقع الاستلام: ${request.pickupLocation}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: request.pickupLocation!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('تم نسخ موقع الاستلام')),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.copy, size: 14, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],

                    // Phone Contact
                    if ((isDonorView ? request.beneficiaryPhone : request.donorPhone) != null) ...[
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 15, color: AppColors.secondary),
                          const SizedBox(width: 4),
                          Text(
                            isDonorView
                                ? 'هاتف المستفيد: ${request.beneficiaryPhone}'
                                : 'هاتف المتبرع: ${request.donorPhone}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () {
                              final phone = isDonorView ? request.beneficiaryPhone! : request.donorPhone!;
                              Clipboard.setData(ClipboardData(text: phone));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('تم نسخ رقم الهاتف: $phone')),
                              );
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Icon(Icons.copy, size: 14, color: AppColors.secondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // 💬 WhatsApp Direct Chat Button (Active only after request confirmed)
            if (isConfirmed) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatView(
                          requestId: request.id,
                          otherUserName: isDonorView ? request.beneficiaryName : (request.donorName ?? "المتبرع"),
                          otherUserPhone: isDonorView ? request.beneficiaryPhone : request.donorPhone,
                          donationTitle: request.donationProductName,
                          otherUserRole: isDonorView ? 'المستفيد' : 'المتبرع',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.white),
                  label: Text(
                    isDonorView ? 'محادثة وتنسيق مع المستفيد 💬' : 'محادثة وتنسيق مع المتبرع 💬',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A884), // WhatsApp brand color
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Action Buttons
            if (isDonorView && request.status == RequestStatus.pending) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onAccept,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text('قبول الطلب'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text('رفض'),
                    ),
                  ),
                ],
              ),
            ] else if (isDonorView && request.status == RequestStatus.accepted) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onComplete,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('تأكيد تسليم التبرع للمستفيد'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ] else if (!isDonorView && request.status == RequestStatus.accepted) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onComplete,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('تأكيد استلام التبرع بنجاح'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ] else if (!isDonorView && request.status == RequestStatus.pending) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: const Text('إلغاء الطلب'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
