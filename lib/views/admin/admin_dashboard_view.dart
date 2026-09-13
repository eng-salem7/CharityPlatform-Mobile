import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/admin_controller.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../models/donation_model.dart';
import '../widgets/stat_card.dart';
import 'admin_users_view.dart';
import 'admin_donations_view.dart';

class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final adminController = context.watch<AdminController>();
    final stats = adminController.stats;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            adminController.fetchStats(),
            adminController.fetchUsers(),
            context.read<DonationController>().fetchDonations(),
          ]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('لوحة تحكم المدير', style: TextStyle(color: Colors.white70, fontSize: 13)),
                            SizedBox(height: 2),
                            Text(
                              'الإحصائيات العامة للمنصة',
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(40),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Statistics Grid (Fully Clickable)
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  // 1. Total Users
                  StatCard(
                    title: 'إجمالي المستخدمين',
                    value: '${stats.totalUsers}',
                    icon: Icons.people,
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminUsersView(),
                        ),
                      );
                    },
                  ),

                  // 2. Donors
                  StatCard(
                    title: 'المتبرعين المسجلين',
                    value: '${stats.totalDonors}',
                    icon: Icons.volunteer_activism,
                    color: AppColors.secondary,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminUsersView(initialRoleFilter: UserRole.donor),
                        ),
                      );
                    },
                  ),

                  // 3. Beneficiaries
                  StatCard(
                    title: 'المستفيدين',
                    value: '${stats.totalBeneficiaries}',
                    icon: Icons.person_pin_circle,
                    color: AppColors.accent,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminUsersView(initialRoleFilter: UserRole.beneficiary),
                        ),
                      );
                    },
                  ),

                  // 4. Charities
                  StatCard(
                    title: 'الجمعيات الخيرية',
                    value: '${stats.totalCharities}',
                    icon: Icons.corporate_fare,
                    color: AppColors.info,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminUsersView(initialRoleFilter: UserRole.charity),
                        ),
                      );
                    },
                  ),

                  // 5. Total Donations
                  StatCard(
                    title: 'إجمالي التبرعات',
                    value: '${stats.totalDonations}',
                    icon: Icons.inventory_2,
                    color: AppColors.success,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminDonationsView(),
                        ),
                      );
                    },
                  ),

                  // 6. Completed Donations
                  StatCard(
                    title: 'تبرعات مكتملة',
                    value: '${stats.completedDonations}',
                    icon: Icons.check_circle,
                    color: AppColors.primaryDark,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminDonationsView(initialStatusFilter: DonationStatus.delivered),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Quick Management Actions
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('إدارة المنظومة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Card(
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.manage_accounts, color: AppColors.primary),
                        ),
                        title: const Text('إدارة المستخدمين', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('عرض وتعديل وحذف حسابات المتبرعين والمستفيدين والجمعيات'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AdminUsersView()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withAlpha(25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.inventory, color: AppColors.secondary),
                        ),
                        title: const Text('إدارة ومراقبة التبرعات', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('مراجعة كافة التبرعات المنشورة وحذف المخالف منها'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AdminDonationsView()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
