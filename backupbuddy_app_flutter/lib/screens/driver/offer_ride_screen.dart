// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/route_map_canvas.dart';

class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key, required this.onPublished});
  final VoidCallback onPublished;

  @override
  State<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends State<OfferRideScreen> {
  final _formKey = GlobalKey<FormState>();
  final _originCtrl = TextEditingController(text: 'HSR Layout Sector 2');
  final _destCtrl = TextEditingController(text: 'Manyata Tech Park');
  final _dateCtrl = TextEditingController(text: 'Today, 19 Dec');
  final _timeCtrl = TextEditingController(text: '06:15 PM');
  final _fareCtrl = TextEditingController(text: '380');
  final _distanceCtrl = TextEditingController(text: '24');
  final _routeDetailsCtrl = TextEditingController(
    text: 'Via Outer Ring Road → Marathahalli → Hebbal Flyover',
  );
  int _seats = 4;

  @override
  void dispose() {
    _originCtrl.dispose();
    _destCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _fareCtrl.dispose();
    _distanceCtrl.dispose();
    _routeDetailsCtrl.dispose();
    super.dispose();
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;
    final state = AppStateScope.of(context);
    state.publishRide(
      origin: _originCtrl.text.trim(),
      destination: _destCtrl.text.trim(),
      dateLabel: _dateCtrl.text.trim(),
      departureTime: _timeCtrl.text.trim(),
      seats: _seats,
      totalFare: double.tryParse(_fareCtrl.text.trim()) ?? 300,
      distanceKm: double.tryParse(_distanceCtrl.text.trim()) ?? 20,
      routeNotes: _routeDetailsCtrl.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Ride published! Passengers on overlapping routes can join.',
        ),
      ),
    );
    widget.onPublished();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final vehicle = state.currentDriver.vehicle;

    return Scaffold(
      appBar: AppBar(title: const Text('Offer a Shared Ride')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            RouteMapCanvas(
              stops: state.rides.first.stops,
              height: 170,
              showLegend: false,
              badgeText: 'Route Preview',
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Route & Schedule',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _originCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Starting location',
                      prefixIcon: Icon(
                        Icons.my_location_rounded,
                        color: AppColors.blue,
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _destCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Destination',
                      prefixIcon: Icon(
                        Icons.location_on_rounded,
                        color: AppColors.teal,
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _dateCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Departure date',
                            prefixIcon: Icon(Icons.calendar_today_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _timeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Time',
                            prefixIcon: Icon(Icons.schedule_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _distanceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Distance (km)',
                            prefixIcon: Icon(Icons.straighten_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _fareCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Expected fare (₹)',
                            prefixIcon: Icon(Icons.currency_rupee_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Available seats',
                          style: TextStyle(fontWeight: FontWeight.w700),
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
                        onPressed: _seats < 6
                            ? () => setState(() => _seats++)
                            : null,
                        icon: const Icon(Icons.add, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _routeDetailsCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Corridor / intermediate stops',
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
                  Row(
                    children: [
                      Text(
                        'Vehicle Information',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      const VerificationBadge(compact: true),
                    ],
                  ),
                  const SizedBox(height: 8),
                  InfoRow(label: 'Model', value: vehicle.model),
                  InfoRow(
                    label: 'Registration',
                    value: vehicle.registrationNumber,
                  ),
                  InfoRow(
                    label: 'Fuel / Color',
                    value: '${vehicle.fuelType} · ${vehicle.color}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _publish,
              style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
              icon: const Icon(Icons.publish_rounded),
              label: const Text('Publish Ride'),
            ),
          ],
        ),
      ),
    );
  }
}
