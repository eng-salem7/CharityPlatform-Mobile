import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/donation_model.dart';
import '../widgets/donation_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/notification_bell_button.dart';
import 'add_donation_view.dart';
import '../beneficiary/donation_details_view.dart';

class DonorDashboardView extends StatelessWidget {
  const DonorDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final donationController = context.watch<DonationController>();
    final authController = context.watch<AuthController>();
    final user = authController.currentUser;

    final myDonations = donationController.myDonations;
    final availableCount = myDonations.where((d) => d.status == DonationStatus.available).length;
    final deliveredCount = myDonations.where((d) => d.status == DonationStatus.delivered).length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header Card
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'لوحة المتبرع',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.fullName ?? 'فاعل خير',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(35),
                              shape: BoxShape.circle,
                            ),
                            child: const NotificationBellButton(
                              iconColor: Colors.white,
                              badgeColor: AppColors.error,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(40),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.volunteer_activism, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Stats row
                  Row(
                    children: [
                      _buildMiniStat('إجمالي تبرعاتي', '${myDonations.length}', Icons.all_inbox),
                      const SizedBox(width: 8),
                      _buildMiniStat('متاحة الآن', '$availableCount', Icons.check_circle_outline),
                      const SizedBox(width: 8),
                      _buildMiniStat('تم تسليمها', '$deliveredCount', Icons.done_all),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Add Donation Action Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddDonationView()),
                  );
                },
                icon: const Icon(Icons.add_circle_outline, size: 22),
                label: const Text('إضافة تبرع أو فائض جديد'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.secondary,
                ),
              ),
            ),
          ),

          // Section Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'قائمة تبرعاتي السابقة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${myDonations.length} تبرع',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondaryLight),
                  ),
                ],
              ),
            ),
          ),

          // Donations list
          if (myDonations.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                title: 'لم تقم بإضافة تبرعات بعد',
                subtitle: 'ابدأ بالتبرع بالفائض وساعد الأسر المحتاجة بضغطة زر',
                icon: Icons.volunteer_activism,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final donation = myDonations[index];
                    return DonationCard(
                      donation: donation,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DonationDetailsView(donation: donation),
                          ),
                        );
                      },
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (donation.status == DonationStatus.available)
                            OutlinedButton.icon(
                              onPressed: () {
                                donationController.updateDonationStatus(
                                  donation.id,
                                  DonationStatus.cancelled,
                                );
                              },
                              icon: const Icon(Icons.cancel_outlined, size: 16),
                              label: const Text('إلغاء التبرع'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(color: AppColors.error),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              ),
                            ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            onPressed: () {
                              if (user != null) {
                                donationController.deleteDonation(donation.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تم حذف التبرع')),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: myDonations.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
