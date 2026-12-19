import 'package:backupbuddy_app/services/fare_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FareCalculator dynamic distance-based splitting', () {
    test('splits proportionally for 30/20/10 km journeys on 300 pool', () {
      final splits = FareCalculator.splitRouteFare(
        totalRouteDistanceKm: 30,
        totalRouteFare: 300,
        passengers: const [
          FarePassengerInput(id: 'A', label: 'Passenger A', distanceKm: 30),
          FarePassengerInput(id: 'B', label: 'Passenger B', distanceKm: 20),
          FarePassengerInput(id: 'C', label: 'Passenger C', distanceKm: 10),
        ],
      );

      expect(splits.length, 3);
      // Passenger A travels 3x farther than C, so their distance charge must be 3x
      expect(
        splits[0].distanceCharge,
        closeTo(splits[2].distanceCharge * 3, 0.05),
      );
      // Passenger B travels 2x farther than C
      expect(
        splits[1].distanceCharge,
        closeTo(splits[2].distanceCharge * 2, 0.05),
      );
      // Share percentages sum to 100%
      final shareSum = splits.fold<double>(
        0,
        (s, b) => s + b.overlapSharePercent,
      );
      expect(shareSum, closeTo(100, 0.1));
      // Longer ride costs more than shorter ride
      expect(splits[0].finalFare, greaterThan(splits[1].finalFare));
      expect(splits[1].finalFare, greaterThan(splits[2].finalFare));
    });

    test('adapts dynamically when total route fare changes', () {
      final low = FareCalculator.splitRouteFare(
        totalRouteDistanceKm: 40,
        totalRouteFare: 200,
        passengers: const [
          FarePassengerInput(id: 'A', label: 'A', distanceKm: 40),
          FarePassengerInput(id: 'B', label: 'B', distanceKm: 20),
        ],
      );
      final high = FareCalculator.splitRouteFare(
        totalRouteDistanceKm: 40,
        totalRouteFare: 500,
        passengers: const [
          FarePassengerInput(id: 'A', label: 'A', distanceKm: 40),
          FarePassengerInput(id: 'B', label: 'B', distanceKm: 20),
        ],
      );

      expect(high[0].finalFare, greaterThan(low[0].finalFare));
      expect(high[1].finalFare, greaterThan(low[1].finalFare));
    });
  });
}
