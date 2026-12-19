// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../services/fare_calculator.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/fare_breakdown_card.dart';
import '../../widgets/route_map_canvas.dart';

class JoinRideScreen extends StatefulWidget {
  const JoinRideScreen({super.key, required this.ride});

  final SharedRide ride;

  @override
  State<JoinRideScreen> createState() => _JoinRideScreenState();
}

class _JoinRideScreenState extends State<JoinRideScreen> {
  late int _pickupIdx;
  late int _dropIdx;
  int _seats = 1;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _pickupIdx = 0;
    _dropIdx = widget.ride.stops.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final state = AppStateScope.of(context);
    final breakdown = FareCalculator.estimateJoinFare(
      ride: ride,
      pickupIndex: _pickupIdx,
      dropIndex: _dropIdx,
      seats: _seats,
    );

    final previewSegments = [
      ...ride.segments,
      PassengerSegment(
        passengerId: 'you',
        passengerName: 'You',
        pickupStopIndex: _pickupIdx,
        dropStopIndex: _dropIdx,
        seats: _seats,
        color: AppColors.warning,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Join Shared Ride')),
      body: _confirmed
          ? EmptyStateView(
              icon: Icons.verified_rounded,
              title: 'Booking Confirmed!',
              message:
                  'Your seat on ${ride.id} with ${ride.driver.name} is reserved.\nBoarding OTP: ${ride.boardingOtp}\nFinal Fare: ₹${breakdown.finalFare.toStringAsFixed(0)}',
              actionLabel: 'Back to Rides',
              onAction: () => Navigator.of(context).pop(),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RouteMapCanvas(
                  stops: ride.stops,
                  segments: previewSegments,
                  height: 205,
                  badgeText:
                      '${ride.routeOverlapPercent.toStringAsFixed(0)}% Route Match',
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Row(
                    children: [
                      AvatarBadge(
                        initials: ride.driver.initials,
                        color: ride.driver.avatarColor,
                        size: 48,
                        verified: ride.driver.isVerified,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ride.driver.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${ride.driver.vehicle.model} · ${ride.driver.vehicle.registrationNumber}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      ReliabilityPill(
                        score: ride.driver.reliabilityScore,
                        compact: true,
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
                        'Select Journey Segment',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _pickupIdx,
                        decoration: const InputDecoration(
                          labelText: 'Pickup point',
                          prefixIcon: Icon(
                            Icons.radio_button_checked_rounded,
                            color: AppColors.blue,
                          ),
                        ),
                        items: List.generate(ride.stops.length - 1, (i) {
                          final s = ride.stops[i];
                          return DropdownMenuItem(
                            value: i,
                            child: Text('${s.code} · ${s.name}'),
                          );
                        }),
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() {
                            _pickupIdx = v;
                            if (_dropIdx <= _pickupIdx) {
                              _dropIdx = (_pickupIdx + 1).clamp(
                                0,
                                ride.stops.length - 1,
                              );
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _dropIdx,
                        decoration: const InputDecoration(
                          labelText: 'Drop-off point',
                          prefixIcon: Icon(
                            Icons.location_on_rounded,
                            color: AppColors.teal,
                          ),
                        ),
                        items: List.generate(ride.stops.length, (i) {
                          if (i <= _pickupIdx) return null;
                          final s = ride.stops[i];
                          return DropdownMenuItem(
                            value: i,
                            child: Text('${s.code} · ${s.name}'),
                          );
                        }).whereType<DropdownMenuItem<int>>().toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _dropIdx = v);
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Number of seats',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            onPressed: _seats > 1
                                ? () => setState(() => _seats--)
                                : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$_seats',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton.outlined(
                            onPressed: _seats < ride.availableSeats
                                ? () => setState(() => _seats++)
                                : null,
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FareBreakdownCard(breakdown: breakdown),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    state.confirmBooking(
                      ride: ride,
                      pickupName: ride.stops[_pickupIdx].name,
                      dropName: ride.stops[_dropIdx].name,
                      seats: _seats,
                      distanceKm: breakdown.distanceKm,
                      fare: breakdown.finalFare,
                    );
                    setState(() => _confirmed = true);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(
                    'Confirm Booking · ₹${breakdown.finalFare.toStringAsFixed(0)}',
                  ),
                ),
              ],
            ),
    );
  }
}
