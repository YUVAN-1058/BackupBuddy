// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../recovery/backup_matching_screen.dart';
import '../recovery/cancellation_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications (${state.unreadNotificationCount})'),
        actions: [
          if (state.unreadNotificationCount > 0)
            TextButton(
              onPressed: state.markAllNotificationsRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: 'All Caught Up',
              message:
                  'Booking confirmations, cancellation recovery updates, and dispute notes will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final n = items[idx];
                final accent = switch (n.category) {
                  NotificationCategory.cancellation => AppColors.danger,
                  NotificationCategory.backupFound => AppColors.teal,
                  NotificationCategory.fareChange => AppColors.warning,
                  NotificationCategory.dispute => const Color(0xFF6366F1),
                  _ => AppColors.blue,
                };
                return AppCard(
                  onTap: () {
                    state.markNotificationRead(n.id);
                    if (n.category == NotificationCategory.backupFound ||
                        n.category == NotificationCategory.replacement) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BackupMatchingScreen(),
                        ),
                      );
                    } else if (n.category ==
                        NotificationCategory.cancellation) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CancellationCenterScreen(),
                        ),
                      );
                    }
                  },
                  color: n.isRead ? AppColors.surface : const Color(0xFFF0F7FF),
                  borderColor: n.isRead
                      ? AppColors.borderLight
                      : AppColors.blue.withValues(alpha: 0.28),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(n.category.icon, size: 20, color: accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    n.title,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: n.isRead
                                          ? FontWeight.w600
                                          : FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (!n.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.blue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              n.body,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                StatusBadge(
                                  label: n.category.label,
                                  color: accent,
                                  backgroundColor: accent.withValues(
                                    alpha: 0.10,
                                  ),
                                  compact: true,
                                ),
                                const Spacer(),
                                Text(
                                  n.timeAgo,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
