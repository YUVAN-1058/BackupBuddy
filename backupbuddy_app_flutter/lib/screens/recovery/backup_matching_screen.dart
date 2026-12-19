// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/ride_card.dart';
import 'group_recovery_screen.dart';

/// Backup driver matching engine UI showing ranked replacement options
/// plus live switcher between Passenger Approval and Driver Accept/Reject views.
class BackupMatchingScreen extends StatefulWidget {
  const BackupMatchingScreen({super.key});

  @override
  State<BackupMatchingScreen> createState() => _BackupMatchingScreenState();
}

class _BackupMatchingScreenState extends State<BackupMatchingScreen> {
  bool _driverView = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Backup Driver Matching')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.recoveryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusBadge(
                  label: 'RECOVERY ENGINE ACTIVE',
                  color: Colors.white,
                  backgroundColor: Color(0x33FFFFFF),
                  icon: Icons.sync_rounded,
                  compact: true,
                ),
                const SizedBox(height: 10),
                Text(
                  '${state.replacements.length} Verified Replacement Drivers',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ranked by route overlap, pickup proximity, seats, ETA, detour distance, and internal reliability score.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                label: Text('Passenger Approval'),
                icon: Icon(Icons.person_outline_rounded, size: 16),
              ),
              ButtonSegment(
                value: true,
                label: Text('Driver Request View'),
                icon: Icon(Icons.directions_car_outlined, size: 16),
              ),
            ],
            selected: {_driverView},
            onSelectionChanged: (s) => setState(() => _driverView = s.first),
          ),
          const SizedBox(height: 14),
          ...state.replacements.map(
            (opt) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ReplacementDriverCard(
                option: opt,
                isDriverView: _driverView,
                onDriverRespond: (accept) {
                  state.respondReplacementAsDriver(opt.id, accept);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        accept
                            ? '${opt.driver.name} accepted replacement request.'
                            : '${opt.driver.name} rejected replacement request.',
                      ),
                    ),
                  );
                },
                onPassengerRespond: (accept) {
                  state.respondReplacementAsPassenger(opt.id, accept);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        accept
                            ? 'Replacement confirmed with ${opt.driver.name}!'
                            : 'Option declined. Select another driver.',
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          AppCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GroupRecoveryScreen()),
            ),
            color: AppColors.blueSoft,
            borderColor: AppColors.blue.withValues(alpha: 0.25),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.groups_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need multiple vehicles?',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Inspect 8-passenger split across Vehicle A (4), B (3), and C (1).',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.blue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
