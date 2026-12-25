import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  factory StatusBadge.fromRegistration(RegistrationStatus status) {
    switch (status) {
      case RegistrationStatus.approved:
        return const StatusBadge(
          label: 'Đã duyệt',
          color: AppColors.success,
          icon: Icons.check_circle_outline,
        );
      case RegistrationStatus.rejected:
        return const StatusBadge(
          label: 'Từ chối',
          color: AppColors.danger,
          icon: Icons.cancel_outlined,
        );
      case RegistrationStatus.pending:
        return const StatusBadge(
          label: 'Chờ duyệt',
          color: AppColors.warning,
          icon: Icons.schedule,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
