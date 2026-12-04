// Paragliding flight phases for record mode (step 3 of the work order), the
// groundwork for the landing check of issue #14 (step 6).
//
// The design Enrique approved on 27-11-2026 after the pilot's third email:
// in Paragliding an impact never raises the alarm by itself; the app waits
// until the pilot is on the ground and still. Take-off is recognised two ways,
// because with strong wind it is almost vertical and without a run: a height
// change without walking (barometer), or ground speed without walking (GPS).
// After landing: walking for ~30 s means fine; completely still for ~90 s,
// ask at once; moving without walking (folding the wing), wait up to 5 min.
//
// In record mode it only writes down what it would have done. With the
// landing check on (step 6, built 29-11-2026 and off until the pilot's flights
// tune it) an "it would ask" becomes the question: the phase turns to asking
// until the pilot answers, walks off, or takes off again. An impact on the
// ground (27-11: it never raises the alarm by itself) marks a possible
// accident and waits, as a flight does, until the pilot is stopped. Every
// number below is a first guess for the record-mode flights to correct. Pure
// Dart; FlightRecorder (flight_recorder.dart) feeds it.
import 'dart:math';

typedef FlightLog = void Function(String line);

/// [flying] also covers the wait after an impact on the ground; [asking] is
/// the landing question, only with the landing check on.
enum FlightPhase { ground, flying, landed, asking }

/// What it would have done after a landing.
enum LandingVerdict {
  /// Walked [FlightTracker.walkOkSeconds] of the last
  /// [FlightTracker.walkWindowSeconds]: fine, nothing to ask.
  walkedOff,

  /// Still for [FlightTracker.stillAskSeconds]: it would ask now.
  stillAsk,

  /// [FlightTracker.maxWaitSeconds] without walking: it would ask then.
  waitedAsk,
}

/// One 2 s step: what the sensors said over those 2 s.
class FlightStep {
  final int tMs;

  /// Barometric altitude, metres (relative values matter only); null when
  /// the phone has no barometer.
  final double? altM;

  /// GPS ground speed, m/s; null without a recent fix.
  final double? speedMps;

  /// Walking (the same cadence check as the fall detector).
  final bool walking;

  /// No movement at all in these 2 s.
  final bool still;

  /// Highest G in these 2 s (linear, as the detector measures it).
  final double peakG;

  /// A knock of [FlightTracker.impactMarkG] or more in these 2 s that the raw
  /// accelerometer confirms, as the fall detector requires: the linear stream
  /// alone makes up phantom knocks (pilot's flight of 4-12-2026: 3 of 8).
  final bool knock;

  const FlightStep(this.tMs,
      {this.altM,
      this.speedMps,
      this.walking = false,
      this.still = false,
      this.peakG = 1.0,
      this.knock = false});
}

class FlightTracker {
  FlightTracker({required this.log, this.onVerdict, this.onAskEnded});

  final FlightLog log;
  final void Function(LandingVerdict verdict, int landedAtMs, int atMs)? onVerdict;

  /// The question ended by itself: "walked" (the pilot walked off) or
  /// "flying" (took off again: it cannot be answered in the air).
  final void Function(String reason)? onAskEnded;

  /// The landing check is on: an "it would ask" verdict opens the question
  /// (phase [FlightPhase.asking]) instead of going back to the ground.
  bool askEnabled = false;

  /// An impact this hard on the ground, confirmed by the raw accelerometer
  /// ([FlightStep.knock]), marks a possible accident (Trekking's observation
  /// threshold).
  static const double impactMarkG = 6.0;

  // First guesses, to be corrected with the record-mode flights.
  static const double takeoffClimbM = 25; // height change in the last minute
  static const int takeoffWindowS = 60;
  static const double takeoffSpeedMps = 5; // ~18 km/h over the ground
  static const int takeoffSpeedS = 10;
  static const int noWalkS = 10; // no walking in the last 10 s
  static const double landedAltRangeM = 2; // steady height over 30 s
  static const int landedS = 30;
  static const double landedSpeedMps = 2;
  // Walking 30 s out of the last 40: the cadence check misses a 2 s step now
  // and then even on real walking, so it is not 30 s in a row.
  static const int walkOkSeconds = 30;
  static const int walkWindowSeconds = 40;
  static const int stillAskSeconds = 90;
  static const int maxWaitSeconds = 300;

  FlightPhase phase = FlightPhase.ground;
  // When the current phase began: the take-off rules only look at steps from
  // then on, or the final glide before a landing would read as a new launch.
  int _phaseSinceMs = 0;
  final List<FlightStep> _history = [];
  int _takeoffAtMs = 0;
  int _landedAtMs = 0;
  final List<bool> _walkSinceLanding = [];
  int _stillS = 0;
  double _landingPeakG = 1.0;

  List<FlightStep> _last(int seconds, int nowMs) => _history
      .where((s) => nowMs - s.tMs < seconds * 1000 && s.tMs >= _phaseSinceMs)
      .toList();

  void step(FlightStep s) {
    _history.add(s);
    // Keep the longest window any rule needs.
    while (_history.isNotEmpty && s.tMs - _history.first.tMs > (takeoffWindowS + 4) * 1000) {
      _history.removeAt(0);
    }

    switch (phase) {
      case FlightPhase.ground:
        if (_checkTakeoff(s)) return;
        if (s.knock) _impactOnGround(s);
      case FlightPhase.flying:
        _checkLanding(s);
      case FlightPhase.landed:
        if (_checkTakeoff(s)) return; // a relaunch
        _afterLanding(s);
      case FlightPhase.asking:
        _whileAsking(s);
    }
  }

  // 27-11: in this profile an impact never raises the alarm by itself. It
  // marks a possible accident and waits, as after a flight, until the pilot is
  // stopped on the ground; then the three cases after a landing apply.
  void _impactOnGround(FlightStep s) {
    phase = FlightPhase.flying;
    _takeoffAtMs = s.tMs;
    _phaseSinceMs = s.tMs;
    log("SYLVIA FLIGHT: impact ${s.peakG.toStringAsFixed(1)}G on the ground → "
        "waiting until stopped, then the landing check");
  }

  // The question is open: walking off answers it, taking off again cancels it.
  void _whileAsking(FlightStep s) {
    if (_checkTakeoff(s)) {
      log("SYLVIA FLIGHT: flying again while asking → question withdrawn");
      onAskEnded?.call('flying');
      return;
    }
    _walkSinceLanding.add(s.walking);
    if (_walkSinceLanding.length > walkWindowSeconds ~/ 2) _walkSinceLanding.removeAt(0);
    final int walkS = _walkSinceLanding.where((w) => w).length * 2;
    if (walkS >= walkOkSeconds) {
      phase = FlightPhase.ground;
      _phaseSinceMs = s.tMs;
      log("SYLVIA FLIGHT: walking ${walkS}s while asking → answered, fine");
      onAskEnded?.call('walked');
    }
  }

  /// The person answered the question (I'm OK, or asked for help): back to
  /// the ground, armed again for a relaunch.
  void endAsk(int nowMs) {
    if (phase != FlightPhase.asking) return;
    phase = FlightPhase.ground;
    _phaseSinceMs = nowMs;
  }

  bool _checkTakeoff(FlightStep s) {
    final recent = _last(noWalkS, s.tMs);
    if (recent.any((x) => x.walking)) return false;

    // Height change in the last minute, without walking: a launch, also an
    // almost vertical one in strong wind. A hike gains height walking.
    final window = _last(takeoffWindowS, s.tMs).where((x) => x.altM != null).toList();
    if (window.length >= 2 && s.altM != null) {
      final double change = s.altM! - window.first.altM!;
      if (change.abs() >= takeoffClimbM) {
        _takeoff(s, "height ${change >= 0 ? '+' : ''}${change.toStringAsFixed(0)} m in "
            "${((s.tMs - window.first.tMs) / 1000).round()} s, not walking");
        return true;
      }
    }

    // Ground speed held for 10 s, without walking (a run ends in the air).
    final fast = _last(takeoffSpeedS, s.tMs);
    if (fast.length >= takeoffSpeedS ~/ 2 &&
        fast.every((x) => x.speedMps != null && x.speedMps! >= takeoffSpeedMps)) {
      _takeoff(s, "ground speed ${s.speedMps!.toStringAsFixed(1)} m/s for ${takeoffSpeedS}s, not walking");
      return true;
    }
    return false;
  }

  void _takeoff(FlightStep s, String why) {
    phase = FlightPhase.flying;
    _takeoffAtMs = s.tMs;
    _phaseSinceMs = s.tMs;
    log("SYLVIA FLIGHT: take-off ($why)");
  }

  void _checkLanding(FlightStep s) {
    final window = _last(landedS, s.tMs);
    if (s.tMs - _takeoffAtMs < landedS * 1000 || window.length < landedS ~/ 2) return;
    final alts = window.where((x) => x.altM != null).map((x) => x.altM!).toList();
    final bool steady = alts.isEmpty ||
        (alts.length >= landedS ~/ 2 && alts.reduce(max) - alts.reduce(min) <= landedAltRangeM);
    final speeds = window.where((x) => x.speedMps != null).map((x) => x.speedMps!).toList();
    final bool slow = speeds.isEmpty || speeds.every((v) => v < landedSpeedMps);
    // Without a barometer nor GPS nothing tells a landing.
    if (alts.isEmpty && speeds.isEmpty) return;
    if (!steady || !slow) return;

    phase = FlightPhase.landed;
    // The landing happened at the start of the steady window.
    _landedAtMs = window.first.tMs;
    _phaseSinceMs = _landedAtMs;
    _walkSinceLanding.clear();
    _stillS = 0;
    _landingPeakG = window.map((x) => x.peakG).fold(1.0, max);
    final int flightMin = ((_landedAtMs - _takeoffAtMs) / 60000).round();
    log("SYLVIA FLIGHT: landed after $flightMin min (height steady ${landedS}s"
        "${speeds.isEmpty ? '' : ', speed under ${landedSpeedMps.toStringAsFixed(0)} m/s'}, "
        "peak ${_landingPeakG.toStringAsFixed(1)}G)");
    // The steps already in the window count for what comes after.
    for (final x in window) {
      _afterLanding(x);
      if (phase != FlightPhase.landed) return;
    }
  }

  void _afterLanding(FlightStep s) {
    _walkSinceLanding.add(s.walking);
    if (_walkSinceLanding.length > walkWindowSeconds ~/ 2) _walkSinceLanding.removeAt(0);
    final int walkS = _walkSinceLanding.where((w) => w).length * 2;
    _stillS = s.still ? _stillS + 2 : 0;
    final int sinceS = ((s.tMs - _landedAtMs) / 1000).round();
    LandingVerdict? verdict;
    String? what;
    if (walkS >= walkOkSeconds) {
      verdict = LandingVerdict.walkedOff;
      what = "walking ${walkS}s of the last ${walkWindowSeconds}s after landing → fine, it would not ask";
    } else if (_stillS >= stillAskSeconds) {
      verdict = LandingVerdict.stillAsk;
      what = "still ${_stillS}s after landing → it WOULD ask now";
    } else if (sinceS >= maxWaitSeconds) {
      verdict = LandingVerdict.waitedAsk;
      what = "${sinceS}s after landing without walking off → it WOULD ask now";
    }
    if (verdict == null) return;
    log("SYLVIA FLIGHT: $what");
    _phaseSinceMs = s.tMs;
    if (askEnabled && verdict != LandingVerdict.walkedOff) {
      // The question: walking off answers it, a new take-off cancels it.
      phase = FlightPhase.asking;
      _walkSinceLanding.clear();
    } else {
      phase = FlightPhase.ground;
    }
    onVerdict?.call(verdict, _landedAtMs, s.tMs);
  }
}
