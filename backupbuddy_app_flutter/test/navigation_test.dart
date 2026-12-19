// ignore: deprecated_member_use
import 'package:backupbuddy_app/main.dart';
import 'package:backupbuddy_app/screens/admin/admin_shell.dart';
import 'package:backupbuddy_app/screens/auth/welcome_screen.dart';
import 'package:backupbuddy_app/screens/driver/driver_shell.dart';
import 'package:backupbuddy_app/screens/passenger/passenger_shell.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpPastSplash(WidgetTester tester) async {
    await tester.pumpWidget(const BackupBuddyApp());
    // Splash transitions after 2200ms via AppState.completeSplash()
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(WelcomeScreen), findsOneWidget);
  }

  testWidgets('Passenger, Driver and Admin demo buttons navigate and go back', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpPastSplash(tester);

    // 1. Passenger demo button
    await tester.tap(find.byKey(const Key('demo_passenger_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PassengerShell), findsOneWidget);

    // Back to Welcome from Passenger dashboard
    await tester.tap(find.byKey(const Key('passenger_back_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WelcomeScreen), findsOneWidget);

    // 2. Driver demo button
    await tester.tap(find.byKey(const Key('demo_driver_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(DriverShell), findsOneWidget);

    // Back to Welcome from Driver dashboard
    await tester.tap(find.byKey(const Key('driver_back_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WelcomeScreen), findsOneWidget);

    // 3. Admin demo button
    await tester.tap(find.byKey(const Key('demo_admin_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AdminShell), findsOneWidget);

    // Back to Welcome from Admin dashboard
    await tester.tap(find.byKey(const Key('admin_back_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets(
    'LoginScreen submits and navigates directly to selected dashboard',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpPastSplash(tester);

      await tester.tap(find.text('Sign In to Backup Buddy'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Sign In as Passenger'));
      await tester.tap(find.text('Sign In as Passenger'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(PassengerShell), findsOneWidget);
    },
  );
}
