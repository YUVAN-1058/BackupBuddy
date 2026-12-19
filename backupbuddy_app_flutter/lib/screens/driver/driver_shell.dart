// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../shared/notifications_screen.dart';
import '../shared/profile_screen.dart';
import 'driver_home_screen.dart';
import 'driver_rides_screen.dart';
import 'offer_ride_screen.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final unread = state.unreadNotificationCount;
    final pendingReq = state.pendingRequestCount;

    final screens = [
      DriverHomeScreen(
        onOfferRide: () => setState(() => _index = 1),
        onOpenMyRides: () => setState(() => _index = 2),
      ),
      OfferRideScreen(onPublished: () => setState(() => _index = 2)),
      const DriverRidesScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.add_road_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Offer Ride',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingReq > 0,
              label: Text('$pendingReq'),
              child: const Icon(Icons.directions_car_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingReq > 0,
              label: Text('$pendingReq'),
              child: const Icon(Icons.directions_car_rounded),
            ),
            label: 'My Rides',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: unread > 0,
              label: Text('$unread'),
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Notifications',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
