// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/route_map_canvas.dart';
import '../recovery/group_recovery_screen.dart';
import '../recovery/route_matching_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final availableVehicles = state.drivers.where((d) => d.isAvailable).length;
    final unresolvedPax =
        state.totalGroupPassengers - state.confirmedGroupPassengers;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('admin_back_btn'),
          tooltip: 'Back to Welcome',
          onPressed: () {
            state.signOut();
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy),
        ),
        title: const Text('Fleet Operator Command'),
        actions: [
          TextButton.icon(
            onPressed: () => state.switchRole(UserRole.passenger),
            icon: const Icon(Icons.swap_horiz_rounded, size: 17),
            label: const Text('Passenger'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoDataBanner(),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: isWide ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: isWide ? 1.55 : 1.48,
            children: [
              const MetricTile(
                label: 'Registered Passengers',
                value: '1,248',
                icon: Icons.groups_outlined,
                accent: AppColors.blue,
                subtitle: '+8.4%',
              ),
              MetricTile(
                label: 'Total Drivers',
                value: '${state.drivers.length}',
                icon: Icons.badge_outlined,
                accent: AppColors.navy,
                subtitle: '$availableVehicles active',
                onTap: () => onNavigate(1),
              ),
              MetricTile(
                label: 'Active Rides',
                value: '${state.rides.length}',
                icon: Icons.directions_car_rounded,
                accent: AppColors.teal,
                onTap: () => onNavigate(2),
              ),
              MetricTile(
                label: 'Available Vehicles',
                value: '$availableVehicles',
                icon: Icons.local_taxi_outlined,
                accent: AppColors.success,
              ),
              MetricTile(
                label: 'Cancelled Rides',
                value: '${state.cancellations.length}',
                icon: Icons.cancel_outlined,
                accent: AppColors.danger,
                onTap: () => onNavigate(3),
              ),
              const MetricTile(
                label: 'Recovered Rides',
                value: '92.4%',
                icon: Icons.sync_rounded,
                accent: AppColors.info,
                subtitle: 'SLA met',
              ),
              MetricTile(
                label: 'Pending Recoveries',
                value:
                    '${state.cancellations.where((c) => c.verdict == ReviewVerdict.pendingReview).length}',
                icon: Icons.hourglass_top_rounded,
                accent: AppColors.warning,
                onTap: () => onNavigate(3),
              ),
              MetricTile(
                label: 'Unresolved Cases',
                value: '$unresolvedPax pax',
                icon: Icons.support_agent_rounded,
                accent: unresolvedPax > 0
                    ? AppColors.danger
                    : AppColors.success,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const GroupRecoveryScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Cancellation analytics chart card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  title: 'Cancellation Analytics (Justified vs Unjustified)',
                  subtitle: 'Weekly breakdown across active corridors',
                ),
                const SizedBox(height: 16),
                const SizedBox(
                  height: 150,
                  child: _BarAnalyticsChart(
                    data: [
                      ('Mon', 4, 1),
                      ('Tue', 3, 0),
                      ('Wed', 5, 2),
                      ('Thu', 2, 1),
                      ('Fri', 6, 1),
                      ('Sat', 3, 1),
                      ('Sun', 2, 0),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _MiniLegend(color: AppColors.teal, label: 'Justified'),
                    SizedBox(width: 18),
                    _MiniLegend(color: AppColors.danger, label: 'Unjustified'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: 'Group Recovery Watchlist',
            actionLabel: 'Open matrix',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GroupRecoveryScreen()),
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GroupRecoveryScreen()),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.groups_rounded, color: AppColors.blue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'RIDE-9921 Multi-Vehicle Split (${state.confirmedGroupPassengers}/${state.totalGroupPassengers} confirmed)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    StatusBadge(
                      label: state.isGroupFullyRecovered
                          ? 'Recovered'
                          : 'Needs Action',
                      color: state.isGroupFullyRecovered
                          ? AppColors.success
                          : AppColors.warning,
                      backgroundColor: state.isGroupFullyRecovered
                          ? AppColors.successSoft
                          : AppColors.warningSoft,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.totalGroupPassengers == 0
                        ? 0
                        : state.confirmedGroupPassengers /
                              state.totalGroupPassengers,
                    minHeight: 8,
                    backgroundColor: AppColors.surfaceMuted,
                    valueColor: const AlwaysStoppedAnimation(AppColors.teal),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminFleetScreen extends StatelessWidget {
  const AdminFleetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Fleet Management'),
          bottom: const TabBar(
            labelColor: AppColors.blue,
            unselectedLabelColor: AppColors.textMuted,
            tabs: [
              Tab(text: 'Drivers & Vehicles'),
              Tab(text: 'Passengers'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.drivers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final d = state.drivers[idx];
                return AppCard(
                  child: Row(
                    children: [
                      AvatarBadge(
                        initials: d.initials,
                        color: d.avatarColor,
                        size: 48,
                        verified: d.isVerified,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${d.vehicle.model} · ${d.vehicle.registrationNumber}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                RatingPill(rating: d.rating, compact: true),
                                ReliabilityPill(
                                  score: d.reliabilityScore,
                                  compact: true,
                                ),
                                StatusBadge(
                                  label: d.isAvailable ? 'Online' : 'Offline',
                                  color: d.isAvailable
                                      ? AppColors.success
                                      : AppColors.textMuted,
                                  backgroundColor: d.isAvailable
                                      ? AppColors.successSoft
                                      : AppColors.surfaceMuted,
                                  compact: true,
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
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.passengers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final p = state.passengers[idx];
                return AppCard(
                  child: Row(
                    children: [
                      AvatarBadge(
                        initials: p.initials,
                        color: p.avatarColor,
                        size: 46,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${p.completedBookings} rides · ${p.noShowCount} no-shows · ${p.punctualityRate.toStringAsFixed(0)}% on time',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(
                              label: p.statusLabel,
                              color: p.noShowCount > 1
                                  ? AppColors.warning
                                  : AppColors.teal,
                              backgroundColor: p.noShowCount > 1
                                  ? AppColors.warningSoft
                                  : AppColors.tealSoft,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                      RatingPill(rating: p.rating, compact: true),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AdminRidesScreen extends StatelessWidget {
  const AdminRidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Ride Monitoring & Moderation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RouteMapCanvas(
            stops: state.rides.first.stops,
            segments: state.rides.first.segments,
            height: 220,
            badgeText: 'Fleet Live Corridor Monitor',
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Active & Scheduled Rides'),
          const SizedBox(height: 10),
          ...state.rides.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RouteMatchingScreen(ride: r),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${r.id} · ${r.origin} → ${r.destination}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Driver: ${r.driver.name} · ${r.departureTime} · ${r.availableSeats}/${r.totalSeats} open',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '${r.routeOverlapPercent.toStringAsFixed(0)}%',
                      color: AppColors.teal,
                      backgroundColor: AppColors.tealSoft,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const SectionHeader(
            title: 'Rating Moderation Queue',
            subtitle: 'Flagged reviews held for operator verification',
          ),
          const SizedBox(height: 10),
          ...state.ratings.map(
            (rt) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                borderColor: rt.isFlagged
                    ? AppColors.warning
                    : AppColors.borderLight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${rt.fromName} → ${rt.toName}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        RatingPill(rating: rt.overallStars, compact: true),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rt.comment,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StatusBadge(
                          label: rt.isFlagged ? 'Flagged' : 'Approved',
                          color: rt.isFlagged
                              ? AppColors.warning
                              : AppColors.success,
                          backgroundColor: rt.isFlagged
                              ? AppColors.warningSoft
                              : AppColors.successSoft,
                          compact: true,
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => state.toggleFlagRating(rt.id),
                          child: Text(
                            rt.isFlagged ? 'Approve Review' : 'Flag Review',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminRecoveryScreen extends StatelessWidget {
  const AdminRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Investigations & Disputes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GroupRecoveryScreen()),
            ),
            icon: const Icon(Icons.groups_rounded),
            label: Text(
              'Manage 8-Pax Group Recovery (${state.confirmedGroupPassengers}/${state.totalGroupPassengers})',
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Cancellation Investigation Queue',
            subtitle:
                'Only confirmed Unjustified reviews reduce driver internal reliability score',
          ),
          const SizedBox(height: 10),
          ...state.cancellations.map(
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
                            '${ev.id} · ${ev.driverName}',
                            style: Theme.of(context).textTheme.titleLarge,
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
                      '${ev.routeLabel} · ${ev.reason.label}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ev.notes,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => state.reviewCancellation(
                              ev.id,
                              ReviewVerdict.justified,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.success,
                            ),
                            child: const Text('Mark Justified'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => state.reviewCancellation(
                              ev.id,
                              ReviewVerdict.unjustified,
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.danger,
                            ),
                            child: const Text('Unjustified (-3.5)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const SectionHeader(title: 'Dispute Resolution Queue'),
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
                    Text(
                      '${d.userName} (${d.userRole}) · ${d.submittedDate}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          minimumSize: const Size(0, 38),
                        ),
                        onPressed: () => state.resolveDispute(
                          d.id,
                          ReviewVerdict.justified,
                          'Evidence verified by operator.',
                        ),
                        child: const Text('Accept Appeal'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final avgReliability =
        state.drivers.fold<double>(
          0,
          (sum, d) => sum + d.reliabilityScore,
        ) /
        state.drivers.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Recovery & Reliability Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusBadge(
                  label: 'MONTHLY SNAPSHOT · DEC 2026',
                  color: AppColors.tealBright,
                  backgroundColor: Color(0x2814B8A6),
                  compact: true,
                ),
                const SizedBox(height: 10),
                Text(
                  '${avgReliability.toStringAsFixed(1)}% Fleet Reliability',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Zero stranded passengers on 92.4% of driver-cancelled corridors within 12 minutes.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.80),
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
                  'Key Recovery Metrics',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                const InfoRow(label: 'Total Shared Journeys', value: '3,412'),
                const InfoRow(
                  label: 'Avg Route Overlap Efficiency',
                  value: '90.6%',
                  valueColor: AppColors.teal,
                ),
                const InfoRow(
                  label: 'Median Backup Dispatch Time',
                  value: '6.4 min',
                ),
                const InfoRow(
                  label: 'Group Recovery Success Rate',
                  value: '94.1%',
                  valueColor: AppColors.success,
                ),
                const InfoRow(
                  label: 'Justified Cancellation Share',
                  value: '72.0%',
                ),
                const InfoRow(
                  label: 'Appeals Overturned Fairly',
                  value: '18.5%',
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
                  'Driver Reliability Leaderboard',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...state.drivers.map(
                  (d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                d.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            Text(
                              '${d.reliabilityScore.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: d.reliabilityScore / 100,
                            minHeight: 7,
                            backgroundColor: AppColors.surfaceMuted,
                            valueColor: AlwaysStoppedAnimation(
                              d.reliabilityScore >= 92
                                  ? AppColors.teal
                                  : AppColors.blue,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarAnalyticsChart extends StatelessWidget {
  const _BarAnalyticsChart({required this.data});
  final List<(String, int, int)> data;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: data.map((entry) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  width: 12,
                  height: (entry.$2 * 16).toDouble().clamp(6, 105),
                  decoration: BoxDecoration(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 12,
                  height: (entry.$3 * 16).toDouble().clamp(4, 105),
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              entry.$1,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _MiniLegend extends StatelessWidget {
  const _MiniLegend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
