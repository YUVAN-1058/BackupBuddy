// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../services/fare_calculator.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/fare_breakdown_card.dart';

/// Dedicated interactive automatic distance-based fare splitting calculator.
/// Computes real proportional fares from live sliders/inputs (no hardcoded outputs).
class FareSplittingScreen extends StatefulWidget {
  const FareSplittingScreen({super.key});

  @override
  State<FareSplittingScreen> createState() => _FareSplittingScreenState();
}

class _FareSplittingScreenState extends State<FareSplittingScreen> {
  double _totalDistance = 30;
  double _totalRouteFare = 300;
  double _p1Dist = 30;
  double _p2Dist = 20;
  double _p3Dist = 10;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final passengers = [
      FarePassengerInput(
        id: 'A',
        label: 'Passenger A (A → D)',
        distanceKm: _p1Dist.clamp(2, _totalDistance),
      ),
      FarePassengerInput(
        id: 'B',
        label: 'Passenger B (B → D)',
        distanceKm: _p2Dist.clamp(2, _totalDistance),
      ),
      FarePassengerInput(
        id: 'C',
        label: 'Passenger C (C → D)',
        distanceKm: _p3Dist.clamp(2, _totalDistance),
      ),
    ];

    final splits = FareCalculator.splitRouteFare(
      totalRouteDistanceKm: _totalDistance,
      totalRouteFare: _totalRouteFare,
      passengers: passengers,
    );

    final totalCollected = splits.fold<double>(
      0,
      (sum, b) => sum + b.finalFare,
    );
    final totalPassengerKm = splits.fold<double>(
      0,
      (sum, b) => sum + b.distanceKm,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Dynamic Fare Splitting')),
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
                  label: 'LIVE FORMULA ENGINE',
                  color: AppColors.tealBright,
                  backgroundColor: Color(0x2214B8A6),
                  compact: true,
                ),
                const SizedBox(height: 10),
                Text(
                  'Distance-Proportional Splitting',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fare = Base Pool + (Variable Pool × Seat-km Share) + 4% Safety Fee',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.80),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _MiniHeroStat(
                      label: 'Total Pool',
                      value: '₹${_totalRouteFare.toStringAsFixed(0)}',
                    ),
                    const SizedBox(width: 14),
                    _MiniHeroStat(
                      label: 'Total Pax-km',
                      value: '${totalPassengerKm.toStringAsFixed(0)} km',
                    ),
                    const SizedBox(width: 14),
                    _MiniHeroStat(
                      label: 'With Safety',
                      value: '₹${totalCollected.toStringAsFixed(0)}',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Adjust Route & Passenger Distances',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                _SliderRow(
                  label: 'Total route distance',
                  valueLabel: '${_totalDistance.toStringAsFixed(0)} km',
                  value: _totalDistance,
                  min: 10,
                  max: 80,
                  color: AppColors.navy,
                  onChanged: (v) {
                    setState(() {
                      _totalDistance = v;
                      _p1Dist = _p1Dist.clamp(2, v);
                      _p2Dist = _p2Dist.clamp(2, v);
                      _p3Dist = _p3Dist.clamp(2, v);
                    });
                  },
                ),
                _SliderRow(
                  label: 'Total route fare pool',
                  valueLabel: '₹${_totalRouteFare.toStringAsFixed(0)}',
                  value: _totalRouteFare,
                  min: 120,
                  max: 1200,
                  color: AppColors.blue,
                  onChanged: (v) => setState(() => _totalRouteFare = v),
                ),
                const Divider(height: 20),
                _SliderRow(
                  label: 'Passenger A distance',
                  valueLabel: '${_p1Dist.toStringAsFixed(0)} km',
                  value: _p1Dist,
                  min: 2,
                  max: _totalDistance,
                  color: AppColors.routePassenger1,
                  onChanged: (v) => setState(() => _p1Dist = v),
                ),
                _SliderRow(
                  label: 'Passenger B distance',
                  valueLabel: '${_p2Dist.toStringAsFixed(0)} km',
                  value: _p2Dist,
                  min: 2,
                  max: _totalDistance,
                  color: AppColors.routePassenger2,
                  onChanged: (v) => setState(() => _p2Dist = v),
                ),
                _SliderRow(
                  label: 'Passenger C distance',
                  valueLabel: '${_p3Dist.toStringAsFixed(0)} km',
                  value: _p3Dist,
                  min: 2,
                  max: _totalDistance,
                  color: AppColors.routePassenger3,
                  onChanged: (v) => setState(() => _p3Dist = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Calculated Individual Fares',
            subtitle: 'Tap any row to inspect full transparent breakdown',
          ),
          const SizedBox(height: 10),
          ...List.generate(splits.length, (i) {
            final b = splits[i];
            final color = [
              AppColors.routePassenger1,
              AppColors.routePassenger2,
              AppColors.routePassenger3,
            ][i];
            final selected = _selectedIndex == i;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => setState(() => _selectedIndex = i),
                borderColor: selected ? color : AppColors.borderLight,
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.passengerLabel,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${b.distanceKm.toStringAsFixed(0)} km · ${b.overlapSharePercent.toStringAsFixed(1)}% share · Saves ₹${b.savings.toStringAsFixed(0)} vs solo',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${b.finalFare.toStringAsFixed(0)}',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (b.overlapSharePercent / 100).clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceMuted,
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (splits.isNotEmpty) ...[
            const SizedBox(height: 6),
            FareBreakdownCard(
              breakdown: splits[_selectedIndex],
              title: '${splits[_selectedIndex].passengerLabel} Breakdown',
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniHeroStat extends StatelessWidget {
  const _MiniHeroStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.white.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
            Text(
              valueLabel,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: color,
            thumbColor: color,
            overlayColor: color.withValues(alpha: 0.14),
            trackHeight: 4,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
