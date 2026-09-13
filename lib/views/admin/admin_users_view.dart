import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/admin_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/status_helper.dart';
import '../../models/user_model.dart';
import '../widgets/empty_state.dart';

class AdminUsersView extends StatefulWidget {
  final UserRole? initialRoleFilter;

  const AdminUsersView({
    super.key,
    this.initialRoleFilter,
  });

  @override
  State<AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<AdminUsersView> {
  UserRole? _filterRole;

  @override
  void initState() {
    super.initState();
    _filterRole = widget.initialRoleFilter;
  }

  @override
  Widget build(BuildContext context) {
    final adminController = context.watch<AdminController>();
    final users = adminController.users.where((u) {
      if (_filterRole == null) return true;
      return u.role == _filterRole;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة مستخدمي المنظومة'),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _buildRoleFilterChip('الكل', _filterRole == null, () => setState(() => _filterRole = null)),
                const SizedBox(width: 8),
                _buildRoleFilterChip('المتبرعين', _filterRole == UserRole.donor, () => setState(() => _filterRole = UserRole.donor)),
                const SizedBox(width: 8),
                _buildRoleFilterChip('المستفيدين', _filterRole == UserRole.beneficiary, () => setState(() => _filterRole = UserRole.beneficiary)),
                const SizedBox(width: 8),
                _buildRoleFilterChip('الجمعيات', _filterRole == UserRole.charity, () => setState(() => _filterRole = UserRole.charity)),
                const SizedBox(width: 8),
                _buildRoleFilterChip('الإدارة', _filterRole == UserRole.admin, () => setState(() => _filterRole = UserRole.admin)),
              ],
            ),
          ),
          const Divider(height: 1),

          // Users List
          Expanded(
            child: adminController.isLoading
                ? const Center(child: CircularProgressIndicator())
                : users.isEmpty
                    ? const EmptyState(
                        title: 'لا يوجد مستخدمين مسجلين لهذا التصنيف',
                        icon: Icons.people_outline,
                      )
                    : RefreshIndicator(
                        onRefresh: () => adminController.fetchUsers(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: users.length,
                          itemBuilder: (context, index) {
                            final user = users[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primary.withAlpha(30),
                                  child: Icon(
                                    StatusHelper.getRoleIcon(user.role.toApiString()),
                                    color: AppColors.primary,
                                  ),
                                ),
                                title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${user.email} • ${StatusHelper.getRoleArabic(user.role.toApiString())}'),
                                trailing: user.role == UserRole.admin
                                    ? const Chip(
                                        label: Text('مسؤول', style: TextStyle(fontSize: 11)),
                                        backgroundColor: AppColors.secondaryLight,
                                      )
                                    : IconButton(
                                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                        onPressed: () async {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: const Text('تأكيد الحذف'),
                                              content: Text('هل أنت متأكد من رغبتك في حذف حساب "${user.fullName}"؟'),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف', style: TextStyle(color: AppColors.error))),
                                              ],
                                            ),
                                          );

                                          if (confirm == true && context.mounted) {
                                            final success = await adminController.deleteUser(user.id);
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text(success ? 'تم حذف المستخدم بنجاح' : (adminController.errorMessage ?? 'فشل حذف المستخدم'))),
                                              );
                                            }
                                          }
                                        },
                                      ),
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

  Widget _buildRoleFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppColors.textPrimaryLight)),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary,
    );
  }
}
