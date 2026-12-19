// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';

/// Driver Reliability & Cancellation Penalty + Passenger Reliability Profile.
/// Distinguishes public star ratings from internal reliability score.
class ReliabilityScreen extends StatelessWidget {
  const ReliabilityScreen({super.key, required this.isDriverMode});

  final bool isDriverMode;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isDriverMode
              ? 'Driver Reliability & Penalties'
              : 'Passenger Reliability',
        ),
      ),
      body: isDriverMode
          ? _DriverReliabilityView(state: state)
          : _PassengerReliabilityView(state: state),
    );
  }
}

class _DriverReliabilityView extends StatelessWidget {
  const _DriverReliabilityView({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final driver = state.currentDriver;
    final recentEvents = state.cancellations;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              // Circular gauge
              SizedBox(
                width: 82,
                height: 82,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 82,
                      height: 82,
                      child: CircularProgressIndicator(
                        value: driver.reliabilityScore / 100,
                        strokeWidth: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.tealBright,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          driver.reliabilityScore.toStringAsFixed(0),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Text(
                          'SCORE',
                          style: TextStyle(
                            color: AppColors.tealBright,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.name,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Public star rating (${driver.rating.toStringAsFixed(2)}★) is kept separate and NEVER auto-reduced by cancellations.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.80),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            MetricTile(
              label: 'Public Star Rating',
              value: '${driver.rating.toStringAsFixed(2)} ★',
              icon: Icons.star_rounded,
              accent: AppColors.warning,
              subtitle: 'Protected',
            ),
            MetricTile(
              label: 'Completion Rate',
              value: '${driver.completionRate.toStringAsFixed(1)}%',
              icon: Icons.task_alt_rounded,
              accent: AppColors.success,
            ),
            MetricTile(
              label: 'Justified Cancels',
              value: '${driver.justifiedCancellations}',
              icon: Icons.verified_user_outlined,
              accent: AppColors.teal,
              subtitle: '0 penalty',
            ),
            MetricTile(
              label: 'Unjustified Cancels',
              value: '${driver.unjustifiedCancellations}',
              icon: Icons.warning_amber_rounded,
              accent: AppColors.danger,
              subtitle: 'Reviewed',
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          color: AppColors.warningSoft,
          borderColor: AppColors.warning.withValues(alpha: 0.35),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.warning),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cancellation Penalty Policy',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: AppColors.navy,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Only confirmed unjustified cancellations after operator review reduce your internal reliability score (-3.5 pts). You may appeal any record below.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(
          title: 'Cancellation & Penalty History',
          subtitle: 'Includes appeal status & admin review verdict',
        ),
        const SizedBox(height: 10),
        ...recentEvents.map(
          (ev) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ev.routeLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      StatusBadge(
                        label: ev.verdict.label,
                        color: ev.verdict.color,
                        backgroundColor: ev.verdict.softColor,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ev.id} · ${ev.reason.label} · ${ev.timestampLabel}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ev.reliabilityDelta == 0
                        ? 'Penalty impact: None'
                        : 'Penalty impact: ${ev.reliabilityDelta.toStringAsFixed(1)} internal reliability pts',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ev.reliabilityDelta == 0
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _openAppealSheet(
                        context,
                        state,
                        'Appeal for ${ev.id}',
                        ev.id,
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: const Icon(Icons.gavel_rounded, size: 15),
                      label: const Text(
                        'Appeal / Dispute',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PassengerReliabilityView extends StatelessWidget {
  const _PassengerReliabilityView({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.currentPassenger;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.tealBlueGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              AvatarBadge(
                initials: p.initials,
                color: AppColors.navy,
                size: 56,
                verified: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    StatusBadge(
                      label:
                          '${p.statusLabel} · ${p.reliabilityScore.toStringAsFixed(0)}/100',
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      compact: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            MetricTile(
              label: 'Avg Driver Feedback',
              value: '${p.rating.toStringAsFixed(2)} ★',
              icon: Icons.star_rounded,
              accent: AppColors.warning,
            ),
            MetricTile(
              label: 'Completed Bookings',
              value: '${p.completedBookings}',
              icon: Icons.verified_rounded,
              accent: AppColors.success,
            ),
            MetricTile(
              label: 'No-Show History',
              value: '${p.noShowCount}',
              icon: Icons.person_off_outlined,
              accent: AppColors.teal,
              subtitle: 'Clean',
            ),
            MetricTile(
              label: 'Punctuality Record',
              value: '${p.punctualityRate.toStringAsFixed(1)}%',
              icon: Icons.schedule_rounded,
              accent: AppColors.blue,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Fair Record Protection',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Spot an incorrect no-show or unfair punctuality mark? Submit a dispute with trip context for human operator review.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _openAppealSheet(
                  context,
                  state,
                  'Passenger Reliability Record Appeal',
                  null,
                ),
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: const Text('Report Incorrect Record / Appeal'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Submitted Appeals & Review Status'),
        const SizedBox(height: 10),
        ...state.disputes.map(
          (d) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          d.subject,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      StatusBadge(
                        label: d.verdict.label,
                        color: d.verdict.color,
                        backgroundColor: d.verdict.softColor,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${d.id} · ${d.submittedDate}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    d.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void _openAppealSheet(
  BuildContext context,
  AppState state,
  String defaultSubject,
  String? cancellationId,
) {
  final subjectCtrl = TextEditingController(text: defaultSubject);
  final descCtrl = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Submit Appeal / Dispute',
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Explanation & evidence reference',
                hintText: 'Describe why this record should be reviewed...',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                state.submitDispute(
                  subject: subjectCtrl.text.trim(),
                  description: descCtrl.text.trim().isEmpty
                      ? 'Submitted via reliability dashboard for manual review.'
                      : descCtrl.text.trim(),
                  cancellationId: cancellationId,
                );
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Appeal submitted for operator review.'),
                  ),
                );
              },
              child: const Text('Submit Appeal'),
            ),
          ],
        ),
      );
    },
  );
}
