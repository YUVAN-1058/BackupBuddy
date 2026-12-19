// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common_widgets.dart';

/// Safety hub: verification details, Emergency SOS confirmation workflow
/// (no fake emergency dispatch), live trip sharing, boarding OTP verification,
/// incident report, and help & support.
class SafetyHubScreen extends StatefulWidget {
  const SafetyHubScreen({super.key, this.boardingOtp = '4829'});

  final String boardingOtp;

  @override
  State<SafetyHubScreen> createState() => _SafetyHubScreenState();
}

class _SafetyHubScreenState extends State<SafetyHubScreen> {
  bool _liveShareOn = false;
  final _otpInput = TextEditingController();
  bool? _otpMatched;

  @override
  void dispose() {
    _otpInput.dispose();
    super.dispose();
  }

  void _confirmSosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.emergency_rounded, color: AppColors.danger),
              SizedBox(width: 8),
              Expanded(child: Text('Confirm Emergency SOS')),
            ],
          ),
          content: const Text(
            'This is a frontend preview screen — no real emergency dispatch or call is triggered.\n\nIn the connected production app, confirming SOS will share your live coordinates with your emergency contacts and connect you to local emergency services (112).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'SOS confirmation preview acknowledged. No real emergency dispatch was sent.',
                    ),
                  ),
                );
              },
              child: const Text('I Understand'),
            ),
          ],
        );
      },
    );
  }

  void _openIncidentDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(ctx).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Report a Safety Incident',
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText:
                    'Describe the safety issue, route, or vehicle note...',
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Incident report draft captured (frontend preview).',
                    ),
                  ),
                );
              },
              child: const Text('Save Incident Report'),
            ),
          ],
        ),
      ),
    );
  }

  void _addContactDialog(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController();
    final relCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Emergency Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: relCtrl,
              decoration: const InputDecoration(labelText: 'Relationship'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty &&
                  phoneCtrl.text.trim().isNotEmpty) {
                state.addEmergencyContact(
                  nameCtrl.text.trim(),
                  relCtrl.text.trim().isEmpty ? 'Trusted' : relCtrl.text.trim(),
                  phoneCtrl.text.trim(),
                );
              }
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final driver = state.currentDriver;

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Emergency SOS card with explicit confirmation step
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.alertGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.sos_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Emergency SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Protected confirmation workflow before any alert is triggered.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.danger,
                    minimumSize: const Size(74, 42),
                  ),
                  onPressed: () => _confirmSosDialog(context),
                  child: const Text('SOS'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Verification badges
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Driver & Vehicle Verification',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    const VerificationBadge(compact: true),
                  ],
                ),
                const SizedBox(height: 12),
                InfoRow(label: 'Driver Name', value: driver.name),
                InfoRow(label: 'Vehicle Model', value: driver.vehicle.model),
                InfoRow(
                  label: 'Registration No.',
                  value: driver.vehicle.registrationNumber,
                ),
                InfoRow(
                  label: 'RC & Background Check',
                  value: driver.vehicle.rcVerified ? 'Verified' : 'Pending',
                  valueColor: AppColors.success,
                ),
                InfoRow(
                  label: 'Insurance Valid Until',
                  value: driver.vehicle.insuranceValidUntil,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Boarding OTP verification
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Boarding OTP Verification',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Share OTP ${widget.boardingOtp} only after matching the vehicle number.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _otpInput,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Enter ${widget.boardingOtp}',
                          labelText: 'Verify 4-digit OTP',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () => setState(
                        () => _otpMatched =
                            _otpInput.text.trim() == widget.boardingOtp,
                      ),
                      child: const Text('Verify'),
                    ),
                  ],
                ),
                if (_otpMatched != null) ...[
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: _otpMatched!
                        ? 'OTP Matched · Safe to board'
                        : 'OTP Mismatch · Do not board',
                    color: _otpMatched! ? AppColors.success : AppColors.danger,
                    backgroundColor: _otpMatched!
                        ? AppColors.successSoft
                        : AppColors.dangerSoft,
                    icon: _otpMatched!
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Live trip sharing
          AppCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.teal,
              title: const Text(
                'Live Trip Sharing',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                _liveShareOn
                    ? 'Preview active: Trusted contacts can track route status.'
                    : 'Share route progress and ETA with emergency contacts.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              value: _liveShareOn,
              onChanged: (v) => setState(() => _liveShareOn = v),
            ),
          ),
          const SizedBox(height: 14),
          // Emergency contacts
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Emergency Contacts',
                  actionLabel: '+ Add',
                  onAction: () => _addContactDialog(context, state),
                ),
                const SizedBox(height: 8),
                ...state.emergencyContacts.map(
                  (c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: AvatarBadge(
                      initials: c.name
                          .split(' ')
                          .map((e) => e.isNotEmpty ? e[0] : '')
                          .take(2)
                          .join(),
                      color: AppColors.teal,
                      size: 40,
                    ),
                    title: Text(
                      c.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${c.relation} · ${c.phone}'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openIncidentDialog(context),
                  icon: const Icon(Icons.report_problem_outlined, size: 18),
                  label: const Text('Report Incident'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '24×7 Backup Buddy Safety Desk: support@backupbuddy.in',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.support_agent_rounded, size: 18),
                  label: const Text('Help & Support'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
