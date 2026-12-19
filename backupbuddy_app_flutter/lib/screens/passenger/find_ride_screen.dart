// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/ride_card.dart';
import '../../widgets/route_map_canvas.dart';
import '../recovery/route_matching_screen.dart';
import 'join_ride_screen.dart';

class FindRideScreen extends StatefulWidget {
  const FindRideScreen({super.key});

  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen> {
  String _query = '';
  String _filter = 'All';
  bool _showMap = true;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    var rides = state.rides.where((r) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return r.origin.toLowerCase().contains(q) ||
          r.destination.toLowerCase().contains(q) ||
          r.driver.name.toLowerCase().contains(q);
    }).toList();

    if (_filter == 'High Reliability') {
      rides = rides.where((r) => r.driver.reliabilityScore >= 94).toList();
    } else if (_filter == 'Backup Ready') {
      rides = rides.where((r) => r.isBackupCandidate).toList();
    } else if (_filter == 'EV / Hybrid') {
      rides = rides
          .where(
            (r) =>
                r.driver.vehicle.fuelType == 'Electric' ||
                r.driver.vehicle.fuelType == 'Hybrid',
          )
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Shared Ride'),
        actions: [
          IconButton(
            tooltip: _showMap ? 'Hide Map' : 'Show Map',
            onPressed: () => setState(() => _showMap = !_showMap),
            icon: Icon(_showMap ? Icons.map_rounded : Icons.map_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Search route, stop, or driver name...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  ['All', 'High Reliability', 'EV / Hybrid', 'Backup Ready']
                      .map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(f),
                            selected: _filter == f,
                            selectedColor: AppColors.blueSoft,
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          if (_showMap && rides.isNotEmpty) ...[
            const SizedBox(height: 12),
            RouteMapCanvas(
              stops: rides.first.stops,
              segments: rides.first.segments,
              height: 190,
              badgeText: '${rides.length} compatible route(s)',
            ),
          ],
          const SizedBox(height: 14),
          SectionHeader(
            title: '${rides.length} Compatible Drivers',
            subtitle: 'Sorted by route overlap & reliability score',
          ),
          const SizedBox(height: 10),
          if (rides.isEmpty)
            EmptyStateView(
              icon: Icons.directions_car_outlined,
              title: 'No Matching Rides',
              message: 'Try clearing filters or searching another corridor.',
              actionLabel: 'Reset Filters',
              onAction: () => setState(() {
                _query = '';
                _filter = 'All';
              }),
            )
          else
            ...rides.map(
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
        ],
      ),
    );
  }
}
