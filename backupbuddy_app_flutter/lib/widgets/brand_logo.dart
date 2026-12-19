// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Custom geometric emblem for Backup Buddy:
/// Shielded dual-route arrow representing shared mobility + instant recovery.
class BackupBuddyLogoMark extends StatelessWidget {
  const BackupBuddyLogoMark({
    super.key,
    this.size = 48,
    this.onDark = false,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BackupBuddyLogoPainter(onDark: onDark),
      ),
    );
  }
}

class _BackupBuddyLogoPainter extends CustomPainter {
  _BackupBuddyLogoPainter({required this.onDark});
  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * 0.28),
    );

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: onDark
            ? [AppColors.tealBright, AppColors.blueBright]
            : [AppColors.navy, AppColors.blue],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(rect, bgPaint);

    // Subtle inner bevel ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawRRect(rect.deflate(w * 0.04), ringPaint);

    // Primary shared route path (bottom-left to top-right)
    final primaryPath = Path()
      ..moveTo(w * 0.26, h * 0.68)
      ..cubicTo(w * 0.34, h * 0.42, w * 0.50, h * 0.46, w * 0.72, h * 0.28);
    final routePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.105
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    canvas.drawPath(primaryPath, routePaint);

    // Backup recovery arc (teal accent curving smoothly to meet route)
    final backupPath = Path()
      ..moveTo(w * 0.28, h * 0.70)
      ..cubicTo(w * 0.56, h * 0.74, w * 0.68, h * 0.62, w * 0.72, h * 0.44);
    final backupPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..color = onDark ? const Color(0xFFD7FFF8) : AppColors.tealBright;
    canvas.drawPath(backupPath, backupPaint);

    // Origin & destination nodes
    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.26, h * 0.69), w * 0.08, dotPaint);
    canvas.drawCircle(
      Offset(w * 0.73, h * 0.28),
      w * 0.085,
      Paint()..color = onDark ? AppColors.navyDeep : AppColors.tealBright,
    );
    canvas.drawCircle(
      Offset(w * 0.73, h * 0.28),
      w * 0.04,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BackupBuddyLogoPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}

class BackupBuddyWordmark extends StatelessWidget {
  const BackupBuddyWordmark({
    super.key,
    this.logoSize = 36,
    this.onDark = false,
    this.showTagline = false,
  });

  final double logoSize;
  final bool onDark;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BackupBuddyLogoMark(size: logoSize, onDark: onDark),
        const SizedBox(width: 11),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: logoSize * 0.52,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: onDark ? Colors.white : AppColors.navy,
                  ),
                  children: [
                    const TextSpan(text: 'BACKUP '),
                    TextSpan(
                      text: 'BUDDY',
                      style: TextStyle(
                        color: onDark ? AppColors.tealBright : AppColors.teal,
                      ),
                    ),
                  ],
                ),
              ),
              if (showTagline)
                Text(
                  'Share the Route. Split the Cost. Never Lose the Journey.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: onDark
                        ? Colors.white.withValues(alpha: 0.78)
                        : AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
