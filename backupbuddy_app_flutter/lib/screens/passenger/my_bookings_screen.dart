// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../recovery/cancellation_screen.dart';
import '../shared/ratings_screen.dart';
import '../shared/safety_screen.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final categories = const [
      (BookingStatus.upcoming, 'Upcoming'),
      (BookingStatus.active, 'Active'),
      (BookingStatus.completed, 'Completed'),
      (BookingStatus.cancelled, 'Cancelled'),
      (BookingStatus.recovered, 'Recovered'),
    ];

    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings & History'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppColors.blue,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.blue,
            tabs: categories.map((c) => Tab(text: c.$2)).toList(),
          ),
        ),
        body: TabBarView(
          children: categories.map((c) {
            final filtered = state.bookings
                .where((b) => b.status == c.$1)
                .toList();
            if (filtered.isEmpty) {
              return EmptyStateView(
                icon: Icons.event_note_outlined,
                title: 'No ${c.$2} Rides',
                message:
                    'Your ${c.$2.toLowerCase()} bookings will appear here automatically.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) => _BookingCard(booking: filtered[idx]),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarBadge(
                initials: booking.ride.driver.initials,
                color: booking.ride.driver.avatarColor,
                size: 42,
                verified: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.ride.driver.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${booking.id} · ${booking.dateLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: booking.status.label,
                color: booking.status.color,
                backgroundColor: booking.status.softColor,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${booking.pickupName} → ${booking.dropName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${booking.distanceKm.toStringAsFixed(0)} km · ${booking.seats} seat${booking.seats > 1 ? 's' : ''} · Boarding OTP: ${booking.boardingOtp}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${booking.fare.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (booking.recoveredFromDriver != null) ...[
            const SizedBox(height: 8),
            StatusBadge(
              label: 'Recovered from ${booking.recoveredFromDriver}',
              color: AppColors.info,
              backgroundColor: AppColors.infoSoft,
              icon: Icons.sync_rounded,
              compact: true,
            ),
          ],
          if (booking.cancellationReason != null &&
              booking.status == BookingStatus.cancelled) ...[
            const SizedBox(height: 8),
            Text(
              'Reason: ${booking.cancellationReason}',
              style: const TextStyle(fontSize: 12, color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (booking.status == BookingStatus.active ||
                  booking.status == BookingStatus.upcoming)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            SafetyHubScreen(boardingOtp: booking.boardingOtp),
                      ),
                    ),
                    icon: const Icon(Icons.shield_outlined, size: 17),
                    label: const Text('Safety / OTP'),
                  ),
                ),
              if (booking.status == BookingStatus.cancelled)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CancellationCenterScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.sync_rounded, size: 17),
                    label: const Text('View Recovery'),
                  ),
                ),
              if (booking.status == BookingStatus.completed ||
                  booking.status == BookingStatus.recovered) ...[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: booking.hasRated
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RatingsScreen(
                                isPassengerRatingDriver: true,
                                targetName: booking.ride.driver.name,
                                rideRoute:
                                    '${booking.pickupName} → ${booking.dropName}',
                                bookingId: booking.id,
                                isTripCompleted: true,
                              ),
                            ),
                          ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                    ),
                    icon: Icon(
                      booking.hasRated
                          ? Icons.check_rounded
                          : Icons.star_rounded,
                      size: 17,
                    ),
                    label: Text(
                      booking.hasRated ? 'Rated' : 'Rate Driver',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
