// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';

/// Transparent fare breakdown showing exact distance-based formula components.
class FareBreakdownCard extends StatelessWidget {
  const FareBreakdownCard({
    super.key,
    required this.breakdown,
    this.title = 'Transparent Fare Breakdown',
  });

  final FareBreakdown breakdown;
  final String title;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.tealSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  size: 18,
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      '${breakdown.distanceKm.toStringAsFixed(1)} km · ${breakdown.seats} seat${breakdown.seats > 1 ? 's' : ''} · ${breakdown.overlapSharePercent.toStringAsFixed(1)}% route share',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (breakdown.savings > 0)
                StatusBadge(
                  label: 'Save ₹${breakdown.savings.toStringAsFixed(0)}',
                  color: AppColors.success,
                  backgroundColor: AppColors.successSoft,
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 8),
          InfoRow(
            label: 'Passenger travel distance',
            value: '${breakdown.distanceKm.toStringAsFixed(1)} km',
          ),
          InfoRow(
            label: 'Base booking fare',
            value: '₹${breakdown.baseFare.toStringAsFixed(2)}',
          ),
          InfoRow(
            label: 'Distance-based charge',
            value: '₹${breakdown.distanceCharge.toStringAsFixed(2)}',
          ),
          InfoRow(
            label: 'Shared-cost adjustment vs solo',
            value: '-₹${breakdown.sharedAdjustment.abs().toStringAsFixed(2)}',
            valueColor: AppColors.success,
          ),
          InfoRow(
            label: 'Platform & recovery safety fee (4%)',
            value: '₹${breakdown.platformAndSafetyFee.toStringAsFixed(2)}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          InfoRow(
            label: 'Final Passenger Fare',
            value: '₹${breakdown.finalFare.toStringAsFixed(0)}',
            valueColor: AppColors.navy,
            bold: true,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.blue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Calculated dynamically from seat-km contribution against total route pool.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.navy,
                      fontSize: 11.5,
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
