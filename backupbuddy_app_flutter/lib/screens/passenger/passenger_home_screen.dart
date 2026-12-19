// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/ride_card.dart';
import '../recovery/backup_matching_screen.dart';
import '../recovery/cancellation_screen.dart';
import '../recovery/fare_splitting_screen.dart';
import '../recovery/group_recovery_screen.dart';
import '../recovery/route_matching_screen.dart';
import '../shared/reliability_screen.dart';
import '../shared/safety_screen.dart';
import 'join_ride_screen.dart';

class PassengerHomeScreen extends StatefulWidget {
  const PassengerHomeScreen({
    super.key,
    required this.onFindRide,
    required this.onOpenBookings,
    required this.onOpenNotifications,
  });

  final VoidCallback onFindRide;
  final VoidCallback onOpenBookings;
  final VoidCallback onOpenNotifications;

  @override
  State<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends State<PassengerHomeScreen> {
  final _pickupCtrl = TextEditingController(text: 'Indiranagar Metro');
  final _destCtrl = TextEditingController(text: 'Electronic City Ph-1');
  int _passengers = 1;
  String _dateLabel = 'Today, 08:45 AM';

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final p = state.currentPassenger;
    final rides = state.rides;
    final recentBooking = state.bookings.first;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Top bar with back, brand & notification + safety
            Row(
              children: [
                IconButton(
                  key: const Key('passenger_back_btn'),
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
                  tooltip: 'Safety & SOS',
                  icon: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.danger,
                  ),
                ),
                IconButton(
                  onPressed: widget.onOpenNotifications,
                  icon: Badge(
                    isLabelVisible: state.unreadNotificationCount > 0,
                    label: Text('${state.unreadNotificationCount}'),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Greeting + Location banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.elevatedShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AvatarBadge(
                        initials: p.initials,
                        color: AppColors.teal,
                        size: 46,
                        verified: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${state.userName.split(' ').first}',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(color: Colors.white),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.my_location_rounded,
                                  size: 13,
                                  color: AppColors.tealBright,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Indiranagar 100ft Rd, Bengaluru',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withValues(
                                        alpha: 0.78,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: '${p.reliabilityScore.toStringAsFixed(0)}%',
                        color: AppColors.tealBright,
                        backgroundColor: Colors.white.withValues(alpha: 0.14),
                        icon: Icons.verified_rounded,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Search Box inside hero
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _pickupCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Pickup location',
                            prefixIcon: Icon(
                              Icons.radio_button_checked_rounded,
                              color: AppColors.blue,
                              size: 18,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _destCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Destination',
                            prefixIcon: Icon(
                              Icons.location_on_rounded,
                              color: AppColors.teal,
                              size: 18,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _dateLabel = _dateLabel.contains('Today')
                                        ? 'Tomorrow, 09:00 AM'
                                        : 'Today, 08:45 AM';
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                        size: 15,
                                        color: AppColors.navy,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          _dateLabel,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.border),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 36,
                                      ),
                                      onPressed: () {
                                        if (_passengers > 1) {
                                          setState(() => _passengers--);
                                        }
                                      },
                                      icon: const Icon(Icons.remove, size: 16),
                                    ),
                                    Text(
                                      '$_passengers pax',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 28,
                                        minHeight: 36,
                                      ),
                                      onPressed: () {
                                        if (_passengers < 6) {
                                          setState(() => _passengers++);
                                        }
                                      },
                                      icon: const Icon(Icons.add, size: 16),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: widget.onFindRide,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.teal,
                            ),
                            icon: const Icon(Icons.search_rounded, size: 18),
                            label: const Text('Find Shared Ride'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Live Recovery Banner (highlight Backup Buddy core innovation)
            if (state.recoveryActive)
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CancellationCenterScreen(),
                  ),
                ),
                color: AppColors.dangerSoft,
                borderColor: AppColors.danger.withValues(alpha: 0.35),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.sync_problem_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cancellation Recovery Active',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              color: Color(0xFF7F1D1D),
                            ),
                          ),
                          Text(
                            '3 backup drivers matched · Tap to review & approve.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.danger,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            // Quick Feature Grid
            const SectionHeader(title: 'Backup Buddy Smart Tools'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.25,
              children: [
                _QuickTile(
                  icon: Icons.alt_route_rounded,
                  label: 'Route Matching',
                  sub: 'A → B → C → D',
                  color: AppColors.blue,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RouteMatchingScreen(ride: rides.first),
                    ),
                  ),
                ),
                _QuickTile(
                  icon: Icons.calculate_rounded,
                  label: 'Fare Split Engine',
                  sub: 'Auto distance math',
                  color: AppColors.teal,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FareSplittingScreen(),
                    ),
                  ),
                ),
                _QuickTile(
                  icon: Icons.sync_rounded,
                  label: 'Backup Drivers',
                  sub: 'Approve replacement',
                  color: const Color(0xFF0284C7),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const BackupMatchingScreen(),
                    ),
                  ),
                ),
                _QuickTile(
                  icon: Icons.groups_rounded,
                  label: 'Group Recovery',
                  sub: '8 pax · 3 vehicles',
                  color: const Color(0xFF6366F1),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const GroupRecoveryScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeader(
              title: 'Available Shared Rides',
              actionLabel: 'See all',
              onAction: widget.onFindRide,
            ),
            const SizedBox(height: 10),
            ...rides
                .take(2)
                .map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SharedRideCard(
                      ride: r,
                      onViewDetails: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RouteMatchingScreen(ride: r),
                        ),
                      ),
                      onJoinRide: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => JoinRideScreen(ride: r),
                        ),
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 6),
            SectionHeader(
              title: 'Recent Booking & Quick Access',
              actionLabel: 'Ride history',
              onAction: widget.onOpenBookings,
            ),
            const SizedBox(height: 10),
            AppCard(
              onTap: widget.onOpenBookings,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: recentBooking.status.softColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.directions_car_rounded,
                      color: recentBooking.status.color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${recentBooking.pickupName} → ${recentBooking.dropName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${recentBooking.dateLabel} · OTP ${recentBooking.boardingOtp}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: recentBooking.status.label,
                    color: recentBooking.status.color,
                    backgroundColor: recentBooking.status.softColor,
                    compact: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ReliabilityScreen(isDriverMode: false),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.teal,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'My Passenger Reliability Profile',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  ReliabilityPill(score: p.reliabilityScore, compact: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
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
