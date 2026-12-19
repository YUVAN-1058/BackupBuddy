// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';

/// Two-way rating interface: Passenger rates Driver OR Driver rates Passenger.
/// Ratings are only enabled after completed journeys.
class RatingsScreen extends StatefulWidget {
  const RatingsScreen({
    super.key,
    required this.isPassengerRatingDriver,
    required this.targetName,
    required this.rideRoute,
    this.bookingId,
    this.isTripCompleted = true,
  });

  final bool isPassengerRatingDriver;
  final String targetName;
  final String rideRoute;
  final String? bookingId;
  final bool isTripCompleted;

  @override
  State<RatingsScreen> createState() => _RatingsScreenState();
}

class _RatingsScreenState extends State<RatingsScreen> {
  late Map<String, double> _scores;
  final Set<String> _selectedTags = {};
  final _feedbackController = TextEditingController();
  bool _submitted = false;

  List<String> get _tags => widget.isPassengerRatingDriver
      ? const [
          'Smooth Driving',
          'Very Safe',
          'Clean Cabin',
          'On Time',
          'Polite',
          'Verified OTP',
        ]
      : const [
          'Punctual',
          'Respectful',
          'Clear Communication',
          'Ready at Pickup',
          'Great Co-rider',
        ];

  @override
  void initState() {
    super.initState();
    _scores = widget.isPassengerRatingDriver
        ? {
            'Driving behaviour': 5,
            'Safety': 5,
            'Cleanliness': 5,
            'Punctuality': 5,
            'Overall experience': 5,
          }
        : {
            'Behaviour': 5,
            'Punctuality': 5,
            'Communication': 5,
            'Pickup reliability': 5,
            'Overall experience': 5,
          };
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avg = _scores.values.reduce((a, b) => a + b) / _scores.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isPassengerRatingDriver ? 'Rate Driver' : 'Rate Passenger',
        ),
      ),
      body: !widget.isTripCompleted
          ? EmptyStateView(
              icon: Icons.lock_clock_rounded,
              title: 'Trip Not Completed Yet',
              message:
                  'Two-way ratings unlock only after the journey is completed to ensure fair, verified feedback.',
              actionLabel: 'Go Back',
              onAction: () => Navigator.of(context).pop(),
            )
          : _submitted
          ? EmptyStateView(
              icon: Icons.check_circle_rounded,
              title: 'Thank You for Rating!',
              message:
                  'Your ${avg.toStringAsFixed(1)}-star review for ${widget.targetName} has been recorded for the community.',
              actionLabel: 'Done',
              onAction: () => Navigator.of(context).pop(),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: Row(
                    children: [
                      AvatarBadge(
                        initials: widget.targetName
                            .split(' ')
                            .map((e) => e.isNotEmpty ? e[0] : '')
                            .take(2)
                            .join(),
                        color: widget.isPassengerRatingDriver
                            ? AppColors.blue
                            : AppColors.teal,
                        size: 52,
                        verified: true,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.targetName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.rideRoute,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            const StatusBadge(
                              label: 'Completed Journey · Rating Unlocked',
                              color: AppColors.success,
                              backgroundColor: AppColors.successSoft,
                              compact: true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Rate each criterion',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          RatingPill(rating: avg),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._scores.entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              StarRatingSelector(
                                value: entry.value,
                                size: 26,
                                onChanged: (v) => setState(
                                  () => _scores[entry.key] = v,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick feedback tags (optional)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _tags.map((tag) {
                          final selected = _selectedTags.contains(tag);
                          return FilterChip(
                            label: Text(tag),
                            selected: selected,
                            selectedColor: AppColors.tealSoft,
                            checkmarkColor: AppColors.teal,
                            onSelected: (v) => setState(() {
                              if (v) {
                                _selectedTags.add(tag);
                              } else {
                                _selectedTags.remove(tag);
                              }
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _feedbackController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Written feedback (optional)',
                          hintText:
                              'Share helpful details about your experience...',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    AppStateScope.of(context).submitRating(
                      toName: widget.targetName,
                      rideRoute: widget.rideRoute,
                      criteria: _scores,
                      tags: _selectedTags.toList(),
                      comment: _feedbackController.text.trim(),
                      bookingId: widget.bookingId,
                    );
                    setState(() => _submitted = true);
                  },
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Submit Verified Rating'),
                ),
              ],
            ),
    );
  }
}
