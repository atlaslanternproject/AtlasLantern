// REG105 — Passo di viaggio (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(travelDistance(TravelPace.normal).milesPerDay, 24);
    expect(travelDistance(TravelPace.fast).feetPerMinute, 400);
    expect(extendedTravelDc(8), isNull);
    expect(extendedTravelDc(9), 11);
    expect(extendedTravelDc(11), 13);
    expect(specialMilesPerHour(80), 8);
    expect(withGoodRoad(TravelPace.slow), TravelPace.normal);
    expect(withGoodRoad(TravelPace.fast), TravelPace.fast);
  });
}
