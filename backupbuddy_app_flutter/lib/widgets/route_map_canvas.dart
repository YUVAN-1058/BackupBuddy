// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../theme/app_colors.dart';

/// Polished vector city-map visualization showing driver routes, passenger
/// overlaps, pickup/drop-off markers, and optional live pulse.
class RouteMapCanvas extends StatefulWidget {
  const RouteMapCanvas({
    super.key,
    required this.stops,
    this.segments = const [],
    this.highlightedSegmentIndex,
    this.height = 240,
    this.showLegend = true,
    this.multiVehicleMode = false,
    this.badgeText,
  });

  final List<RouteStop> stops;
  final List<PassengerSegment> segments;
  final int? highlightedSegmentIndex;
  final double height;
  final bool showLegend;
  final bool multiVehicleMode;
  final String? badgeText;

  @override
  State<RouteMapCanvas> createState() => _RouteMapCanvasState();
}

class _RouteMapCanvasState extends State<RouteMapCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1F8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              return CustomPaint(
                size: Size.infinite,
                painter: _VectorRouteMapPainter(
                  stops: widget.stops,
                  segments: widget.segments,
                  highlightedIndex: widget.highlightedSegmentIndex,
                  pulseValue: _pulse.value,
                  multiVehicleMode: widget.multiVehicleMode,
                ),
              );
            },
          ),
          // Top badge
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.teal,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.badgeText ??
                        (widget.multiVehicleMode
                            ? 'Multi-Vehicle Group Recovery'
                            : 'Live Route Match'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Compass / mock map attribution chip
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.navy.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.explore_outlined, size: 13, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Corridor View',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.showLegend)
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: widget.multiVehicleMode
                      ? const [
                          _LegendDot(
                            color: AppColors.routeVehicleA,
                            label: 'Vehicle A (4 pax)',
                          ),
                          _LegendDot(
                            color: AppColors.routeVehicleB,
                            label: 'Vehicle B (3 pax)',
                          ),
                          _LegendDot(
                            color: AppColors.routeVehicleC,
                            label: 'Vehicle C (1 pax)',
                          ),
                        ]
                      : [
                          const _LegendDot(
                            color: AppColors.routeDriver,
                            label: 'Driver Route',
                          ),
                          const _LegendDot(
                            color: AppColors.routeOverlap,
                            label: 'Shared Overlap',
                          ),
                          if (widget.segments.isNotEmpty)
                            const _LegendDot(
                              color: AppColors.routeDetour,
                              label: 'Detour',
                            ),
                        ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _VectorRouteMapPainter extends CustomPainter {
  _VectorRouteMapPainter({
    required this.stops,
    required this.segments,
    required this.highlightedIndex,
    required this.pulseValue,
    required this.multiVehicleMode,
  });

  final List<RouteStop> stops;
  final List<PassengerSegment> segments;
  final int? highlightedIndex;
  final double pulseValue;
  final bool multiVehicleMode;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Base land tone
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEDF2F7),
    );

    // 2. Decorative city blocks / parks / river
    final parkPaint = Paint()..color = const Color(0xFFD7ECE7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.06,
          size.height * 0.14,
          size.width * 0.22,
          size.height * 0.28,
        ),
        const Radius.circular(18),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.68,
          size.height * 0.56,
          size.width * 0.24,
          size.height * 0.26,
        ),
        const Radius.circular(18),
      ),
      parkPaint,
    );

    // Soft water corridor
    final riverPath = Path()
      ..moveTo(0, size.height * 0.36)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.24,
        size.width * 0.65,
        size.height * 0.66,
        size.width,
        size.height * 0.50,
      );
    canvas.drawPath(
      riverPath,
      Paint()
        ..color = const Color(0xFFD3E6FA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );

    // 3. Subtle street grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..strokeWidth = 2;
    for (int i = 1; i <= 5; i++) {
      final y = size.height * (i / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    for (int i = 1; i <= 6; i++) {
      final x = size.width * (i / 7);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    if (stops.length < 2) return;

    final pts = stops
        .map(
          (s) => Offset(
            s.mapPosition.dx * size.width,
            s.mapPosition.dy * size.height * 0.88 + 6,
          ),
        )
        .toList();

    if (multiVehicleMode) {
      _paintMultiVehicleRoutes(canvas, size, pts);
      return;
    }

    // 4. Driver baseline route polyline (navy)
    final mainPath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      mainPath.lineTo(pts[i].dx, pts[i].dy);
    }
    // Soft glow
    canvas.drawPath(
      mainPath,
      Paint()
        ..color = AppColors.navy.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      mainPath,
      Paint()
        ..color = AppColors.routeDriver
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 5. Passenger overlapping route lanes (slightly offset parallel strokes)
    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (seg.pickupStopIndex >= pts.length ||
          seg.dropStopIndex >= pts.length ||
          seg.pickupStopIndex >= seg.dropStopIndex) {
        continue;
      }
      final isHighlighted = highlightedIndex == null || highlightedIndex == i;
      final offset = (i + 1) * 5.5;
      final segPath = Path()
        ..moveTo(
          pts[seg.pickupStopIndex].dx,
          pts[seg.pickupStopIndex].dy + offset,
        );
      for (int p = seg.pickupStopIndex + 1; p <= seg.dropStopIndex; p++) {
        segPath.lineTo(pts[p].dx, pts[p].dy + offset);
      }
      canvas.drawPath(
        segPath,
        Paint()
          ..color = seg.color.withValues(alpha: isHighlighted ? 0.92 : 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isHighlighted ? 3.5 : 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Small detour indicator curve near midpoint stop
    if (pts.length >= 3) {
      final detourMid = pts[1];
      final detourPath = Path()
        ..moveTo(detourMid.dx - 16, detourMid.dy + 10)
        ..quadraticBezierTo(
          detourMid.dx - 26,
          detourMid.dy - 14,
          detourMid.dx + 4,
          detourMid.dy - 4,
        );
      canvas.drawPath(
        detourPath,
        Paint()
          ..color = AppColors.routeDetour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // 6. Animated live vehicle marker along corridor
    final t = pulseValue;
    final segCount = pts.length - 1;
    final scaled = t * segCount;
    final segIdx = scaled.floor().clamp(0, segCount - 1);
    final localT = scaled - segIdx;
    final vehiclePos = Offset.lerp(pts[segIdx], pts[segIdx + 1], localT)!;

    canvas.drawCircle(
      vehiclePos,
      10 + pulseValue * 7,
      Paint()
        ..color = AppColors.teal.withValues(alpha: (1 - pulseValue) * 0.35),
    );
    canvas.drawCircle(vehiclePos, 6.5, Paint()..color = AppColors.teal);
    canvas.drawCircle(vehiclePos, 3.2, Paint()..color = Colors.white);

    // 7. Stop markers + code badges
    for (int i = 0; i < stops.length; i++) {
      final pos = pts[i];
      final isEnd = i == 0 || i == stops.length - 1;

      canvas.drawCircle(
        pos,
        isEnd ? 11 : 9,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        pos,
        isEnd ? 8.5 : 6.5,
        Paint()
          ..color = i == 0
              ? AppColors.blue
              : (i == stops.length - 1 ? AppColors.teal : AppColors.navy),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: stops[i].code,
          style: TextStyle(
            color: Colors.white,
            fontSize: isEnd ? 9.5 : 8,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));

      // Label pill under/above stop
      final labelTp = TextPainter(
        text: TextSpan(
          text: stops[i].name.split(' ').first,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelOffset = Offset(
        (pos.dx - labelTp.width / 2).clamp(8.0, size.width - labelTp.width - 8),
        i.isEven ? pos.dy - 26 : pos.dy + 14,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            labelOffset.dx - 5,
            labelOffset.dy - 2,
            labelTp.width + 10,
            labelTp.height + 4,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.90),
      );
      labelTp.paint(canvas, labelOffset);
    }
  }

  void _paintMultiVehicleRoutes(
    Canvas canvas,
    Size size,
    List<Offset> pts,
  ) {
    final hub = pts.length > 1 ? pts[1] : pts.first;
    final dest = pts.last;

    final routes = [
      (pts[0], AppColors.routeVehicleA, 'A·4', -14.0),
      (hub, AppColors.routeVehicleB, 'B·3', 2.0),
      (
        pts.length > 2 ? pts[2] : Offset(size.width * 0.62, size.height * 0.45),
        AppColors.routeVehicleC,
        'C·1',
        16.0,
      ),
    ];

    // Faint cancelled route reference
    final cancelled = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      cancelled.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      cancelled,
      Paint()
        ..color = AppColors.danger.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    for (final (origin, color, badge, curve) in routes) {
      final path = Path()
        ..moveTo(origin.dx, origin.dy)
        ..quadraticBezierTo(
          (origin.dx + dest.dx) / 2,
          (origin.dy + dest.dy) / 2 + curve * 2.2,
          dest.dx,
          dest.dy,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round,
      );

      // Pulsing recovery vehicle pin
      final pos = Offset.lerp(origin, dest, (pulseValue * 0.65) + 0.1)!;
      canvas.drawCircle(pos, 10, Paint()..color = Colors.white);
      canvas.drawCircle(pos, 7.5, Paint()..color = color);

      final tp = TextPainter(
        text: TextSpan(
          text: badge,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          origin.dx - tp.width / 2 - 6,
          origin.dy - 24,
          tp.width + 12,
          tp.height + 5,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = Colors.white);
      tp.paint(canvas, Offset(origin.dx - tp.width / 2, origin.dy - 22));
    }

    // Destination node
    canvas.drawCircle(dest, 12, Paint()..color = Colors.white);
    canvas.drawCircle(dest, 9, Paint()..color = AppColors.navy);
    canvas.drawCircle(dest, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _VectorRouteMapPainter oldDelegate) => true;
}
