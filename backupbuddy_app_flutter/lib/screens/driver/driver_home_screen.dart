// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/common_widgets.dart';
import '../recovery/backup_matching_screen.dart';
import '../recovery/cancellation_screen.dart';
import '../recovery/route_matching_screen.dart';
import '../shared/ratings_screen.dart';
import '../shared/reliability_screen.dart';
import '../shared/safety_screen.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({
    super.key,
    required this.onOfferRide,
    required this.onOpenMyRides,
  });

  final VoidCallback onOfferRide;
  final VoidCallback onOpenMyRides;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final driver = state.currentDriver;
    final pendingRequests = state.requests
        .where((r) => r.status == 'Pending')
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('driver_back_btn'),
                  tooltip: 'Back to Welcome',
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    state.signOut();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(width: 4),
                const BackupBuddyWordmark(logoSize: 30),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SafetyHubScreen()),
                  ),
                  icon: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Driver Hero Card with Availability Switch
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.elevatedShadow,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      AvatarBadge(
                        initials: driver.initials,
                        color: AppColors.blueBright,
                        size: 52,
                        verified: driver.isVerified,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driver.name,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(color: Colors.white),
                            ),
                            Text(
                              '${driver.vehicle.model} · ${driver.vehicle.registrationNumber}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const VerificationBadge(compact: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Availability toggle strip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: driver.isAvailable
                                ? AppColors.tealBright
                                : AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            driver.isAvailable
                                ? 'Available for Shared & Backup Rides'
                                : 'Currently Unavailable',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Switch(
                          value: driver.isAvailable,
                          activeThumbColor: AppColors.tealBright,
                          onChanged: state.toggleDriverAvailability,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _DriverHeroStat(
                          label: "Today's Earnings",
                          value: '₹${driver.todayEarnings.toStringAsFixed(0)}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DriverHeroStat(
                          label: 'Reliability Score',
                          value:
                              '${driver.reliabilityScore.toStringAsFixed(0)}%',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DriverHeroStat(
                          label: 'Avg Rating',
                          value: '${driver.rating.toStringAsFixed(2)}★',
                        ),
                      ),
                    ],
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
                  label: 'Completed Rides',
                  value: '${driver.completedRides}',
                  icon: Icons.check_circle_outline_rounded,
                  accent: AppColors.success,
                  subtitle: '${driver.completionRate.toStringAsFixed(0)}%',
                ),
                MetricTile(
                  label: 'Cancellations',
                  value: '${driver.totalCancellations}',
                  icon: Icons.cancel_outlined,
                  accent: AppColors.warning,
                  subtitle: '${driver.justifiedCancellations} justified',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const ReliabilityScreen(isDriverMode: true),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Primary CTAs
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onOfferRide,
                    icon: const Icon(Icons.add_road_rounded),
                    label: const Text('Offer a Ride'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BackupMatchingScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.sync_rounded),
                    label: const Text('Backup Requests'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeader(
              title: 'Incoming Booking Requests (${pendingRequests.length})',
              actionLabel: 'Manage all',
              onAction: onOpenMyRides,
            ),
            const SizedBox(height: 10),
            if (pendingRequests.isEmpty)
              const AppCard(
                child: Text(
                  'All incoming requests reviewed. New passenger matches will appear here.',
                ),
              )
            else
              ...pendingRequests.map(
                (req) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AvatarBadge(
                              initials: req.passengerInitials,
                              color: AppColors.teal,
                              size: 42,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    req.passengerName,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${req.pickup} → ${req.drop} · ${req.seatsRequested} seat',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            RatingPill(
                              rating: req.passengerRating,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              '₹${req.estimatedFare.toStringAsFixed(0)} · ${req.distanceKm.toStringAsFixed(0)} km',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                            const Spacer(),
                            OutlinedButton(
                              onPressed: () =>
                                  state.respondToBookingRequest(req.id, false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                minimumSize: const Size(74, 38),
                              ),
                              child: const Text('Reject'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () =>
                                  state.respondToBookingRequest(req.id, true),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.teal,
                                minimumSize: const Size(82, 38),
                              ),
                              child: const Text('Accept'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 14),
            const SectionHeader(title: 'Driver Tools & Reputation'),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.alt_route_rounded,
                      color: AppColors.blue,
                    ),
                    title: const Text(
                      'Shared Corridor Map',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            RouteMatchingScreen(ride: state.rides.first),
                      ),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.shield_outlined,
                      color: AppColors.teal,
                    ),
                    title: const Text(
                      'Reliability & Penalty Dashboard',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const ReliabilityScreen(isDriverMode: true),
                      ),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.cancel_schedule_send_outlined,
                      color: AppColors.danger,
                    ),
                    title: const Text(
                      'Report Ride Cancellation',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CancellationCenterScreen(
                          initialTab: 1,
                          rideToCancel: state.rides.first,
                        ),
                      ),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.star_outline_rounded,
                      color: AppColors.warning,
                    ),
                    title: const Text(
                      'Rate Completed Passenger',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const RatingsScreen(
                          isPassengerRatingDriver: false,
                          targetName: 'Priya Menon',
                          rideRoute: 'Koramangala → Electronic City',
                          isTripCompleted: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverHeroStat extends StatelessWidget {
  const _DriverHeroStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}
