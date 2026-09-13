import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/donation_model.dart';
import '../widgets/donation_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/notification_bell_button.dart';
import 'donation_details_view.dart';

class BeneficiaryHomeView extends StatelessWidget {
  const BeneficiaryHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final donationController = context.watch<DonationController>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Premium Header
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
                          Text(
                            'مرحباً بك في منصة الخير',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'استكشف التبرعات المتاحة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(20),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: donationController.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'ابحث عن طعام، كسوة، أجهزة...',
                        prefixIcon: Icon(Icons.search, color: AppColors.primary),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filters Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      'الكل',
                      donationController.selectedStatusFilter == null,
                      () => donationController.setStatusFilter(null),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'متاح الآن',
                      donationController.selectedStatusFilter == DonationStatus.available,
                      () => donationController.setStatusFilter(DonationStatus.available),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'محجوز',
                      donationController.selectedStatusFilter == DonationStatus.reserved,
                      () => donationController.setStatusFilter(DonationStatus.reserved),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      'تم التسليم',
                      donationController.selectedStatusFilter == DonationStatus.delivered,
                      () => donationController.setStatusFilter(DonationStatus.delivered),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Donations List
          if (donationController.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (donationController.donations.isEmpty)
            const SliverFillRemaining(
              child: EmptyState(
                title: 'لا توجد تبرعات مطابقة للبحث',
                subtitle: 'جرب البحث بكلمات أخرى أو اختر فلتر مختلف',
                icon: Icons.search_off,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final donation = donationController.donations[index];
                    return DonationCard(
                      donation: donation,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DonationDetailsView(donation: donation),
                          ),
                        );
                      },
                    );
                  },
                  childCount: donationController.donations.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimaryLight,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 13,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.borderLight,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
