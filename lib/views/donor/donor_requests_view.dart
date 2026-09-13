import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/donation_controller.dart';
import '../../controllers/request_controller.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/request_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/notification_bell_button.dart';

class DonorRequestsView extends StatefulWidget {
  const DonorRequestsView({super.key});

  @override
  State<DonorRequestsView> createState() => _DonorRequestsViewState();
}

class _DonorRequestsViewState extends State<DonorRequestsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DonationController>().fetchMyDonations();
      context.read<RequestController>().fetchDonorRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    final donationController = context.watch<DonationController>();
    final requestController = context.watch<RequestController>();

    final requests = requestController.donorRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلبات المستفيدين على تبرعاتي'),
        actions: const [
          NotificationBellButton(),
        ],
      ),
      body: requestController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
              ? const EmptyState(
                  title: 'لا توجد طلبات جديدة حالياً',
                  subtitle: 'عندما يطلب أحد المستفيدين تبرعك، سيظهر طلبه هنا للمراجعة والموافقة وتنسيق التسليم',
                  icon: Icons.inbox_outlined,
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await Future.wait([
                      donationController.fetchMyDonations(),
                      requestController.fetchDonorRequests(),
                    ]);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return RequestCard(
                        request: req,
                        isDonorView: true,
                        onAccept: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              title: const Row(
                                children: [
                                  Icon(Icons.check_circle_outline, color: AppColors.success),
                                  SizedBox(width: 8),
                                  Text('قبول الطلب والتنسيق'),
                                ],
                              ),
                              content: Text(
                                'هل ترغب في قبول طلب المستفيد "${req.beneficiaryName}"؟\n\n'
                                '• سيتم حجز التبرع له تلقائياً.\n'
                                '• سيصل للمستفيد إشعار فوري بموقعك ورقم هاتفك للتنسيق.\n'
                                '• يمكنك أيضاً التواصل معه هاتفياً لتسليمه المواد في الموعد والموقع المحدد.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('تراجع'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('تأكيد القبول', style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && mounted) {
                            final success = await requestController.acceptRequest(
                              req.id,
                              donationController: donationController,
                            );
                            if (mounted && success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم قبول الطلب بنجاح وإرسال إشعار للمستفيد مع موقعك!'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            }
                          }
                        },
                        onReject: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              title: const Text('رفض الطلب'),
                              content: const Text(
                                'هل أنت متأكد من رفض هذا الطلب؟\nسيتم إعادة التبرع ليكون متاحاً لطلبات المستفيدين الآخرين وإشعار المستفيد بذلك.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('إلغاء'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('رفض الطلب', style: TextStyle(color: AppColors.error)),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && mounted) {
                            final success = await requestController.rejectRequest(
                              req.id,
                              donationController: donationController,
                            );
                            if (mounted && success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('تم رفض الطلب وإعادة التبرع للحالة المتاحة'),
                                ),
                              );
                            }
                          }
                        },
                        onComplete: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              title: const Row(
                                children: [
                                  Icon(Icons.volunteer_activism, color: AppColors.primary),
                                  SizedBox(width: 8),
                                  Text('تأكيد اكتمال التسليم'),
                                ],
                              ),
                              content: const Text(
                                'هل قمت بتسليم التبرع للمستفيد بنجاح؟\nسيتم وضع علامة "مكتمل" وإغلاق التبرع وتوثيقه.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('إلغاء'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('نعم، تم التسليم'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && mounted) {
                            final success = await requestController.completeRequest(
                              req.id,
                              donationController: donationController,
                            );
                            if (mounted && success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('بارك الله فيكم، تم توثيق واكتمال تسليم التبرع بنجاح!'),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
