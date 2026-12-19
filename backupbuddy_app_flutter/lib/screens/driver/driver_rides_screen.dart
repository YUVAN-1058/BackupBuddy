// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../recovery/cancellation_screen.dart';
import '../recovery/route_matching_screen.dart';
import '../shared/ratings_screen.dart';

class DriverRidesScreen extends StatelessWidget {
  const DriverRidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final activeRides = state.rides.where((r) => r.isActive).toList();
    final upcomingRides = state.rides.where((r) => !r.isActive).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manage Rides'),
          bottom: TabBar(
            labelColor: AppColors.blue,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.blue,
            tabs: [
              Tab(text: 'Active (${activeRides.length})'),
              Tab(text: 'Upcoming (${upcomingRides.length})'),
              Tab(text: 'Requests (${state.pendingRequestCount})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildRideList(context, activeRides, isActive: true),
            _buildRideList(context, upcomingRides, isActive: false),
            _buildRequestsList(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildRideList(
    BuildContext context,
    List<dynamic> rides, {
    required bool isActive,
  }) {
    if (rides.isEmpty) {
      return EmptyStateView(
        icon: Icons.directions_car_outlined,
        title: isActive ? 'No Active Rides' : 'No Upcoming Rides',
        message: 'Publish a new shared route from Offer Ride to get started.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: rides.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final ride = rides[idx];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${ride.origin} → ${ride.destination}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  StatusBadge(
                    label: isActive ? 'Active' : 'Upcoming',
                    color: isActive ? AppColors.teal : AppColors.blue,
                    backgroundColor: isActive
                        ? AppColors.tealSoft
                        : AppColors.blueSoft,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${ride.id} · ${ride.dateLabel} · ${ride.departureTime} · ${ride.availableSeats}/${ride.totalSeats} seats open',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              if (ride.segments.isNotEmpty) ...[
                const Text(
                  'Passengers on Route',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                ...ride.segments.map<Widget>((seg) {
                  final pickup = ride.stops[seg.pickupStopIndex].name;
                  final drop = ride.stops[seg.dropStopIndex].name;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: seg.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${seg.passengerName}: $pickup → $drop (${seg.seats} seat)',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 10),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RouteMatchingScreen(ride: ride),
                      ),
                    ),
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: const Text('Corridor Map'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CancellationCenterScreen(
                          initialTab: 1,
                          rideToCancel: ride,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Cancel Ride'),
                  ),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RatingsScreen(
                          isPassengerRatingDriver: false,
                          targetName: ride.segments.isNotEmpty
                              ? ride.segments.first.passengerName
                              : 'Priya Menon',
                          rideRoute: '${ride.origin} → ${ride.destination}',
                          isTripCompleted: true,
                        ),
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                    ),
                    icon: const Icon(Icons.star_rounded, size: 16),
                    label: const Text('Rate Passenger'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestsList(BuildContext context, AppState state) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, idx) {
        final req = state.requests[idx];
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AvatarBadge(
                    initials: req.passengerInitials,
                    color: AppColors.blue,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req.passengerName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        RatingPill(rating: req.passengerRating, compact: true),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: req.status,
                    color: req.status == 'Accepted'
                        ? AppColors.success
                        : (req.status == 'Rejected'
                              ? AppColors.danger
                              : AppColors.warning),
                    backgroundColor: req.status == 'Accepted'
                        ? AppColors.successSoft
                        : (req.status == 'Rejected'
                              ? AppColors.dangerSoft
                              : AppColors.warningSoft),
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InfoRow(label: 'Pickup', value: req.pickup),
              InfoRow(label: 'Drop-off', value: req.drop),
              InfoRow(
                label: 'Seats requested',
                value:
                    '${req.seatsRequested} · ${req.distanceKm.toStringAsFixed(0)} km',
              ),
              InfoRow(
                label: 'Estimated fare contribution',
                value: '₹${req.estimatedFare.toStringAsFixed(0)}',
                bold: true,
              ),
              if (req.status == 'Pending') ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                        onPressed: () =>
                            state.respondToBookingRequest(req.id, false),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.teal,
                        ),
                        onPressed: () =>
                            state.respondToBookingRequest(req.id, true),
                        child: const Text('Accept'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
