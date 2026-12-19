// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../services/fare_calculator.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/route_map_canvas.dart';

/// Shared Route Matching interface showcasing A → B → C → D corridor overlap.
class RouteMatchingScreen extends StatefulWidget {
  const RouteMatchingScreen({super.key, required this.ride});

  final SharedRide ride;

  @override
  State<RouteMatchingScreen> createState() => _RouteMatchingScreenState();
}

class _RouteMatchingScreenState extends State<RouteMatchingScreen> {
  int? _selectedSegment;

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final splits = FareCalculator.splitRouteFare(
      totalRouteDistanceKm: ride.totalDistanceKm,
      totalRouteFare: ride.totalRouteFare,
      passengers: ride.segments
          .map(
            (s) => FarePassengerInput(
              id: s.passengerId,
              label: s.passengerName,
              distanceKm:
                  (ride.stops[s.dropStopIndex].kmFromStart -
                          ride.stops[s.pickupStopIndex].kmFromStart)
                      .abs(),
              seats: s.seats,
            ),
          )
          .toList(),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Shared Route Matching')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RouteMapCanvas(
            stops: ride.stops,
            segments: ride.segments,
            highlightedSegmentIndex: _selectedSegment,
            height: 270,
            badgeText:
                '${ride.driver.name.split(' ').first} · ${ride.routeOverlapPercent.toStringAsFixed(0)}% Overlap',
          ),
          const SizedBox(height: 14),
          // Summary KPI strip
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Route Overlap',
                  value: '${ride.routeOverlapPercent.toStringAsFixed(0)}%',
                  icon: Icons.alt_route_rounded,
                  accent: AppColors.teal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricTile(
                  label: 'Extra Detour',
                  value: '+${ride.extraDetourKm.toStringAsFixed(1)} km',
                  icon: Icons.turn_right_rounded,
                  accent: AppColors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricTile(
                  label: 'Est. Time',
                  value: '${ride.estimatedMinutes}m',
                  icon: Icons.schedule_rounded,
                  accent: AppColors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Driver Corridor Stops',
            subtitle:
                '${ride.stops.map((s) => s.code).join(' → ')} · ${ride.totalDistanceKm.toStringAsFixed(0)} km · ${ride.availableSeats} seats open',
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: List.generate(ride.stops.length, (i) {
                final stop = ride.stops[i];
                final isLast = i == ride.stops.length - 1;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: i == 0
                                ? AppColors.blue
                                : (isLast ? AppColors.teal : AppColors.navy),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            stop.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 28,
                            color: AppColors.border,
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                stop.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${stop.kmFromStart.toStringAsFixed(0)} km',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Passenger Overlap Segments',
            subtitle: 'Tap a passenger to isolate their corridor on the map',
            actionLabel: _selectedSegment != null ? 'Show all' : null,
            onAction: _selectedSegment != null
                ? () => setState(() => _selectedSegment = null)
                : null,
          ),
          const SizedBox(height: 10),
          if (ride.segments.isEmpty)
            const AppCard(
              child: Text(
                'No passenger segments booked yet. This driver corridor is open for matching.',
              ),
            )
          else
            ...List.generate(ride.segments.length, (i) {
              final seg = ride.segments[i];
              final startStop = ride.stops[seg.pickupStopIndex];
              final endStop = ride.stops[seg.dropStopIndex];
              final km = (endStop.kmFromStart - startStop.kmFromStart).abs();
              final split = i < splits.length ? splits[i] : null;
              final selected = _selectedSegment == i;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => setState(
                    () => _selectedSegment = selected ? null : i,
                  ),
                  borderColor: selected ? seg.color : AppColors.borderLight,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: seg.color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              seg.passengerName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          StatusBadge(
                            label: '${startStop.code} → ${endStop.code}',
                            color: seg.color,
                            backgroundColor: seg.color.withValues(alpha: 0.12),
                            compact: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Visual horizontal segment bar
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final totalKm = ride.totalDistanceKm <= 0
                              ? 1
                              : ride.totalDistanceKm;
                          final startFrac = startStop.kmFromStart / totalKm;
                          final endFrac = endStop.kmFromStart / totalKm;
                          return Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  left: constraints.maxWidth * startFrac,
                                  width:
                                      (constraints.maxWidth *
                                              (endFrac - startFrac))
                                          .clamp(12, constraints.maxWidth),
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: seg.color,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            '${km.toStringAsFixed(0)} km · ${seg.seats} seat${seg.seats > 1 ? 's' : ''}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Spacer(),
                          if (split != null)
                            Text(
                              'Auto-split: ₹${split.finalFare.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.navy,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
