// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../recovery/fare_splitting_screen.dart';
import 'reliability_screen.dart';
import 'safety_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final role = state.currentRole;
    final isDriver = role == UserRole.driver;
    final driver = state.currentDriver;
    final passenger = state.currentPassenger;
    final initials = state.userName
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Identity card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                AvatarBadge(
                  initials: initials.isEmpty ? 'BB' : initials,
                  color: state.avatarColorForRole(role),
                  size: 60,
                  verified: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.userName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.userEmail,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        children: [
                          StatusBadge(
                            label: role.label,
                            color: Colors.white,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.20,
                            ),
                            compact: true,
                          ),
                          const StatusBadge(
                            label: 'ID Verified',
                            color: AppColors.tealBright,
                            backgroundColor: Color(0x2814B8A6),
                            icon: Icons.verified_rounded,
                            compact: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Contact & Vehicle info
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Contact Details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                InfoRow(label: 'Phone', value: state.userPhone),
                InfoRow(label: 'Email', value: state.userEmail),
                InfoRow(
                  label: 'Reliability Score',
                  value:
                      '${(isDriver ? driver.reliabilityScore : passenger.reliabilityScore).toStringAsFixed(0)} / 100',
                  valueColor: AppColors.teal,
                ),
                InfoRow(
                  label: 'Average Rating',
                  value:
                      '${(isDriver ? driver.rating : passenger.rating).toStringAsFixed(2)} ★',
                ),
                if (isDriver) ...[
                  const Divider(height: 18),
                  Text(
                    'Vehicle Details',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  InfoRow(label: 'Model', value: driver.vehicle.model),
                  InfoRow(
                    label: 'Plate',
                    value: driver.vehicle.registrationNumber,
                  ),
                  InfoRow(
                    label: 'Fuel / Seats',
                    value:
                        '${driver.vehicle.fuelType} · ${driver.vehicle.totalSeats} seats',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Quick navigation rows
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.teal,
                  ),
                  title: const Text(
                    'Reliability & Penalty History',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReliabilityScreen(isDriverMode: isDriver),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.health_and_safety_outlined,
                    color: AppColors.danger,
                  ),
                  title: const Text(
                    'Safety Center & Emergency Contacts',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SafetyHubScreen()),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.calculate_outlined,
                    color: AppColors.blue,
                  ),
                  title: const Text(
                    'Fare Splitting Calculator',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FareSplittingScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Rating History
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recent Rating History',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...state.ratings
                    .take(2)
                    .map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${r.fromName} → ${r.toName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                RatingPill(
                                  rating: r.overallStars,
                                  compact: true,
                                ),
                              ],
                            ),
                            Text(
                              r.comment,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Notification & Privacy Preferences
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'Notifications & Privacy',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Push Notifications'),
                  value: state.pushNotifications,
                  onChanged: (v) =>
                      state.updatePreferences(pushNotifications: v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Backup Recovery Alerts'),
                  value: state.recoveryAlerts,
                  onChanged: (v) => state.updatePreferences(recoveryAlerts: v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fare Change Approvals'),
                  value: state.fareChangeAlerts,
                  onChanged: (v) =>
                      state.updatePreferences(fareChangeAlerts: v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Share Live Location on Active Trips'),
                  value: state.shareLiveLocation,
                  onChanged: (v) =>
                      state.updatePreferences(shareLiveLocation: v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mask Personal Phone Number'),
                  value: state.hidePhoneNumber,
                  onChanged: (v) => state.updatePreferences(hidePhoneNumber: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Quick Role Switcher for Hackathon Demo
          AppCard(
            color: AppColors.blueSoft,
            borderColor: AppColors.blue.withValues(alpha: 0.25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demo Role Switcher',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: UserRole.values.map((r) {
                    return ChoiceChip(
                      label: Text(r == UserRole.admin ? 'Admin' : r.label),
                      selected: r == state.currentRole,
                      onSelected: (_) => state.switchRole(r),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: state.signOut,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}
