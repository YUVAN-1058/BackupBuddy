// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/fare_calculator.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';

class SharedRideCard extends StatelessWidget {
  const SharedRideCard({
    super.key,
    required this.ride,
    required this.onViewDetails,
    required this.onJoinRide,
  });

  final SharedRide ride;
  final VoidCallback onViewDetails;
  final VoidCallback onJoinRide;

  @override
  Widget build(BuildContext context) {
    final previewFare = FareCalculator.estimateJoinFare(
      ride: ride,
      pickupIndex: 0,
      dropIndex: ride.stops.length - 1,
      seats: 1,
    );

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver Header
          Row(
            children: [
              AvatarBadge(
                initials: ride.driver.initials,
                color: ride.driver.avatarColor,
                size: 46,
                verified: ride.driver.isVerified,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            ride.driver.name,
                            style: Theme.of(context).textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (ride.isBackupCandidate)
                          const StatusBadge(
                            label: 'Backup Ready',
                            color: AppColors.teal,
                            backgroundColor: AppColors.tealSoft,
                            compact: true,
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        RatingPill(rating: ride.driver.rating, compact: true),
                        ReliabilityPill(
                          score: ride.driver.reliabilityScore,
                          compact: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${previewFare.finalFare.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    'est. fare',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Route timeline strip
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 18,
                          color: AppColors.border,
                        ),
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ride.origin,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ride.destination,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ride.departureTime,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${ride.totalDistanceKm.toStringAsFixed(0)} km · ${ride.estimatedMinutes} min',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Meta pills
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              StatusBadge(
                label: '${ride.availableSeats} seats left',
                color: ride.availableSeats > 1
                    ? AppColors.blue
                    : AppColors.warning,
                backgroundColor: ride.availableSeats > 1
                    ? AppColors.blueSoft
                    : AppColors.warningSoft,
                icon: Icons.event_seat_rounded,
                compact: true,
              ),
              StatusBadge(
                label: '${ride.routeOverlapPercent.toStringAsFixed(0)}% Match',
                color: AppColors.teal,
                backgroundColor: AppColors.tealSoft,
                icon: Icons.route_rounded,
                compact: true,
              ),
              StatusBadge(
                label: '+${ride.extraDetourKm.toStringAsFixed(1)} km detour',
                color: AppColors.textSecondary,
                backgroundColor: AppColors.surfaceMuted,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewDetails,
                  child: const Text('View Details'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: ride.availableSeats > 0 ? onJoinRide : null,
                  child: const Text('Join Ride'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ReplacementDriverCard extends StatelessWidget {
  const ReplacementDriverCard({
    super.key,
    required this.option,
    required this.isDriverView,
    required this.onDriverRespond,
    required this.onPassengerRespond,
  });

  final ReplacementDriverOption option;
  final bool isDriverView;
  final ValueChanged<bool> onDriverRespond;
  final ValueChanged<bool> onPassengerRespond;

  @override
  Widget build(BuildContext context) {
    final diff = option.fareDiff;
    final diffText = diff == 0
        ? 'Same fare'
        : (diff > 0
              ? '+₹${diff.toStringAsFixed(0)} vs original'
              : '-₹${diff.abs().toStringAsFixed(0)} vs original');

    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: option.passengerStatus == RecoveryAcceptanceStatus.accepted
          ? AppColors.teal
          : AppColors.borderLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarBadge(
                initials: option.driver.initials,
                color: option.driver.avatarColor,
                size: 46,
                verified: option.driver.isVerified,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.driver.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.driver.vehicle.model,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${option.revisedFare.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    diffText,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: diff <= 0 ? AppColors.success : AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              RatingPill(rating: option.driver.rating, compact: true),
              ReliabilityPill(
                score: option.driver.reliabilityScore,
                compact: true,
              ),
              StatusBadge(
                label: '${option.routeMatchPercent.toStringAsFixed(0)}% match',
                color: AppColors.teal,
                backgroundColor: AppColors.tealSoft,
                compact: true,
              ),
              StatusBadge(
                label: 'ETA ${option.etaMinutes} min',
                color: AppColors.blue,
                backgroundColor: AppColors.blueSoft,
                icon: Icons.schedule_rounded,
                compact: true,
              ),
              StatusBadge(
                label: '${option.availableSeats} seats',
                color: AppColors.textSecondary,
                backgroundColor: AppColors.surfaceMuted,
                compact: true,
              ),
              StatusBadge(
                label: '+${option.additionalDistanceKm.toStringAsFixed(1)} km',
                color: AppColors.textSecondary,
                backgroundColor: AppColors.surfaceMuted,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isDriverView) ...[
            Row(
              children: [
                StatusBadge(
                  label: 'Driver Status: ${option.driverRequestStatus}',
                  color: option.driverRequestStatus == 'Accepted'
                      ? AppColors.success
                      : (option.driverRequestStatus == 'Rejected'
                            ? AppColors.danger
                            : AppColors.warning),
                  backgroundColor: option.driverRequestStatus == 'Accepted'
                      ? AppColors.successSoft
                      : (option.driverRequestStatus == 'Rejected'
                            ? AppColors.dangerSoft
                            : AppColors.warningSoft),
                  compact: true,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => onDriverRespond(false),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                  child: const Text('Reject'),
                ),
                const SizedBox(width: 6),
                FilledButton(
                  onPressed: () => onDriverRespond(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    minimumSize: const Size(92, 40),
                  ),
                  child: const Text('Accept'),
                ),
              ],
            ),
          ] else ...[
            if (option.passengerStatus == RecoveryAcceptanceStatus.accepted)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: AppColors.success,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Approved & Confirmed as Your Backup Ride',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              )
            else if (option.passengerStatus ==
                RecoveryAcceptanceStatus.declined)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'You declined this option · ',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onPassengerRespond(true),
                      child: const Text(
                        'Approve instead',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onPassengerRespond(false),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: option.driverAccepted
                          ? () => onPassengerRespond(true)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Approve Replacement'),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
