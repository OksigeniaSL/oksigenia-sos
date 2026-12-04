// Record mode in Paragliding: turns the sensors into 2 s FlightTracker steps
// and writes one trace per flight. It never sounds. Pure Dart: the service
// feeds it the accelerometer, the barometer and the GPS speed, and saves the
// trace it hands over.
import 'dart:collection';
import 'dart:math';

import 'flight_tracker.dart';
import 'smart_sentinel.dart';

/// Barometric altitude, metres, from pressure in hPa (standard atmosphere).
/// Only differences matter here.
double altitudeFromHpa(double hPa) => 44330.0 * (1 - pow(hPa / 1013.25, 1 / 5.255));

class FlightRecorder {
  FlightRecorder({required this.log, required this.onTrace, this.onAsk, this.onAskEnded}) {
    _tracker = FlightTracker(
        log: log, onVerdict: _onVerdict, onAskEnded: (reason) => onAskEnded?.call(reason));
  }

  final FlightLog log;

  /// A finished flight: a short name for the file and its CSV.
  final void Function(String name, String csv) onTrace;

  /// With the landing check on: it asks now ([landedAtMs]: when the pilot
  /// came to a stop).
  final void Function(LandingVerdict verdict, int landedAtMs)? onAsk;

  /// The question ended by itself ("walked" or "flying").
  final void Function(String reason)? onAskEnded;

  /// The landing check is on: an "it would ask" opens the question.
  set askEnabled(bool on) => _tracker.askEnabled = on;

  /// The person answered the question.
  void endAsk(int nowMs) => _tracker.endAsk(nowMs);

  // For its horizontal-G buffer and sample rate (the walking check), and for
  // the knocks on the ground: at FlightTracker.impactMarkG it reports only
  // those the raw accelerometer confirms, as in fall detection.
  final ImpactDetector _detector = ImpactDetector(log: (_) {});
  late final FlightTracker _tracker;

  FlightPhase get phase => _tracker.phase;

  double _pressureSum = 0;
  int _pressureN = 0;
  double? _speed;
  int _speedAtMs = -(1 << 40);
  double _lastG = 1.0;
  bool _moved = false;
  double _peakG = 1.0;
  bool _knock = false;
  int _nextStepMs = 0;

  // 2 min of steps before a take-off, then the whole flight to the verdict.
  static const int _preRows = 60;
  final ListQueue<String> _pre = ListQueue();
  List<String>? _flightRows;
  int _flightStartMs = 0;
  double? _flightStartAlt;

  void reset(int nowMs) {
    _detector.reset(nowMs);
    _nextStepMs = nowMs + 2000;
  }

  void onRaw(double x, double y, double z, int nowMs) => _detector.onRaw(x, y, z, nowMs);

  /// [blocked]: an alarm running, a pause or the 10 s after a cancel.
  void onLinear(double x, double y, double z, int nowMs, {required bool blocked}) {
    while (nowMs >= _nextStepMs) {
      _step(_nextStepMs);
      _nextStepMs += 2000;
    }
    final out = _detector.onLinear(x, y, z, nowMs,
        blocked: blocked,
        detecting: true,
        observing: false,
        yellowThreshold: FlightTracker.impactMarkG,
        orangeThreshold: 0);
    if (out == null) return;
    if (out.impact) _knock = true;
    final double g = out.instantG;
    // Movement as the inactivity monitor measures it.
    if ((g - _lastG).abs() > 0.15 || g > 1.15 || g < 0.85) _moved = true;
    _lastG = g;
    if (g > _peakG) _peakG = g;
  }

  void onPressure(double hPa, int nowMs) {
    _pressureSum += hPa;
    _pressureN++;
  }

  /// GPS ground speed; fixes worse than 50 m are ignored.
  void onGps(double speedMps, double accuracyM, int nowMs) {
    if (accuracyM <= 0 || accuracyM > 50 || speedMps < 0) return;
    _speed = speedMps;
    _speedAtMs = nowMs;
  }

  void _step(int tMs) {
    final double? alt = _pressureN > 0 ? altitudeFromHpa(_pressureSum / _pressureN) : null;
    _pressureSum = 0;
    _pressureN = 0;
    final double? speed = tMs - _speedAtMs <= 6000 ? _speed : null;
    final bool walking = isRhythmicMovement(
        _detector.gBuffer, _detector.measuredHz, 1.50, (_) {});
    final bool still = !_moved;
    final double peak = _peakG;
    final bool knock = _knock;
    _moved = false;
    _peakG = 1.0;
    _knock = false;

    final FlightPhase before = _tracker.phase;
    _tracker.step(FlightStep(tMs,
        altM: alt, speedMps: speed, walking: walking, still: still, peakG: peak, knock: knock));
    final FlightPhase after = _tracker.phase;

    final String row = [
      tMs,
      after.name,
      alt?.toStringAsFixed(1) ?? '',
      speed?.toStringAsFixed(1) ?? '',
      walking ? 1 : 0,
      still ? 1 : 0,
      peak.toStringAsFixed(2),
    ].join(',');

    if (_flightRows == null && before != FlightPhase.flying && after == FlightPhase.flying) {
      // Take-off: the trace starts 2 min earlier.
      _flightRows = List<String>.from(_pre)..add(row);
      _pre.clear();
      _flightStartMs = tMs;
      _flightStartAlt = alt;
      return;
    }
    final rows = _flightRows;
    if (rows != null) {
      rows.add(row);
      return;
    }
    _pre.addLast(row);
    while (_pre.length > _preRows) {
      _pre.removeFirst();
    }
  }

  void _onVerdict(LandingVerdict verdict, int landedAtMs, int atMs) {
    if (verdict != LandingVerdict.walkedOff && _tracker.phase == FlightPhase.asking) {
      onAsk?.call(verdict, landedAtMs);
    }
    final rows = _flightRows;
    if (rows == null) return;
    // The verdict comes from inside _step, before that step's row is added:
    // the trace ends with the step before it.
    final int flightMin = ((landedAtMs - _flightStartMs) / 60000).round();
    final header = '# take-off at t=$_flightStartMs ms'
        '${_flightStartAlt == null ? '' : ', ${_flightStartAlt!.toStringAsFixed(0)} m'}, '
        'landed at t=$landedAtMs ms after $flightMin min, verdict ${verdict.name} at t=$atMs ms\n'
        't_ms,phase,alt_m,speed_mps,walking,still,peak_g\n';
    onTrace('flight_${flightMin}min_${verdict.name}', '$header${rows.join('\n')}\n');
    _flightRows = null;
  }
}
