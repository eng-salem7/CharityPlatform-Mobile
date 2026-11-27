import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/charity_controller.dart';
import '../../core/constants/app_colors.dart';
import 'families_management_view.dart';
import 'distribute_donation_view.dart';
import '../beneficiary/beneficiary_home_view.dart';

class CharityDashboardView extends StatelessWidget {
  const CharityDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final charityController = context.watch<CharityController>();
    final authController = context.watch<AuthController>();
    final user = authController.currentUser;
    final profile = charityController.charityProfile;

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
                            'لوحة الجمعية الخيرية',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.fullName ?? 'الجمعية الخيرية',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.corporate_fare, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (profile != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified, color: AppColors.secondary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'رقم الترخيص: ${profile.licenseNumber}',
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Main Actions Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الخدمات والإجراءات السريعة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildActionCard(
                          context,
                          'إدارة الأسر',
                          '${charityController.families.length} أسر مسجلة',
                          Icons.family_restroom,
                          AppColors.primary,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const FamiliesManagementView()),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionCard(
                          context,
                          'توزيع تبرع',
                          'تخصيص فائض لأسرة',
                          Icons.volunteer_activism,
                          AppColors.secondary,
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const DistributeDonationView()),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Explore Donations Banner
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.search, color: AppColors.accent),
                      ),
                      title: const Text('استعراض التبرعات الكبيرة', style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('تصفح الفائض المتاح لاستقباله وتوزيعه على الأسر'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const BeneficiaryHomeView()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Recent Families Registered
                  const Text(
                    'آخر الأسر المستفيدة المسجلة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if (charityController.families.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.family_restroom,
                          color: AppColors.primary,
                        ),
                        title: Text('لا توجد أسر مسجلة بعد'),
                        subtitle: Text(
                          'سجّل أول أسرة مستفيدة من زر «إدارة الأسر» أعلاه',
                        ),
                      ),
                    )
                  else
                    ...charityController.families.take(3).map((f) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.person_pin, color: AppColors.primary),
                          title: Text(f.familyName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('عدد الأفراد: ${f.membersCount} - ${f.status}'),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
            ),
          ],
        ),
      ),
    );
  }
}
