// Record mode outside Paragliding: one trace per outing of how the inactivity
// monitor sees the phone, one row every 2 s, with the GPS speed. It is the
// data for short inactivity times (race mode): how long the phone looks still
// while the person is on the move, and how long the stops last. It never
// sounds. Pure Dart: the service feeds it the accelerometer and the GPS speed,
// and saves the CSV it hands over.
import 'smart_sentinel.dart';

class StillnessRecorder {
  StillnessRecorder({required this.profile, required this.cvUpperBound});

  /// The profile armed when the trace began, for its header.
  final String profile;

  /// The rhythm bound for the walking column (the profile's, or Trekking's).
  final double cvUpperBound;

  // Its own detector, silent: the same bias filter and warm-up as Sylvia's,
  // and the horizontal-G buffer for the walking check.
  final ImpactDetector _detector = ImpactDetector(log: (_) {});
  final List<String> _rows = [];
  bool _fast = true;
  int _startMs = 0;
  int _nextStepMs = 0;

  double? _speed;
  int _speedAtMs = -(1 << 40);

  // Per step. "Moved" is the inactivity monitor's own test: a sample above
  // 1.15 G or below 0.85 G, or a jump of 0.15 G between two samples.
  double _lastG = 1.0;
  bool _moved = false;
  // The same test on samples at least 200 ms apart: what the monitor sees
  // when it runs at ~5 Hz (only inactivity armed).
  double _lastG5 = 1.0;
  int _lastG5AtMs = -(1 << 40);
  bool _moved5 = false;
  double _peakG = 1.0;
  bool _blocked = false;
  bool _gotSample = false;

  /// Rows so far.
  int get length => _rows.length;

  /// Whether it was set for the ~50 Hz rate.
  bool get fast => _fast;

  /// [fast]: the sensors run at ~50 Hz (falls armed) rather than ~5 Hz.
  void reset(int nowMs, {required bool fast}) {
    _startMs = nowMs;
    _nextStepMs = nowMs + 2000;
    rateChanged(nowMs, fast: fast);
  }

  /// The service restarted the sensors at the other rate: the detector starts
  /// over with Sylvia's settings for it; the trace goes on.
  void rateChanged(int nowMs, {required bool fast}) {
    _fast = fast;
    if (fast) {
      _detector.reset(nowMs);
    } else {
      _detector.reset(nowMs, biasAlpha: 0.98, warmupSamples: 20);
    }
  }

  void onRaw(double x, double y, double z, int nowMs) => _detector.onRaw(x, y, z, nowMs);

  /// [blocked]: an alarm running, a pause or the 10 s after a cancel. Those
  /// steps are marked, so the analysis can leave them out.
  void onLinear(double x, double y, double z, int nowMs, {required bool blocked}) {
    while (nowMs >= _nextStepMs) {
      _step(_nextStepMs);
      _nextStepMs += 2000;
    }
    if (blocked) _blocked = true;
    final out = _detector.onLinear(x, y, z, nowMs,
        blocked: blocked,
        detecting: true,
        observing: false,
        // Knocks are the shadow recorder's: here only the movement counts.
        yellowThreshold: double.infinity,
        orangeThreshold: 0);
    if (out == null) return;
    _gotSample = true;
    final double g = out.instantG;
    if ((g - _lastG).abs() > 0.15 || g > 1.15 || g < 0.85) _moved = true;
    _lastG = g;
    if (nowMs - _lastG5AtMs >= 200) {
      if ((g - _lastG5).abs() > 0.15 || g > 1.15 || g < 0.85) _moved5 = true;
      _lastG5 = g;
      _lastG5AtMs = nowMs;
    }
    if (g > _peakG) _peakG = g;
  }

  /// GPS ground speed; fixes worse than 50 m are ignored.
  void onGps(double speedMps, double accuracyM, int nowMs) {
    if (accuracyM <= 0 || accuracyM > 50 || speedMps < 0) return;
    _speed = speedMps;
    _speedAtMs = nowMs;
  }

  void _step(int tMs) {
    final double? speed = tMs - _speedAtMs <= 6000 ? _speed : null;
    final bool walking =
        _fast && isRhythmicMovement(_detector.gBuffer, _detector.measuredHz, cvUpperBound, (_) {});
    // A step with no sample (warming up, sensors silent) or blocked says
    // nothing about the person.
    final bool skip = _blocked || !_gotSample;
    _rows.add([
      ((tMs - _startMs) / 1000).round(),
      speed?.toStringAsFixed(1) ?? '',
      walking ? 1 : 0,
      _moved ? 0 : 1,
      _moved5 ? 0 : 1,
      _peakG.toStringAsFixed(2),
      skip ? 1 : 0,
    ].join(','));
    _moved = false;
    _moved5 = false;
    _peakG = 1.0;
    _blocked = false;
    _gotSample = false;
  }

  /// The trace so far, as CSV. [started]: wall-clock start, for the header.
  String toCsv(DateTime started) {
    final String header = '# stillness trace, profile $profile, started ${started.toIso8601String()}, '
        'sensors ${_fast ? '~50 Hz' : '~5 Hz'}; still = the inactivity monitor\'s test over the 2 s step, '
        'still5hz = the same at ~5 Hz, skip = blocked or no samples\n'
        't_s,speed_mps,walking,still,still5hz,peak_g,skip\n';
    return '$header${_rows.join('\n')}\n';
  }
}
