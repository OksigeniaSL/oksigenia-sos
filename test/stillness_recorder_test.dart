// Record mode outside Paragliding: synthetic accelerometer samples
// (support/synthetic_signal.dart) and a GPS speed through StillnessRecorder,
// one row every 2 s.
import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/detector/stillness_recorder.dart';

import 'support/synthetic_signal.dart';

/// The rows of [csv] as maps by column name.
List<Map<String, String>> _rows(String csv) {
  final lines = csv.trimRight().split('\n').where((l) => !l.startsWith('#')).toList();
  final cols = lines.first.split(',');
  return [
    for (final l in lines.skip(1))
      {for (final (i, v) in l.split(',').indexed) cols[i]: v},
  ];
}

void main() {
  test('still, walking and still again: still, speed and walking per 2 s step', () {
    final (raw, lin) = generateSignal({'seed': 11, 'segments': [
      ['still', 30, 0], ['walk', 30, 1.9], ['still', 30, 0],
    ]});
    final rec = StillnessRecorder(profile: 'trailMtb', cvUpperBound: 1.50);
    rec.reset(0, fast: true);
    for (int i = 0; i < lin.length; i++) {
      final int t = i * sampleDtMs;
      if (i % 50 == 0) {
        final double s = t / 1000;
        rec.onGps(s >= 30 && s < 60 ? 1.4 : 0.0, 6, t);
      }
      rec.onRaw(raw[i].$1, raw[i].$2, raw[i].$3, t);
      rec.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t, blocked: false);
    }
    final csv = rec.toCsv(DateTime(2026, 12, 18, 10));
    expect(csv, startsWith('# stillness trace, profile trailMtb, started 2026-12-18T10:00:00'));
    expect(csv.split('\n')[1], 't_s,speed_mps,walking,still,still5hz,peak_g,skip');
    final rows = _rows(csv);
    expect(rows.length, 44); // 90 s, one row per 2 s, the last step not over yet
    // The first steps warm the detector up: nothing to say yet.
    expect(rows.first['skip'], '1');
    bool inSeg(Map<String, String> r, int from, int to) {
      final int s = int.parse(r['t_s']!);
      return s > from + 2 && s <= to;
    }
    final still1 = rows.where((r) => inSeg(r, 6, 30));
    // Each row ends its step; the one at 60 s already has the stop's GPS fix.
    final walk = rows.where((r) => inSeg(r, 32, 58));
    final still2 = rows.where((r) => inSeg(r, 62, 90));
    expect(still1.every((r) => r['still'] == '1' && r['skip'] == '0'), isTrue);
    expect(still2.every((r) => r['still'] == '1' && r['still5hz'] == '1'), isTrue);
    expect(walk.every((r) => r['still'] == '0' && r['speed_mps'] == '1.4'), isTrue);
    expect(walk.where((r) => r['walking'] == '1').length, greaterThan(walk.length ~/ 2));
    expect(still1.every((r) => r['walking'] == '0'), isTrue);
  });

  test('blocked steps (alarm, pause) are marked to be left out', () {
    final (raw, lin) = generateSignal({'seed': 5, 'segments': [['still', 30, 0]]});
    final rec = StillnessRecorder(profile: 'running', cvUpperBound: 1.50);
    rec.reset(0, fast: true);
    for (int i = 0; i < lin.length; i++) {
      final int t = i * sampleDtMs;
      rec.onRaw(raw[i].$1, raw[i].$2, raw[i].$3, t);
      rec.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t, blocked: t >= 10000 && t < 20000);
    }
    final rows = _rows(rec.toCsv(DateTime(2026)));
    final blocked = rows.where((r) {
      final int s = int.parse(r['t_s']!);
      return s > 10 && s <= 20;
    });
    expect(blocked.every((r) => r['skip'] == '1'), isTrue);
    // No speed without a GPS fix.
    expect(rows.every((r) => r['speed_mps'] == ''), isTrue);
  });

  test('at ~5 Hz (only inactivity armed) it still tells moving from still', () {
    final (raw, lin) = generateSignal({'seed': 3, 'segments': [
      ['still', 40, 0], ['walk', 30, 1.9],
    ]});
    final rec = StillnessRecorder(profile: 'equitation', cvUpperBound: 1.30);
    rec.reset(0, fast: false);
    for (int i = 0; i < lin.length; i += 10) {
      final int t = i * sampleDtMs;
      rec.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t, blocked: false);
    }
    final csv = rec.toCsv(DateTime(2026));
    expect(csv, contains('sensors ~5 Hz'));
    final rows = _rows(csv);
    final still = rows.where((r) {
      final int s = int.parse(r['t_s']!);
      return s > 10 && s <= 40;
    });
    final moving = rows.where((r) => int.parse(r['t_s']!) > 42);
    expect(still.every((r) => r['still'] == '1' && r['skip'] == '0'), isTrue);
    expect(moving.every((r) => r['still'] == '0'), isTrue);
    // No rhythm check at this rate.
    expect(rows.every((r) => r['walking'] == '0'), isTrue);
  });
}
