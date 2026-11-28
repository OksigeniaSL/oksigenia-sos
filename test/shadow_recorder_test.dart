// Record mode: a 4 G shadow detector that never sounds and keeps the samples
// of each impact for the detector study. Same synthetic signals as the
// detector tests (support/synthetic_signal.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/detector/shadow_recorder.dart';

import 'support/synthetic_signal.dart';

/// Feeds a signal through a recorder, in time order, raw before linear.
(List<ShadowRecording>, List<String>) _run(List<List<Object>> segments,
    {int seed = 21, int? blockFromMs}) {
  final (raw, lin) = generateSignal({'seed': seed, 'segments': segments});
  final recordings = <ShadowRecording>[];
  final logs = <String>[];
  final rec = ShadowRecorder(log: logs.add, onRecording: recordings.add);
  rec.reset(0);
  for (int i = 0; i < lin.length; i++) {
    final t = i * sampleDtMs;
    rec.onRaw(raw[i].$1, raw[i].$2, raw[i].$3, t);
    rec.onLinear(lin[i].$1, lin[i].$2, lin[i].$3, t,
        blocked: blockFromMs != null && t >= blockFromMs);
  }
  return (recordings, logs);
}

void main() {
  test('a 4.6 G knock and stillness: it would have sounded', () {
    final (recs, logs) = _run([
      ['still', 6, 0], ['walk', 10, 1.9], ['impact', 0.06, 4.6], ['still', 70, 0],
    ]);
    expect(recs, hasLength(1));
    final r = recs.single;
    expect(r.outcome, ShadowOutcome.wouldAlarm);
    expect(r.seconds, 60);
    expect(r.impactG, closeTo(4.6, 0.05));
    // Samples from ~5 s before the impact to the end of the observation,
    // both streams.
    expect(r.samples.first.tMs - r.impactAtMs, inInclusiveRange(-5000, -4900));
    expect(r.samples.last.tMs - r.impactAtMs, greaterThanOrEqualTo(59000));
    expect(r.samples.any((s) => s.raw), isTrue);
    expect(r.samples.any((s) => !s.raw), isTrue);
    expect(logs.last, contains('WOULD have sounded'));
  });

  test('a 4.6 G knock and walking on: it would not have sounded', () {
    final (recs, _) = _run([
      ['still', 6, 0], ['walk', 10, 1.9], ['impact', 0.06, 4.6], ['still', 6, 0],
      ['walk', 30, 1.9],
    ]);
    expect(recs.single.outcome, ShadowOutcome.walkedAway);
    expect(recs.single.seconds, lessThan(20));
  });

  test('under 4 G nothing is recorded', () {
    final (recs, logs) = _run([
      ['still', 6, 0], ['walk', 10, 1.9], ['impact', 0.06, 3.6], ['still', 20, 0],
    ]);
    expect(recs, isEmpty);
    expect(logs, isEmpty);
  });

  test('a real alarm interrupts the shadow observation', () {
    final (recs, _) = _run([
      ['still', 6, 0], ['walk', 10, 1.9], ['impact', 0.06, 4.6], ['still', 30, 0],
    ], blockFromMs: 25000);
    expect(recs.single.outcome, ShadowOutcome.interrupted);
  });

  test('the CSV has a header and times relative to the impact', () {
    final (recs, _) = _run([
      ['still', 6, 0], ['walk', 10, 1.9], ['impact', 0.06, 4.6], ['still', 70, 0],
    ]);
    final lines = recs.single.toCsv().trimRight().split('\n');
    expect(lines.first, 't_ms,stream,x,y,z');
    expect(lines.any((l) => l.startsWith('0,l,')), isTrue);
    expect(lines[1], matches(RegExp(r'^-\d+,[rl],-?\d+\.\d{3},-?\d+\.\d{3},-?\d+\.\d{3}$')));
  });
}
