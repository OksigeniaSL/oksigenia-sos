// Record mode ("shadow"): a second Smart Sentinel at a lower threshold that
// never raises an alarm, for the detector study (step 3 of the work order).
//
// The 26-11 study found the 6 G threshold misses most lab falls (median peak
// 5.1 G) and that Running (10 G) and Trail (8 G) are far above them. Before
// lowering any threshold we need to know what a lower one would do in real
// use: how often a 4 G impact happens while running, and how it ends. This
// runs the same detector at 4 G next to the real one, notes each impact and
// how its observation would have ended (walking again, or the alarm), and
// hands over the sensor samples from a few seconds before the impact to the
// end of the observation, so they can be replayed through the oracle later.
//
// It changes nothing of what the real detector does. Pure Dart: the service
// feeds it the same samples and writes the recordings.
import 'dart:collection';

import 'smart_sentinel.dart';

/// One accelerometer sample. [raw]: with gravity (accelerometerEventStream);
/// otherwise linear (userAccelerometerEventStream). m/s².
class ShadowSample {
  final int tMs;
  final bool raw;
  final double x, y, z;
  const ShadowSample(this.tMs, this.raw, this.x, this.y, this.z);
}

/// How a shadow observation ended.
enum ShadowOutcome {
  /// Sustained walking or running: it would not have sounded.
  walkedAway,

  /// No sustained movement for the whole observation: it would have sounded.
  wouldAlarm,

  /// The real detector raised an alarm meanwhile, or the sensors stopped.
  interrupted,
}

/// One impact over the shadow threshold, with its samples.
class ShadowRecording {
  final int impactAtMs;
  final double impactG;
  final ShadowOutcome outcome;

  /// Seconds from the impact to the end of the observation.
  final int seconds;
  final List<ShadowSample> samples;

  const ShadowRecording(
      this.impactAtMs, this.impactG, this.outcome, this.seconds, this.samples);

  /// The samples as CSV: t_ms relative to the impact, stream (r = raw, l =
  /// linear), x, y, z.
  String toCsv() {
    final b = StringBuffer('t_ms,stream,x,y,z\n');
    for (final s in samples) {
      b.write('${s.tMs - impactAtMs},${s.raw ? 'r' : 'l'},'
          '${s.x.toStringAsFixed(3)},${s.y.toStringAsFixed(3)},${s.z.toStringAsFixed(3)}\n');
    }
    return b.toString();
  }
}

class ShadowRecorder {
  ShadowRecorder({
    required this.log,
    required this.onRecording,
    this.thresholdG = 4.0,
    this.observationSeconds = 60,
    this.settlingSeconds = 5,
    this.cvUpperBound = 1.30,
    this.preMs = 5000,
  }) {
    // Its log would repeat the real one (rate, peaks, impacts): silent.
    _detector = ImpactDetector(log: (_) {});
  }

  final SentinelLog log;
  final void Function(ShadowRecording) onRecording;
  final double thresholdG;
  final int observationSeconds;
  final int settlingSeconds;
  final double cvUpperBound;

  /// How much signal before the impact goes into a recording.
  final int preMs;

  late final ImpactDetector _detector;
  final ListQueue<ShadowSample> _pre = ListQueue();
  List<ShadowSample>? _capture;
  SentinelObservation? _observation;
  int _nextStepMs = 0;
  int _impactAtMs = 0;
  double _impactG = 0;
  int _shieldUntilMs = 0;

  /// Whether a shadow observation is running.
  bool get observing => _observation != null;

  void reset(int nowMs) {
    _detector.reset(nowMs);
    _pre.clear();
    if (_observation != null) _finish(nowMs, ShadowOutcome.interrupted);
  }

  void _keep(ShadowSample s) {
    final capture = _capture;
    if (capture != null) {
      capture.add(s);
      return;
    }
    _pre.addLast(s);
    while (_pre.isNotEmpty && s.tMs - _pre.first.tMs > preMs) {
      _pre.removeFirst();
    }
  }

  void onRaw(double x, double y, double z, int nowMs) {
    _keep(ShadowSample(nowMs, true, x, y, z));
    _detector.onRaw(x, y, z, nowMs);
  }

  /// [blocked]: the real detector's alarm is running (nothing is measured
  /// then). Returns nothing; recordings come through [onRecording].
  void onLinear(double x, double y, double z, int nowMs, {required bool blocked}) {
    _keep(ShadowSample(nowMs, false, x, y, z));

    final SentinelObservation? observation = _observation;
    if (observation != null) {
      if (blocked) {
        _finish(nowMs, ShadowOutcome.interrupted);
      } else {
        while (_observation != null && nowMs >= _nextStepMs) {
          final int stepAt = _nextStepMs;
          _nextStepMs += 2000;
          final step = observation.step(() => isRhythmicMovement(
              _detector.gBuffer, _detector.measuredHz, cvUpperBound, (_) {}));
          if (step == ObservationStep.walkedAway) {
            _finish(stepAt, ShadowOutcome.walkedAway);
          } else if (step == ObservationStep.expired) {
            _finish(stepAt, ShadowOutcome.wouldAlarm);
          }
        }
      }
    }

    final out = _detector.onLinear(x, y, z, nowMs,
        blocked: blocked || nowMs < _shieldUntilMs,
        detecting: true,
        observing: _observation != null,
        yellowThreshold: thresholdG,
        orangeThreshold: 0);
    if (out != null && out.impact && _observation == null) {
      _impactAtMs = nowMs;
      _impactG = out.impactG;
      _shieldUntilMs = nowMs + 3000; // as the real detector's shield
      _observation = SentinelObservation(
          totalSeconds: observationSeconds, settlingSeconds: settlingSeconds, log: (_) {});
      _nextStepMs = nowMs + 2000;
      _capture = List<ShadowSample>.from(_pre);
      _pre.clear();
      log("SYLVIA SHADOW: impact ${_impactG.toStringAsFixed(2)}G (record mode, threshold ${thresholdG.toStringAsFixed(1)}G)");
    }
  }

  void _finish(int atMs, ShadowOutcome outcome) {
    final int seconds = ((atMs - _impactAtMs) / 1000).round();
    final String what = switch (outcome) {
      ShadowOutcome.walkedAway => "moving again after ${seconds}s, it would not have sounded",
      ShadowOutcome.wouldAlarm => "${seconds}s without sustained movement, it WOULD have sounded",
      ShadowOutcome.interrupted => "interrupted after ${seconds}s",
    };
    log("SYLVIA SHADOW: ${_impactG.toStringAsFixed(2)}G → $what");
    final recording = ShadowRecording(
        _impactAtMs, _impactG, outcome, seconds, _capture ?? const []);
    _observation = null;
    _capture = null;
    _impactG = 0;
    _detector.clearBuffer();
    onRecording(recording);
  }
}
