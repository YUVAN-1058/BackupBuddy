// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'models/app_models.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/driver/driver_shell.dart';
import 'screens/passenger/passenger_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await initializeClient();
  } catch (_) {
    // Keep frontend preview launch resilient even if server config is offline.
  }
  runApp(const BackupBuddyApp());
}

/// Root widget for Backup Buddy:
/// Smart Shared Mobility & Cancellation Recovery Platform.
class BackupBuddyApp extends StatefulWidget {
  const BackupBuddyApp({super.key});

  @override
  State<BackupBuddyApp> createState() => _BackupBuddyAppState();
}

class _BackupBuddyAppState extends State<BackupBuddyApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _appState,
      child: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'Backup Buddy',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            themeMode: ThemeMode.light,
            home: _appState.isAuthenticated
                ? switch (_appState.currentRole) {
                    UserRole.passenger => const PassengerShell(),
                    UserRole.driver => const DriverShell(),
                    UserRole.admin => const AdminShell(),
                  }
                : const SplashScreen(),
          );
        },
      ),
    );
  }
}
