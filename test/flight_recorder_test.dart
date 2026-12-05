// Record mode in Paragliding, end to end: synthetic accelerometer samples
// (support/synthetic_signal.dart), pressure falling as the wing climbs and a
// GPS ground speed, through FlightRecorder to one flight trace.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/detector/flight_recorder.dart';

import 'support/synthetic_signal.dart';

/// Pressure (hPa) at [altM] in the standard atmosphere, the inverse of
/// altitudeFromHpa.
double _hpaAt(double altM) => 1013.25 * pow(1 - altM / 44330.0, 5.255).toDouble();

void main() {
  test('altitude from pressure: 100 m is about 100 m', () {
    expect(altitudeFromHpa(_hpaAt(1600)) - altitudeFromHpa(_hpaAt(1500)), closeTo(100, 0.01));
  });

  test('launch, flight, landing and walking off: one trace, no question', () {
    // Accelerometer: standing, carried in the air, landed, walking off.
    final (raw, lin) = generateSignal({'seed': 31, 'segments': [
      ['still', 60, 0], ['still', 340, 0], ['still', 40, 0], ['walk', 40, 1.9],
    ]});
    final logs = <String>[];
    final traces = <(String, String)>[];
    final rec = FlightRecorder(log: logs.add, onTrace: (n, c) => traces.add((n, c)));
    rec.reset(0);
    double alt = 1500;
    for (int i = 0; i < lin.length; i++) {
      final int t = i * sampleDtMs;
      final double s = t / 1000;
      // Height: 60 s at the launch, 40 s climbing 1.2 m/s almost on the spot,
      // 300 s gliding down, then on the ground.
      if (s >= 60 && s < 100) alt += 1.2 * sampleDtMs / 1000;
      if (s >= 100 && s < 400) alt -= 0.4 * sampleDtMs / 1000;
      if (i % 10 == 0) rec.onPressure(_hpaAt(alt), t); // 5 Hz
      if (i % 50 == 0) { // GPS every second
        final double speed = s < 100 ? 0.3 : (s < 400 ? 8.0 : (s < 440 ? 0.3 : 1.3));
        rec.onGps(speed, 8, t);
      }
      rec.onRaw(raw[i].$1, raw[i].$2, raw[i].$3, t);
      rec.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t, blocked: false);
    }
    expect(logs.first, contains('take-off (height +'));
    expect(logs.any((l) => l.contains('landed after')), isTrue);
    expect(logs.last, contains('it would not ask'));
    expect(traces, hasLength(1));
    final (name, csv) = traces.single;
    expect(name, startsWith('flight_'));
    expect(name, endsWith('_walkedOff'));
    final lines = csv.trimRight().split('\n');
    expect(lines[0], startsWith('# take-off'));
    expect(lines[1], 't_ms,phase,alt_m,speed_mps,walking,still,peak_g');
    // 2 min before the launch, then the flight: about one row per 2 s.
    expect(lines.length, greaterThan(60 + 150));
    expect(lines.any((l) => l.contains(',flying,')), isTrue);
  });

  test('on the ground only a knock the raw accelerometer confirms is marked', () {
    List<String> knock(String kind, {String before = 'walk'}) {
      final (raw, lin) = generateSignal({'seed': 7, 'segments': [
        [before, 30, 1.9], [kind, 0.1, 12.0], ['still', 10, 0],
      ]});
      final logs = <String>[];
      final rec = FlightRecorder(log: logs.add, onTrace: (_, __) {});
      rec.reset(0);
      for (int i = 0; i < lin.length; i++) {
        final int t = i * sampleDtMs;
        rec.onRaw(raw[i].$1, raw[i].$2, raw[i].$3, t);
        rec.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t, blocked: false);
      }
      return logs;
    }

    expect(knock('ghost'), isEmpty);
    expect(knock('impact').single, contains('on the ground → waiting'));
    // Standing, as when handling the gear at the launch: written down only.
    expect(knock('impact', before: 'still').single, contains('not marked'));
  });
}
