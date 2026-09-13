import 'package:flutter/material.dart';
import '../../core/utils/status_helper.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isDonation; // true = donation status, false = request status

  const StatusBadge({
    super.key,
    required this.status,
    this.isDonation = true,
  });

  @override
  Widget build(BuildContext context) {
    final text = isDonation
        ? StatusHelper.getDonationStatusArabic(status)
        : StatusHelper.getRequestStatusArabic(status);

    final color = isDonation
        ? StatusHelper.getDonationStatusColor(status)
        : StatusHelper.getRequestStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
