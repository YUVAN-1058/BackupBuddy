// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_logo.dart';
import 'admin_screens.dart';

/// Responsive Fleet Operator / Admin shell:
/// Sidebar / NavigationRail on tablet & desktop, BottomNav on mobile.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  static const _destinations = [
    (Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    (Icons.local_shipping_outlined, Icons.local_shipping_rounded, 'Fleet'),
    (Icons.alt_route_outlined, Icons.alt_route_rounded, 'Rides'),
    (Icons.sync_problem_outlined, Icons.sync_problem_rounded, 'Recovery'),
    (Icons.analytics_outlined, Icons.analytics_rounded, 'Reports'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    final screens = [
      AdminDashboardScreen(onNavigate: (i) => setState(() => _index = i)),
      const AdminFleetScreen(),
      const AdminRidesScreen(),
      const AdminRecoveryScreen(),
      const AdminReportsScreen(),
    ];

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 230,
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: AppColors.navySoft)),
              ),
              child: Material(
                color: AppColors.navy,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(18, 20, 18, 20),
                        child: BackupBuddyWordmark(logoSize: 30, onDark: true),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'FLEET OPERATIONS',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: AppColors.tealBright,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(_destinations.length, (i) {
                        final d = _destinations[i];
                        final selected = _index == i;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            tileColor: selected
                                ? AppColors.blueBright.withValues(alpha: 0.28)
                                : Colors.transparent,
                            leading: Icon(
                              selected ? d.$2 : d.$1,
                              color: selected
                                  ? AppColors.tealBright
                                  : Colors.white70,
                            ),
                            title: Text(
                              d.$3,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.white70,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13.5,
                              ),
                            ),
                            onTap: () => setState(() => _index = i),
                          ),
                        );
                      }),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white24),
                              ),
                              onPressed: () =>
                                  state.switchRole(UserRole.passenger),
                              icon: const Icon(
                                Icons.swap_horiz_rounded,
                                size: 17,
                              ),
                              label: const Text('Switch Role'),
                            ),
                            const SizedBox(height: 6),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white70,
                              ),
                              onPressed: () {
                                state.signOut();
                                Navigator.of(
                                  context,
                                ).popUntil((route) => route.isFirst);
                              },
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 16,
                              ),
                              label: const Text('Back to Welcome'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: IndexedStack(index: _index, children: screens),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.$1),
                selectedIcon: Icon(d.$2),
                label: d.$3,
              ),
            )
            .toList(),
      ),
    );
  }
}
