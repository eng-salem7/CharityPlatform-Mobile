import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/donation_controller.dart';
import '../../controllers/request_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/donation_model.dart';
import '../../models/user_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/status_badge.dart';
import '../widgets/app_image.dart';

class DonationDetailsView extends StatelessWidget {
  final DonationModel donation;

  const DonationDetailsView({super.key, required this.donation});

  void _showRequestBottomSheet(BuildContext context) {
    final notesController = TextEditingController();
    final authController = context.read<AuthController>();
    final requestController = context.read<RequestController>();
    final donationController = context.read<DonationController>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'طلب هذا التبرع',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'سيتم إرسال طلبك إلى المتبرع (${donation.donorName}) وسيقوم بمراجعته وتأكيد التسليم.',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات إضافية للمتبرع (اختياري)',
                  hintText: 'مثال: عدد أفراد الأسرة، وقت الاستلام المفضل...',
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'إرسال الطلب الآن',
                icon: Icons.send,
                onPressed: () async {
                  final user = authController.currentUser;
                  if (user != null) {
                    final success = await requestController.createRequest(
                      donationId: donation.id,
                      donationProductName: donation.productName,
                      beneficiaryId: user.id,
                      beneficiaryName: user.fullName,
                      notes: notesController.text.trim(),
                      donationController: donationController,
                    );

                    if (context.mounted) {
                      Navigator.pop(ctx);
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم إرسال طلبك بنجاح! يمكنك متابعته مباشرة من صفحة طلباتي'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(requestController.errorMessage ?? 'تعذر إرسال الطلب'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isBeneficiary = authController.currentRole == UserRole.beneficiary;
    final isAvailable = donation.status == DonationStatus.available;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapsible Image AppBar
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  AppImage(
                    imageUrl: donation.primaryImageUrl,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withAlpha(160),
                          Colors.transparent,
                          Colors.black.withAlpha(120),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content Body
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          donation.productName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        status: donation.status.toApiString(),
                        isDonation: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Info Cards Row
                  Row(
                    children: [
                      _buildInfoCard(
                        context,
                        'الكمية',
                        '${donation.quantity} وحدة',
                        Icons.inventory_2_outlined,
                        AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      _buildInfoCard(
                        context,
                        'المتبرع',
                        donation.donorName.isNotEmpty ? donation.donorName : 'فاعل خير',
                        Icons.person_outline,
                        AppColors.secondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (donation.expiryDate != null || donation.pickupTime != null)
                    Row(
                      children: [
                        if (donation.expiryDate != null)
                          Expanded(
                            child: _buildInfoCard(
                              context,
                              'تاريخ الصلاحية',
                              DateFormatter.formatShort(donation.expiryDate),
                              Icons.event_available_outlined,
                              AppColors.accent,
                            ),
                          ),
                        if (donation.expiryDate != null && donation.pickupTime != null)
                          const SizedBox(width: 10),
                        if (donation.pickupTime != null)
                          Expanded(
                            child: _buildInfoCard(
                              context,
                              'وقت الاستلام',
                              DateFormatter.formatWithTime(donation.pickupTime),
                              Icons.access_time,
                              AppColors.info,
                            ),
                          ),
                      ],
                    ),

                  const SizedBox(height: 20),

                  // Location
                  if (donation.pickupLocation != null && donation.pickupLocation!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'موقع الاستلام',
                                  style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  donation.pickupLocation!,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Description
                  const Text(
                    'تفاصيل التبرع',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDarkElevated : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                    ),
                    child: Text(
                      donation.description ?? 'لا يوجد وصف إضافي متوفر لهذا التبرع.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Action Button for Beneficiary
                  if (isBeneficiary && isAvailable)
                    CustomButton(
                      text: 'طلب هذا التبرع الآن',
                      icon: Icons.check_circle,
                      onPressed: () => _showRequestBottomSheet(context),
                    )
                  else if (!isAvailable)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.warning.withAlpha(80)),
                      ),
                      child: const Center(
                        child: Text(
                          'هذا التبرع غير متاح للطلب حالياً (محجوز أو تم تسليمه)',
                          style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String label, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDarkElevated : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondaryLight)),
                  const SizedBox(height: 2),
                  Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
