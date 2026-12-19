// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/route_map_canvas.dart';

/// Multi-Vehicle Group Recovery: splits 8 stranded passengers across
/// Vehicle A (4), Vehicle B (3), and Vehicle C (1).
/// Never marks the group recovered until all passengers accept or an operator
/// resolves remaining cases.
class GroupRecoveryScreen extends StatelessWidget {
  const GroupRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final total = state.totalGroupPassengers;
    final confirmed = state.confirmedGroupPassengers;
    final progress = total == 0 ? 0.0 : confirmed / total;
    final fullyRecovered = state.isGroupFullyRecovered;

    return Scaffold(
      appBar: AppBar(title: const Text('Multi-Vehicle Group Recovery')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Progress summary header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: fullyRecovered
                  ? const LinearGradient(
                      colors: [AppColors.success, AppColors.teal],
                    )
                  : AppColors.recoveryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(
                  label: fullyRecovered
                      ? 'GROUP FULLY RECOVERED'
                      : 'RECOVERY IN PROGRESS — NOT COMPLETE',
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  icon: fullyRecovered
                      ? Icons.verified_rounded
                      : Icons.hourglass_bottom_rounded,
                  compact: true,
                ),
                const SizedBox(height: 12),
                Text(
                  '$confirmed / $total Passengers Confirmed',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Original Ride: 8 passengers split into Vehicle A (4), Vehicle B (3), Vehicle C (1)',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.20),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  fullyRecovered
                      ? 'All passengers have accepted or been operator-assigned.'
                      : '${total - confirmed} passenger(s) still pending acceptance or operator resolution.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.90),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          RouteMapCanvas(
            stops: state.rides.first.stops,
            height: 220,
            multiVehicleMode: true,
            badgeText: '3 Recovery Vehicles Dispatched',
          ),
          const SizedBox(height: 16),
          ...state.groupAllocations.map((group) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: AppCard(
                borderColor: group.accentColor.withValues(alpha: 0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: group.accentColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            group.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.driverName,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              Text(
                                '${group.vehicleModel} · ${group.registrationNumber}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          label:
                              '${group.acceptedCount}/${group.passengers.length} OK',
                          color: group.acceptedCount == group.passengers.length
                              ? AppColors.success
                              : AppColors.warning,
                          backgroundColor:
                              group.acceptedCount == group.passengers.length
                              ? AppColors.successSoft
                              : AppColors.warningSoft,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ReliabilityPill(
                          score: group.reliabilityScore,
                          compact: true,
                        ),
                        StatusBadge(
                          label: 'ETA ${group.etaMinutes} min',
                          color: AppColors.blue,
                          backgroundColor: AppColors.blueSoft,
                          icon: Icons.schedule_rounded,
                          compact: true,
                        ),
                        StatusBadge(
                          label: 'Pickup: ${group.pickupLocation}',
                          color: AppColors.textSecondary,
                          backgroundColor: AppColors.surfaceMuted,
                          icon: Icons.place_outlined,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 6),
                    ...group.passengers.map((p) {
                      final color = switch (p.status) {
                        RecoveryAcceptanceStatus.accepted => AppColors.success,
                        RecoveryAcceptanceStatus.operatorAssigned =>
                          AppColors.info,
                        RecoveryAcceptanceStatus.declined => AppColors.danger,
                        RecoveryAcceptanceStatus.pending => AppColors.warning,
                      };
                      final bg = switch (p.status) {
                        RecoveryAcceptanceStatus.accepted =>
                          AppColors.successSoft,
                        RecoveryAcceptanceStatus.operatorAssigned =>
                          AppColors.infoSoft,
                        RecoveryAcceptanceStatus.declined =>
                          AppColors.dangerSoft,
                        RecoveryAcceptanceStatus.pending =>
                          AppColors.warningSoft,
                      };

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.passengerName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${p.pickupPoint} · Revised ₹${p.revisedFare.toStringAsFixed(0)}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (p.status == RecoveryAcceptanceStatus.pending)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Decline',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () =>
                                        state.updateGroupPassengerStatus(
                                          group.id,
                                          p.passengerId,
                                          RecoveryAcceptanceStatus.declined,
                                        ),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: AppColors.danger,
                                      size: 18,
                                    ),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        state.updateGroupPassengerStatus(
                                          group.id,
                                          p.passengerId,
                                          RecoveryAcceptanceStatus.accepted,
                                        ),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(64, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      backgroundColor: AppColors.teal,
                                    ),
                                    child: const Text(
                                      'Accept',
                                      style: TextStyle(fontSize: 11.5),
                                    ),
                                  ),
                                ],
                              )
                            else
                              StatusBadge(
                                label: p.status.label,
                                color: color,
                                backgroundColor: bg,
                                compact: true,
                              ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
          if (!fullyRecovered)
            OutlinedButton.icon(
              onPressed: () {
                state.operatorResolveRemainingGroup();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Operator resolved remaining cases. Group marked recovered.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: const Text('Operator: Resolve Remaining Cases'),
            ),
        ],
      ),
    );
  }
}
