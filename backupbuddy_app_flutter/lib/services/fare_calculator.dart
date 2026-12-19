import '../models/app_models.dart';

/// Input representing one passenger segment in a shared route.
class FarePassengerInput {
  const FarePassengerInput({
    required this.id,
    required this.label,
    required this.distanceKm,
    this.seats = 1,
  });

  final String id;
  final String label;
  final double distanceKm;
  final int seats;
}

/// Real, dynamic proportional distance-based fare splitting engine.
/// No hardcoded example fares: every figure is derived from route distance,
/// total route fare, passenger-km share, base fee, and platform safety fee.
class FareCalculator {
  FareCalculator._();

  static const double defaultBaseFarePerBooking = 20.0;
  static const double defaultSafetyFeeRate = 0.04; // 4% safety & recovery fee
  static const double soloRatePerKm = 12.0; // benchmark for savings comparison

  /// Splits [totalRouteFare] fairly across all [passengers] based on each
  /// passenger's seat-weighted distance contribution (`distanceKm * seats`).
  static List<FareBreakdown> splitRouteFare({
    required double totalRouteDistanceKm,
    required double totalRouteFare,
    required List<FarePassengerInput> passengers,
    double baseFarePerBooking = defaultBaseFarePerBooking,
    double safetyFeeRate = defaultSafetyFeeRate,
  }) {
    if (passengers.isEmpty ||
        totalRouteDistanceKm <= 0 ||
        totalRouteFare <= 0) {
      return const [];
    }

    final totalSeatKm = passengers.fold<double>(
      0,
      (sum, p) => sum + (p.distanceKm.clamp(0, totalRouteDistanceKm) * p.seats),
    );

    if (totalSeatKm <= 0) return const [];

    // Reserve base fare pool within the shared route fare only when feasible.
    final totalBasePool = passengers.length * baseFarePerBooking;
    final variableFarePool = (totalRouteFare - totalBasePool).clamp(
      totalRouteFare * 0.55,
      totalRouteFare,
    );
    final effectiveBasePerBooking =
        (totalRouteFare - variableFarePool) / passengers.length;

    return passengers.map((p) {
      final clampedKm = p.distanceKm.clamp(0.0, totalRouteDistanceKm);
      final passengerSeatKm = clampedKm * p.seats;
      final shareRatio = passengerSeatKm / totalSeatKm;

      // Raw distance-proportional charge from the shared route pool
      final rawDistanceCharge = variableFarePool * shareRatio;

      // Solo benchmark lets riders transparently see shared-cost adjustment
      final soloFare =
          (baseFarePerBooking + (clampedKm * soloRatePerKm * p.seats))
              .roundToDouble();

      final subtotalBeforeSafety = effectiveBasePerBooking + rawDistanceCharge;
      final sharedDiscount = (subtotalBeforeSafety - soloFare).clamp(
        -soloFare,
        0.0,
      );

      final safetyFee = (subtotalBeforeSafety * safetyFeeRate);
      final finalFare = (subtotalBeforeSafety + safetyFee);

      return FareBreakdown(
        passengerId: p.id,
        passengerLabel: p.label,
        distanceKm: clampedKm,
        seats: p.seats,
        baseFare: _round2(effectiveBasePerBooking),
        distanceCharge: _round2(rawDistanceCharge),
        sharedAdjustment: _round2(sharedDiscount),
        platformAndSafetyFee: _round2(safetyFee),
        finalFare: finalFare.roundToDouble(),
        soloEquivalentFare: soloFare,
        overlapSharePercent: _round2(shareRatio * 100),
      );
    }).toList();
  }

  /// Calculates a single passenger's fare preview before joining an existing ride.
  static FareBreakdown estimateJoinFare({
    required SharedRide ride,
    required int pickupIndex,
    required int dropIndex,
    required int seats,
    String passengerLabel = 'You',
  }) {
    final safeStart = pickupIndex.clamp(0, ride.stops.length - 1);
    final safeEnd = dropIndex.clamp(safeStart, ride.stops.length - 1);
    final riderDistance =
        (ride.stops[safeEnd].kmFromStart - ride.stops[safeStart].kmFromStart)
            .abs()
            .clamp(1.0, ride.totalDistanceKm);

    final inputs = <FarePassengerInput>[
      ...ride.segments.map(
        (s) => FarePassengerInput(
          id: s.passengerId,
          label: s.passengerName,
          distanceKm:
              (ride.stops[s.dropStopIndex].kmFromStart -
                      ride.stops[s.pickupStopIndex].kmFromStart)
                  .abs(),
          seats: s.seats,
        ),
      ),
      FarePassengerInput(
        id: 'preview_user',
        label: passengerLabel,
        distanceKm: riderDistance,
        seats: seats,
      ),
    ];

    final splits = splitRouteFare(
      totalRouteDistanceKm: ride.totalDistanceKm,
      totalRouteFare: ride.totalRouteFare,
      passengers: inputs,
    );

    return splits.last;
  }

  static double _round2(double value) => (value * 100).round() / 100.0;
}
