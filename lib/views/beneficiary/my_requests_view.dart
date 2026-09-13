import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/request_controller.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/request_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/notification_bell_button.dart';

class MyRequestsView extends StatefulWidget {
  const MyRequestsView({super.key});

  @override
  State<MyRequestsView> createState() => _MyRequestsViewState();
}

class _MyRequestsViewState extends State<MyRequestsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authController = context.read<AuthController>();
      final user = authController.currentUser;
      context.read<RequestController>().fetchMyRequests(user?.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final requestController = context.watch<RequestController>();
    final donationController = context.watch<DonationController>();
    final authController = context.watch<AuthController>();
    final user = authController.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('طلباتي ومتابعة الاستلام'),
        actions: const [
          NotificationBellButton(),
        ],
      ),
      body: requestController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : requestController.myRequests.isEmpty
              ? const EmptyState(
                  title: 'لم تقم بطلب أي تبرعات بعد',
                  subtitle: 'تصفح التبرعات المتاحة في الصفحة الرئيسية واطلب ما تحتاجه',
                  icon: Icons.assignment_outlined,
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await requestController.fetchMyRequests(user?.id);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: requestController.myRequests.length,
                    itemBuilder: (context, index) {
                      final req = requestController.myRequests[index];
                      return RequestCard(
                        request: req,
                        isDonorView: false,
                        onCancel: () async {
                          final success = await requestController.cancelRequest(
                            req.id,
                            donationController: donationController,
                          );
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم إلغاء الطلب')),
                            );
                          }
                        },
                        onComplete: () async {
                          final success = await requestController.completeRequest(
                            req.id,
                            donationController: donationController,
                          );
                          if (mounted && success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('بارك الله لكم، تم تأكيد استلام التبرع بنجاح! 🎉'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
