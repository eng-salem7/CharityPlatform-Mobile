import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StatusHelper {
  // Donation Status: Available, Reserved, Delivered, Cancelled
  static String getDonationStatusArabic(String? status) {
    switch (status?.toLowerCase()) {
      case 'available':
        return 'متاح';
      case 'reserved':
        return 'محجوز';
      case 'delivered':
        return 'تم التسليم';
      case 'cancelled':
        return 'ملغي';
      default:
        return status ?? 'غير محدد';
    }
  }

  static Color getDonationStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'available':
        return AppColors.success;
      case 'reserved':
        return AppColors.warning;
      case 'delivered':
        return AppColors.primary;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondaryLight;
    }
  }

  // Request Status: Pending, Accepted, Rejected, Completed, Cancelled
  static String getRequestStatusArabic(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'قيد الانتظار';
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'ملغي';
      default:
        return status ?? 'غير محدد';
    }
  }

  static Color getRequestStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.info;
      case 'rejected':
        return AppColors.error;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.textSecondaryLight;
      default:
        return AppColors.textSecondaryLight;
    }
  }

  // Role Translations
  static String getRoleArabic(String? role) {
    switch (role?.toLowerCase()) {
      case 'donor':
        return 'متبرع';
      case 'beneficiary':
        return 'مستفيد';
      case 'charity':
        return 'جمعية خيرية';
      case 'admin':
        return 'مدير النظام';
      default:
        return role ?? 'مستخدم';
    }
  }

  static IconData getRoleIcon(String? role) {
    switch (role?.toLowerCase()) {
      case 'donor':
        return Icons.volunteer_activism;
      case 'beneficiary':
        return Icons.person_pin_circle;
      case 'charity':
        return Icons.corporate_fare;
      case 'admin':
        return Icons.admin_panel_settings;
      default:
        return Icons.person;
    }
  }
}
