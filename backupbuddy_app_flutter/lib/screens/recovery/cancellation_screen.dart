// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import 'backup_matching_screen.dart';
import 'group_recovery_screen.dart';

/// Driver & Passenger cancellation detection, reason classification, and history.
class CancellationCenterScreen extends StatefulWidget {
  const CancellationCenterScreen({
    super.key,
    this.initialTab = 0,
    this.rideToCancel,
  });

  final int initialTab;
  final SharedRide? rideToCancel;

  @override
  State<CancellationCenterScreen> createState() =>
      _CancellationCenterScreenState();
}

class _CancellationCenterScreenState extends State<CancellationCenterScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  CancellationReason _selectedReason = CancellationReason.vehicleBreakdown;
  final _notesController = TextEditingController();
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final ride = widget.rideToCancel ?? state.rides.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cancellation & Recovery'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.blue,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.blue,
          tabs: const [
            Tab(text: 'Passenger Alert'),
            Tab(text: 'Driver Cancel'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildPassengerAlertTab(context, state),
          _buildDriverCancelTab(context, state, ride),
          _buildHistoryTab(context, state),
        ],
      ),
    );
  }

  Widget _buildPassengerAlertTab(BuildContext context, AppState state) {
    final latest = state.cancellations.isNotEmpty
        ? state.cancellations.first
        : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.alertGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'DRIVER CANCELLATION DETECTED',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                latest?.routeLabel ?? 'Indiranagar → Electronic City',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                'Reason: ${state.latestCancellationReason?.label ?? 'Vehicle Breakdown'} · ${state.latestCancellationNote}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.90),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label:
                        '${latest?.affectedPassengers ?? 3} passengers affected',
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    compact: true,
                  ),
                  StatusBadge(
                    label: 'Backup search active',
                    color: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recovery Progress',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              const _StepItem(
                title: 'Cancellation detected & verified',
                subtitle:
                    'Marked Pending Review so justified emergencies are never auto-penalized.',
                done: true,
              ),
              const _StepItem(
                title: 'Affected passengers notified',
                subtitle:
                    'Original fare protected until you explicitly approve a replacement.',
                done: true,
              ),
              const _StepItem(
                title: 'Compatible backup drivers matched',
                subtitle:
                    '3 nearby verified drivers found with 88%–95% route overlap.',
                done: true,
              ),
              const _StepItem(
                title: 'Awaiting your approval',
                subtitle:
                    'Choose single-driver replacement or multi-vehicle group recovery.',
                done: false,
                isLast: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BackupMatchingScreen()),
          ),
          icon: const Icon(Icons.sync_rounded),
          label: const Text('View Backup Driver Options'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const GroupRecoveryScreen()),
          ),
          icon: const Icon(Icons.groups_rounded),
          label: const Text('Open Multi-Vehicle Group Recovery (8 pax)'),
        ),
      ],
    );
  }

  Widget _buildDriverCancelTab(
    BuildContext context,
    AppState state,
    SharedRide ride,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          color: AppColors.infoSoft,
          borderColor: AppColors.info.withValues(alpha: 0.25),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.balance_rounded, color: AppColors.info, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Fair Review Policy: Backup Buddy distinguishes justified cancellations (emergency, verified breakdown) from unjustified ones. No automatic star-rating penalty is applied.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.navy,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Active Ride Affected',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                '${ride.id} · ${ride.origin} → ${ride.destination}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${ride.departureTime} · ${ride.segments.isEmpty ? 3 : ride.segments.length} confirmed passenger(s) will enter recovery',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Select Cancellation Reason',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        ...CancellationReason.values.map((reason) {
          final selected = _selectedReason == reason;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              onTap: () => setState(() => _selectedReason = reason),
              borderColor: selected ? AppColors.blue : AppColors.borderLight,
              color: selected ? AppColors.blueSoft : AppColors.surface,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected ? AppColors.blue : AppColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              reason.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(width: 6),
                            StatusBadge(
                              label: reason.typicallyJustified
                                  ? 'Eligible Justified'
                                  : 'Manual Review',
                              color: reason.typicallyJustified
                                  ? AppColors.success
                                  : AppColors.warning,
                              backgroundColor: reason.typicallyJustified
                                  ? AppColors.successSoft
                                  : AppColors.warningSoft,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reason.hint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Supporting explanation / proof details',
            hintText:
                'e.g., Rear tyre burst near Silk Board; tow receipt available.',
          ),
        ),
        const SizedBox(height: 16),
        if (_submitted)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.tealSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.teal),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Cancellation logged as Pending Review. Backup matching triggered for affected passengers.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              state.triggerDriverCancellation(
                ride: ride,
                reason: _selectedReason,
                notes: _notesController.text.trim(),
              );
              setState(() => _submitted = true);
              _tabs.animateTo(0);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Backup recovery started. No automatic penalty applied pending review.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.cancel_schedule_send_rounded),
            label: const Text('Submit Cancellation & Trigger Recovery'),
          ),
      ],
    );
  }

  Widget _buildHistoryTab(BuildContext context, AppState state) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.cancellations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final item = state.cancellations[idx];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.routeLabel,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  StatusBadge(
                    label: item.verdict.label,
                    color: item.verdict.color,
                    backgroundColor: item.verdict.softColor,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${item.id} · Driver: ${item.driverName} · ${item.timestampLabel}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label: item.reason.label,
                    color: AppColors.navy,
                    backgroundColor: AppColors.surfaceMuted,
                    compact: true,
                  ),
                  StatusBadge(
                    label: '${item.affectedPassengers} pax affected',
                    color: AppColors.blue,
                    backgroundColor: AppColors.blueSoft,
                    compact: true,
                  ),
                  if (item.reliabilityDelta != 0)
                    StatusBadge(
                      label:
                          'Reliability ${item.reliabilityDelta.toStringAsFixed(1)}',
                      color: AppColors.danger,
                      backgroundColor: AppColors.dangerSoft,
                      compact: true,
                    )
                  else
                    const StatusBadge(
                      label: 'No penalty applied',
                      color: AppColors.success,
                      backgroundColor: AppColors.successSoft,
                      compact: true,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(item.notes, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text(
                item.recoveryStatus,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({
    required this.title,
    required this.subtitle,
    required this.done,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done ? AppColors.teal : AppColors.warningSoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? AppColors.teal : AppColors.warning,
                  width: 1.5,
                ),
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.hourglass_top_rounded,
                size: 13,
                color: done ? Colors.white : AppColors.warning,
              ),
            ),
            if (!isLast)
              Container(width: 2, height: 34, color: AppColors.borderLight),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
