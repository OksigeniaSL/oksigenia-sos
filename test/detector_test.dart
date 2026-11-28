// Smart Sentinel, the fall detector, against its oracle.
//
// test/fixtures/detector_cases.json holds synthetic signals (as recipes) and
// what the detector must do with each: it is written by the oracle in
// oksigenia-hq (agents/sos/herramientas/detector-oraculo/oraculo.py), the
// faithful Python port of the detector made for the 26-11 study. This file
// builds the same signals with the same generator, runs them through
// lib/detector/smart_sentinel.dart with the service's timing (a 2 s
// observation step, a 3 s shield) and expects the same events at the same
// millisecond. If the detector is changed on purpose, the oracle changes with
// it and the fixture is written again.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/detector/smart_sentinel.dart';

const double _g = 9.81;
const int _dtMs = 20; // 50 Hz

// name: (yellow, orange, settling, observation, cvUpper) — activity_profile.dart
const Map<String, (double, double, int, int, double)> _profiles = {
  'trekking': (6.0, 10.0, 5, 60, 1.30),
  'running': (10.0, 14.0, 5, 60, 1.50),
  'trailMtb': (8.0, 13.0, 5, 60, 1.50),
  'mountaineering': (6.0, 10.0, 5, 90, 1.30),
};

/// The oracle's generator, number for number.
class _Lcg {
  _Lcg(int seed) : _s = seed & 0x7fffffff;
  int _s;
  double next() {
    _s = (_s * 1103515245 + 12345) & 0x7fffffff;
    return _s / 0x7fffffff;
  }

  double noise(double amp) => (next() * 2.0 - 1.0) * amp;
}

typedef _Xyz = (double, double, double);

(List<_Xyz>, List<_Xyz>) _generate(Map<String, dynamic> recipe) {
  final rng = _Lcg(recipe['seed'] as int);
  final List<_Xyz> raw = [], lin = [];
  double phase = 0.0;
  for (final seg in recipe['segments'] as List) {
    final String kind = seg[0] as String;
    final double seconds = (seg[1] as num).toDouble();
    final double param = (seg[2] as num).toDouble();
    final int n = (seconds * 1000 / _dtMs).round();
    switch (kind) {
      case 'still':
        for (int i = 0; i < n; i++) {
          final lx = rng.noise(0.05), ly = rng.noise(0.05), lz = rng.noise(0.05);
          lin.add((lx, ly, lz));
          raw.add((lx, ly, lz + _g));
        }
      case 'walk':
      case 'run':
        final double f = param;
        final (double ax, double ay, double az) =
            kind == 'walk' ? (2.5, 1.5, 2.0) : (7.0, 5.0, 9.0);
        for (int i = 0; i < n; i++) {
          phase += 2 * pi * f * (_dtMs / 1000.0) * (1.0 + rng.noise(0.08));
          final lx = ax * sin(phase) + rng.noise(0.3);
          final ly = ay * sin(phase + 1.0) + rng.noise(0.3);
          final lz = az * sin(2 * phase) + rng.noise(0.3);
          lin.add((lx, ly, lz));
          raw.add((lx, ly, lz + _g));
        }
      case 'freefall':
        for (int i = 0; i < n; i++) {
          final lx = rng.noise(0.2), ly = rng.noise(0.2), lz = -_g + rng.noise(0.2);
          lin.add((lx, ly, lz));
          final rx = rng.noise(0.3), ry = rng.noise(0.3), rz = rng.noise(0.3);
          raw.add((rx, ry, rz));
        }
      case 'impact':
      case 'ghost':
        final double mag = (param - 1.0) * _g;
        for (int i = 0; i < n; i++) {
          final lx = 0.6 * mag, ly = rng.noise(0.1), lz = 0.8 * mag;
          lin.add((lx, ly, lz));
          raw.add(kind == 'impact' ? (lx, ly, lz + _g) : (0.0, 0.0, _g));
        }
      default:
        throw ArgumentError(kind);
    }
  }
  return (raw, lin);
}

/// Runs one case with the service's timing and returns its events.
List<List<Object>> _run(Map<String, dynamic> c) {
  final (yellowTh, orangeTh, settling, observationSec, cvUpper) =
      _profiles[c['profile']]!;
  final (raw, lin) = _generate(c['recipe'] as Map<String, dynamic>);
  final int rawDelay = (c['rawDelay'] as int?) ?? 0;

  final List<List<Object>> events = [];
  int t = 0;
  final detector = ImpactDetector(log: (line) {
    if (line.contains('DESCARTADO')) events.add(['ghost', t]);
  });
  detector.reset(0);

  int? cooldownUntil;
  bool yellow = false, alarm = false;
  SentinelObservation? observation;
  int? nextTick;

  for (int i = 0; i < lin.length; i++) {
    t = i * _dtMs;
    // Timers due before this sample: the shield, then the observation steps.
    if (cooldownUntil != null && t >= cooldownUntil) cooldownUntil = null;
    while (nextTick != null && t >= nextTick) {
      final int tick = nextTick;
      nextTick = tick + 2000;
      final step = observation!.step(() => isRhythmicMovement(
          detector.gBuffer, detector.measuredHz, cvUpper, (_) {}));
      if (step == ObservationStep.walkedAway) {
        events.add(['green', tick]);
        yellow = false;
        nextTick = null;
        detector.clearBuffer();
      } else if (step == ObservationStep.expired) {
        nextTick = null;
        events.add(['alarm', tick]);
        alarm = true;
        yellow = false;
        detector.clearBuffer();
      }
    }
    if (alarm) break;

    final int j = i - rawDelay;
    if (j >= 0) detector.onRaw(raw[j].$1, raw[j].$2, raw[j].$3, t);
    final out = detector.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t,
        blocked: alarm || cooldownUntil != null,
        detecting: true,
        observing: yellow || alarm,
        yellowThreshold: yellowTh,
        orangeThreshold: orangeTh);
    if (out != null && out.impact) {
      events.add(['yellow', t]);
      cooldownUntil = t + 3000;
      if (!yellow && !alarm) {
        yellow = true;
        observation = SentinelObservation(
            totalSeconds: observationSec, settlingSeconds: settling, log: (_) {});
        nextTick = t + 2000;
      }
    }
  }
  return events;
}

void main() {
  final fixture = jsonDecode(
      File('test/fixtures/detector_cases.json').readAsStringSync()) as Map<String, dynamic>;

  group('Smart Sentinel against its oracle', () {
    for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final expected = (c['expected'] as List)
            .map((e) => [(e as List)[0] as String, e[1] as int])
            .toList();
        expect(_run(c), expected);
      });
    }
  });

  test('inactivity only: at 5 Hz it measures movement after ~4 s', () {
    final d = ImpactDetector(log: (_) {});
    d.reset(0, biasAlpha: 0.98, warmupSamples: 20);
    final firstAt = <int>[];
    for (int t = 0; t <= 6000; t += 200) {
      final out = d.onLinear(0.01, 0.0, 0.02, t,
          blocked: false, detecting: false, observing: false,
          yellowThreshold: 6.0, orangeThreshold: 10.0);
      if (out != null) {
        firstAt.add(t);
        expect(out.impact, isFalse);
        expect(out.instantG, closeTo(1.0, 0.01));
      }
    }
    expect(firstAt.first, 4000);
    expect(d.gBuffer, isEmpty, reason: 'no fall detection, no buffer');
  });

  group('observation', () {
    test('warns 10 s before the end, once', () {
      final o = SentinelObservation(totalSeconds: 60, settlingSeconds: 5, log: (_) {});
      final warnedAt = <int>[];
      for (int i = 0; i < 30; i++) {
        o.step(() => false);
        if (o.orangeNow) warnedAt.add(o.countdown);
      }
      expect(warnedAt, [10]);
    });

    test('walking during the settling time does not count', () {
      final o = SentinelObservation(totalSeconds: 60, settlingSeconds: 5, log: (_) {});
      // Steps at 2 and 4 s are inside the 5 s settling window.
      expect(o.step(() => true), ObservationStep.watching);
      expect(o.step(() => true), ObservationStep.watching);
      expect(o.step(() => true), ObservationStep.watching); // 6 s: 1/3
      expect(o.step(() => true), ObservationStep.watching); // 8 s: 2/3
      expect(o.step(() => true), ObservationStep.walkedAway); // 10 s: 3/3
    });

    test('a pause in the walking starts the count again', () {
      final o = SentinelObservation(totalSeconds: 60, settlingSeconds: 5, log: (_) {});
      final pattern = [false, false, true, true, false, true, true, true];
      final steps = pattern.map((r) => o.step(() => r)).toList();
      expect(steps.last, ObservationStep.walkedAway);
      expect(steps.sublist(0, 7).every((s) => s == ObservationStep.watching), isTrue);
    });
  });
}
