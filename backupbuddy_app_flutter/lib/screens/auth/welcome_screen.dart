// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/app_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/common_widgets.dart';
import 'auth_screens.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _activeIndex = 0;

  static const _slides = [
    _OnboardingSlide(
      icon: Icons.alt_route_rounded,
      accent: AppColors.blue,
      eyebrow: 'SMART ROUTE MATCHING',
      title: 'Share overlapping corridors seamlessly',
      description:
          'Match with verified drivers travelling A → B → C → D with transparent overlap scoring and minimal detours.',
    ),
    _OnboardingSlide(
      icon: Icons.receipt_long_rounded,
      accent: AppColors.teal,
      eyebrow: 'DYNAMIC FARE SPLITTING',
      title: 'Pay only for the distance you ride',
      description:
          'Automatic seat-km fare splitting breaks down every rupee—base fare, distance charge, and shared savings.',
    ),
    _OnboardingSlide(
      icon: Icons.shield_rounded,
      accent: Color(0xFF0284C7),
      eyebrow: 'CANCELLATION RECOVERY',
      title: 'Never lose a confirmed journey',
      description:
          'If a driver cancels, Backup Buddy immediately finds single or multi-vehicle replacements and protects fair reliability.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 760;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 36 : 20,
                vertical: 16,
              ),
              child: isWide
                  ? Row(
                      children: [
                        Expanded(flex: 6, child: _buildHeroCard(context)),
                        const SizedBox(width: 28),
                        Expanded(flex: 5, child: _buildActions(context)),
                      ],
                    )
                  : Column(
                      children: [
                        const Row(
                          children: [
                            BackupBuddyWordmark(logoSize: 34),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Expanded(child: _buildHeroCard(context)),
                        const SizedBox(height: 18),
                        _buildActions(context),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.elevatedShadow,
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DemoDataBanner(compact: true),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _slides.length,
              onPageChanged: (idx) => setState(() => _activeIndex = idx),
              itemBuilder: (_, idx) {
                final slide = _slides[idx];
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: slide.accent.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Icon(slide.icon, size: 36, color: Colors.white),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      slide.eyebrow,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppColors.tealBright,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      slide.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.18,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      slide.description,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.white.withValues(alpha: 0.80),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Row(
            children: List.generate(_slides.length, (idx) {
              final active = idx == _activeIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                margin: const EdgeInsets.only(right: 6),
                width: active ? 26 : 8,
                height: 7,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.tealBright
                      : Colors.white.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(8),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final state = AppStateScope.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (MediaQuery.sizeOf(context).width >= 760) ...[
          const BackupBuddyWordmark(logoSize: 40, showTagline: true),
          const SizedBox(height: 28),
        ],
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          },
          icon: const Icon(Icons.login_rounded, size: 18),
          label: const Text('Sign In to Backup Buddy'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RegisterScreen()),
            );
          },
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
          label: const Text('Create New Account'),
        ),
        const SizedBox(height: 16),
        Text(
          'QUICK HACKATHON DEMO ACCESS',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _QuickRoleChip(
              key: const Key('demo_passenger_btn'),
              label: 'Passenger',
              icon: Icons.person_outline_rounded,
              onTap: () {
                state.signIn(role: UserRole.passenger);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
            const SizedBox(width: 8),
            _QuickRoleChip(
              key: const Key('demo_driver_btn'),
              label: 'Driver',
              icon: Icons.directions_car_outlined,
              onTap: () {
                state.signIn(role: UserRole.driver);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
            const SizedBox(width: 8),
            _QuickRoleChip(
              key: const Key('demo_admin_btn'),
              label: 'Admin',
              icon: Icons.dashboard_outlined,
              onTap: () {
                state.signIn(role: UserRole.admin);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.accent,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color accent;
  final String eyebrow;
  final String title;
  final String description;
}

class _QuickRoleChip extends StatelessWidget {
  const _QuickRoleChip({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        radius: 14,
        child: Column(
          children: [
            Icon(icon, size: 19, color: AppColors.blue),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
