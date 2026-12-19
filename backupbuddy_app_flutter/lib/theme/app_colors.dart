// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Backup Buddy brand and semantic color tokens.
/// Precision mobility palette: Deep Navy, Royal Blue, Signal Teal.
class AppColors {
  AppColors._();

  // Brand Core
  static const Color navy = Color(0xFF0A1E3D);
  static const Color navyDeep = Color(0xFF061329);
  static const Color navySoft = Color(0xFF15325E);
  static const Color blue = Color(0xFF1652B8);
  static const Color blueBright = Color(0xFF2563EB);
  static const Color blueSoft = Color(0xFFEAF2FF);
  static const Color teal = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color tealSoft = Color(0xFFE6F7F5);

  // Neutral Surfaces (Light-first theme)
  static const Color background = Color(0xFFF4F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFECF1F7);
  static const Color border = Color(0xFFDCE4EF);
  static const Color borderLight = Color(0xFFE9EFF6);

  // Typography
  static const Color textPrimary = Color(0xFF0B1A33);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF7B8BA1);

  // Semantic Accents
  static const Color success = Color(0xFF059669);
  static const Color successSoft = Color(0xFFE6F7F0);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3E2);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEECEC);
  static const Color info = Color(0xFF0284C7);
  static const Color infoSoft = Color(0xFFE6F4FC);

  // Route visualization colors (for multi-passenger & multi-vehicle maps)
  static const Color routeDriver = Color(0xFF0A1E3D);
  static const Color routeOverlap = Color(0xFF0D9488);
  static const Color routeDetour = Color(0xFFD97706);
  static const Color routePassenger1 = Color(0xFF1652B8);
  static const Color routePassenger2 = Color(0xFF0D9488);
  static const Color routePassenger3 = Color(0xFF6366F1);
  static const Color routeVehicleA = Color(0xFF1652B8);
  static const Color routeVehicleB = Color(0xFF0D9488);
  static const Color routeVehicleC = Color(0xFFEA580C);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyDeep, navy, Color(0xFF123B7A)],
  );

  static const LinearGradient tealBlueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [blue, teal],
  );

  static const LinearGradient recoveryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F294D), Color(0xFF0D7A72)],
  );

  static const LinearGradient alertGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF991B1B), Color(0xFFDC2626)],
  );

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: navy.withValues(alpha: 0.05),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: navy.withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: navy.withValues(alpha: 0.10),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];
}
