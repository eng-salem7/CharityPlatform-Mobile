import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/chat_controller.dart';
import '../../models/user_model.dart';
import '../donor/donor_dashboard_view.dart';
import '../donor/donor_requests_view.dart';
import '../beneficiary/beneficiary_home_view.dart';
import '../beneficiary/my_requests_view.dart';
import '../charity/charity_dashboard_view.dart';
import '../charity/families_management_view.dart';
import '../admin/admin_dashboard_view.dart';
import '../admin/admin_users_view.dart';
import '../admin/admin_donations_view.dart';
import '../chat/conversations_list_view.dart';
import 'profile_view.dart';

class MainLayoutView extends StatefulWidget {
  const MainLayoutView({super.key});

  @override
  State<MainLayoutView> createState() => _MainLayoutViewState();
}

class _MainLayoutViewState extends State<MainLayoutView> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ChatController>().fetchUnreadCount();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final chatController = context.watch<ChatController>();
    final unreadCount = chatController.unreadCount;
    final role = authController.currentRole;

    List<Widget> views = [];
    List<BottomNavigationBarItem> navItems = [];

    Widget buildChatIcon(bool isActive) {
      if (unreadCount > 0) {
        return Badge(
          label: Text('$unreadCount'),
          backgroundColor: const Color(0xFF00A884),
          child: Icon(isActive ? Icons.chat : Icons.chat_outlined),
        );
      }
      return Icon(isActive ? Icons.chat : Icons.chat_outlined);
    }

    switch (role) {
      case UserRole.donor:
        views = const [
          DonorDashboardView(),
          BeneficiaryHomeView(), // Explore Platform
          DonorRequestsView(),
          ConversationsListView(), // 💬 الدردشة
          ProfileView(),
        ];
        navItems = [
          const BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'تبرعاتي'),
          const BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore), label: 'استكشاف'),
          const BottomNavigationBarItem(icon: Icon(Icons.inbox_outlined), activeIcon: Icon(Icons.inbox), label: 'الطلبات'),
          BottomNavigationBarItem(icon: buildChatIcon(false), activeIcon: buildChatIcon(true), label: 'الدردشة'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'حسابي'),
        ];
        break;

      case UserRole.beneficiary:
        views = const [
          BeneficiaryHomeView(),
          MyRequestsView(),
          ConversationsListView(), // 💬 الدردشة
          ProfileView(),
        ];
        navItems = [
          const BottomNavigationBarItem(icon: Icon(Icons.search), activeIcon: Icon(Icons.search), label: 'الرئيسية'),
          const BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), activeIcon: Icon(Icons.assignment), label: 'طلباتي'),
          BottomNavigationBarItem(icon: buildChatIcon(false), activeIcon: buildChatIcon(true), label: 'الدردشة'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'حسابي'),
        ];
        break;

      case UserRole.charity:
        views = const [
          CharityDashboardView(),
          FamiliesManagementView(),
          BeneficiaryHomeView(),
          ConversationsListView(), // 💬 الدردشة
          ProfileView(),
        ];
        navItems = [
          const BottomNavigationBarItem(icon: Icon(Icons.corporate_fare_outlined), activeIcon: Icon(Icons.corporate_fare), label: 'الجمعية'),
          const BottomNavigationBarItem(icon: Icon(Icons.family_restroom_outlined), activeIcon: Icon(Icons.family_restroom), label: 'الأسر'),
          const BottomNavigationBarItem(icon: Icon(Icons.card_giftcard_outlined), activeIcon: Icon(Icons.card_giftcard), label: 'التبرعات'),
          BottomNavigationBarItem(icon: buildChatIcon(false), activeIcon: buildChatIcon(true), label: 'الدردشة'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'حسابي'),
        ];
        break;

      case UserRole.admin:
        views = const [
          AdminDashboardView(),
          AdminUsersView(),
          AdminDonationsView(),
          ConversationsListView(), // 💬 الدردشة
          ProfileView(),
        ];
        navItems = [
          const BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics), label: 'الإحصائيات'),
          const BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'المستخدمين'),
          const BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2), label: 'التبرعات'),
          BottomNavigationBarItem(icon: buildChatIcon(false), activeIcon: buildChatIcon(true), label: 'الدردشة'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'حسابي'),
        ];
        break;
    }

    if (_currentIndex >= views.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: views,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (views[index] is ConversationsListView) {
            context.read<ChatController>().fetchConversations();
          }
        },
        items: navItems,
      ),
    );
  }
}
