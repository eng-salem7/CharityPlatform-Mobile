import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/donation_model.dart';
import '../widgets/donation_card.dart';
import '../widgets/empty_state.dart';
import '../beneficiary/donation_details_view.dart';

class AdminDonationsView extends StatefulWidget {
  final DonationStatus? initialStatusFilter;

  const AdminDonationsView({
    super.key,
    this.initialStatusFilter,
  });

  @override
  State<AdminDonationsView> createState() => _AdminDonationsViewState();
}

class _AdminDonationsViewState extends State<AdminDonationsView> {
  DonationStatus? _statusFilter;

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialStatusFilter;
  }

  @override
  Widget build(BuildContext context) {
    final donationController = context.watch<DonationController>();
    final donations = donationController.donations.where((d) {
      if (_statusFilter == null) return true;
      return d.status == _statusFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة تبرعات المنصة'),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildStatusChip('الكل', _statusFilter == null, () => setState(() => _statusFilter = null)),
                const SizedBox(width: 8),
                _buildStatusChip('متاح', _statusFilter == DonationStatus.available, () => setState(() => _statusFilter = DonationStatus.available)),
                const SizedBox(width: 8),
                _buildStatusChip('محجوز', _statusFilter == DonationStatus.reserved, () => setState(() => _statusFilter = DonationStatus.reserved)),
                const SizedBox(width: 8),
                _buildStatusChip('مكتمل', _statusFilter == DonationStatus.delivered, () => setState(() => _statusFilter = DonationStatus.delivered)),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: donationController.isLoading
                ? const Center(child: CircularProgressIndicator())
                : donations.isEmpty
                    ? const EmptyState(
                        title: 'لا توجد تبرعات مسجلة في المنصة لهذا التصنيف',
                        icon: Icons.inventory_2_outlined,
                      )
                    : RefreshIndicator(
                        onRefresh: () => donationController.fetchDonations(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: donations.length,
                          itemBuilder: (context, index) {
                            final donation = donations[index];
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'المتبرع: ${donation.donorName}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('حذف التبرع'),
                                          content: Text('هل أنت متأكد من حذف تبرع "${donation.productName}"؟'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: AppColors.error))),
                                          ],
                                        ),
                                      );

                                      if (confirm == true && context.mounted) {
                                        final success = await donationController.deleteDonation(donation.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(success ? 'تم حذف التبرع بواسطة الإدارة' : (donationController.errorMessage ?? 'فشل حذف التبرع'))),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, bool isSelected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimaryLight)),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
    );
  }
}
