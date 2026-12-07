import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../models/student_model.dart';

class SyncStatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const SyncStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;
    String label;

    switch (status) {
      case SyncStatus.synced:
        bg = AppColors.synced.withValues(alpha: 0.12);
        fg = AppColors.synced;
        icon = Icons.cloud_done_rounded;
        label = 'Synced';
        break;
      case SyncStatus.syncing:
        bg = AppColors.syncing.withValues(alpha: 0.12);
        fg = AppColors.syncing;
        icon = Icons.sync_rounded;
        label = 'Syncing';
        break;
      case SyncStatus.failed:
        bg = AppColors.failed.withValues(alpha: 0.12);
        fg = AppColors.failed;
        icon = Icons.error_outline_rounded;
        label = 'Failed';
        break;
      case SyncStatus.pending:
      default:
        bg = AppColors.pending.withValues(alpha: 0.15);
        fg = AppColors.pending;
        icon = Icons.cloud_upload_outlined;
        label = 'Pending';
        break;
    }

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
