import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/charity_controller.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/donation_model.dart';
import '../../models/family_model.dart';
import '../widgets/custom_button.dart';

class DistributeDonationView extends StatefulWidget {
  const DistributeDonationView({super.key});

  @override
  State<DistributeDonationView> createState() => _DistributeDonationViewState();
}

class _DistributeDonationViewState extends State<DistributeDonationView> {
  DonationModel? _selectedDonation;
  FamilyModel? _selectedFamily;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DonationController>().fetchDonations();
        context.read<CharityController>().fetchFamilies();
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _onDistribute() async {
    if (_selectedDonation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار التبرع المراد توزيعه')),
      );
      return;
    }
    if (_selectedFamily == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار الأسرة المستحقة')),
      );
      return;
    }

    final charityController = context.read<CharityController>();
    final donationController = context.read<DonationController>();

    final success = await charityController.distributeDonation(
      donationId: _selectedDonation!.id,
      familyId: _selectedFamily!.id,
      notes: _notesController.text.trim(),
      donationController: donationController,
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم توثيق وتأكيد توزيع التبرع بنجاح وتحديث قاعدة البيانات! 🎉'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(charityController.errorMessage ?? 'تعذر تأكيد التوزيع'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final donationController = context.watch<DonationController>();
    final charityController = context.watch<CharityController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final availableDonations = donationController.donations
        .where((d) => d.status == DonationStatus.available || d.status == DonationStatus.reserved)
        .toList();
    final families = charityController.families;

    return Scaffold(
      appBar: AppBar(
        title: const Text('توزيع تبرع على أسرة مستحقة'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Select Donation
            const Text(
              '1. اختر التبرع المتاح أو المحجوز:',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<DonationModel>(
                  isExpanded: true,
                  hint: const Text('اختر التبرع من القائمة'),
                  value: _selectedDonation,
                  items: availableDonations.map((d) {
                    return DropdownMenuItem<DonationModel>(
                      value: d,
                      child: Text(
                        '${d.productName} (الكمية: ${d.quantity})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedDonation = val),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Select Family
            const Text(
              '2. اختر الأسرة المستفيدة المسجلة:',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<FamilyModel>(
                  isExpanded: true,
                  hint: const Text('اختر الأسرة المستفيدة'),
                  value: _selectedFamily,
                  items: families.map((f) {
                    return DropdownMenuItem<FamilyModel>(
                      value: f,
                      child: Text(
                        '${f.familyName} (${f.membersCount} أفراد - ${f.status})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedFamily = val),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Notes
            const Text(
              '3. ملاحظات وتفاصيل التوزيع:',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'أدخل أي ملاحظات حول التسليم أو مندوب الجمعية...',
              ),
            ),
            const SizedBox(height: 36),

            // Distribute Button
            CustomButton(
              text: 'تأكيد عملية التوزيع وحفظها',
              icon: Icons.check_circle_outline,
              onPressed: _onDistribute,
              isLoading: charityController.isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
