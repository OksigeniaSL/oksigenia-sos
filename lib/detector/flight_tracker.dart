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
// accident and waits, as a flight does, until the pilot is stopped. Since the
// pilot's first flight (4-12-2026) only a knock right after walking or
// running counts (handling the gear at the launch gives real 6-7 G knocks),
// and getting up, walking or moving about, closes it, so that an aborted
// launch never sounds in the second attempt (Enrique, 5-12-2026). Since the
// third (6-12-2026) a knock does not count either within a minute of the phone
// lying on its own: picking up the bag shakes the walking check and knocks
// (Enrique, 9-12-2026). Every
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

  /// After a knock on the ground (not a flight), moving about
  /// [FlightTracker.gotUpSeconds] of the last [FlightTracker.gotUpWindowSeconds]:
  /// up and busy with the gear, fine, nothing to ask.
  gotUp,

  /// Still for [FlightTracker.stillAskSeconds]: it would ask now.
  stillAsk,

  /// [FlightTracker.maxWaitSeconds] without walking: it would ask then.
  waitedAsk;

  /// It would ask the landing question.
  bool get asks => this == stillAsk || this == waitedAsk;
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
  /// ([FlightStep.knock]) and right after walking or running
  /// ([walkBeforeKnockS]), marks a possible accident (Trekking's observation
  /// threshold).
  static const double impactMarkG = 6.0;

  // First guesses, to be corrected with the record-mode flights.
  static const double takeoffClimbM = 25; // height change in the last minute
  static const int takeoffWindowS = 60;
  static const double takeoffSpeedMps = 5; // ~18 km/h over the ground
  static const int takeoffSpeedS = 10;
  // Ground speed no one keeps up on foot for 10 s with a wing (~25 km/h): a
  // take-off even when the walking check says walking. In the air it fires
  // now and then (wind on the phone, turbulence, settling into the harness):
  // on the pilot's flight of 5-12-2026 it held the take-off back 90 s.
  static const double takeoffFastMps = 7;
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
  // A knock counts only with walking or running in the 10 s before it: a fall
  // happens on the move, the gear is handled standing (pilot's flight of
  // 4-12-2026: the hike's knock at 16:40 counts, the launch's at 17:14 not).
  static const int walkBeforeKnockS = 10;
  // Nor within 60 s of the phone lying on its own: 20 s in a row with no
  // movement and no peak above 1.01 G. Carried, even standing still, it reads
  // 1.02-1.14 G; lying, 1.00-1.01 (pilot's flights of 4, 5 and 6-12-2026).
  // On 6-12 both knocks on the ground were the bag picked up after minutes on
  // the ground, read as walking for 8-12 s. 20 s, not 10: an alarm, a pause and
  // the 10 s after a cancel give empty steps that look the same.
  static const int lyingBeforeKnockS = 60;
  static const int lyingS = 20;
  static const double lyingPeakG = 1.01;
  // After a knock on the ground, moving 60 s of the last 80: up, laying out
  // the wing again (an aborted launch); someone hurt moves now and then.
  static const int gotUpSeconds = 60;
  static const int gotUpWindowSeconds = 80;

  FlightPhase phase = FlightPhase.ground;
  // When the current phase began: the take-off rules only look at steps from
  // then on, or the final glide before a landing would read as a new launch.
  int _phaseSinceMs = 0;
  final List<FlightStep> _history = [];
  int _takeoffAtMs = 0;
  int _landedAtMs = 0;
  final List<bool> _walkSinceLanding = [];
  final List<bool> _moveSinceLanding = [];
  int _stillS = 0;
  // The wait comes from a knock on the ground, not from a flight.
  bool _groundKnock = false;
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
        if (_groundKnock && (_checkTakeoff(s) || _walkingOn(s))) return;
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
    // Walking before it, not in its own step: the knock shakes the walking
    // check (6-12-2026, 10:28: still for 10 s, then the knock read as walking).
    if (!_last(walkBeforeKnockS, s.tMs).any((x) => x.walking && x.tMs < s.tMs)) {
      log("SYLVIA FLIGHT: knock ${s.peakG.toStringAsFixed(1)}G on the ground, not "
          "walking before → not marked (handling the gear)");
      return;
    }
    if (_lyingBefore(s.tMs)) {
      log("SYLVIA FLIGHT: knock ${s.peakG.toStringAsFixed(1)}G on the ground, the phone lay "
          "on its own in the last ${lyingBeforeKnockS}s → not marked (picking up the gear)");
      return;
    }
    phase = FlightPhase.flying;
    _takeoffAtMs = s.tMs;
    _phaseSinceMs = s.tMs;
    _landedAtMs = s.tMs;
    _groundKnock = true;
    _walkSinceLanding.clear();
    log("SYLVIA FLIGHT: impact ${s.peakG.toStringAsFixed(1)}G on the ground → "
        "waiting until stopped, then the landing check");
  }

  // The phone lay on its own, [lyingS] in a row, in the [lyingBeforeKnockS]
  // before [nowMs].
  bool _lyingBefore(int nowMs) {
    int run = 0;
    for (final x in _last(lyingBeforeKnockS, nowMs)) {
      if (x.tMs >= nowMs) break;
      run = (x.still && x.peakG <= lyingPeakG) ? run + 1 : 0;
      if (run * 2 >= lyingS) return true;
    }
    return false;
  }

  // Waiting after a knock on the ground: walking on (a stumble on the hike)
  // closes it without waiting for the height to settle, which on a climb it
  // would not until the launch.
  bool _walkingOn(FlightStep s) {
    _walkSinceLanding.add(s.walking);
    if (_walkSinceLanding.length > walkWindowSeconds ~/ 2) _walkSinceLanding.removeAt(0);
    final int walkS = _walkSinceLanding.where((w) => w).length * 2;
    if (walkS < walkOkSeconds) return false;
    _verdict(s, LandingVerdict.walkedOff,
        "walking ${walkS}s of the last ${walkWindowSeconds}s after the knock → fine, it would not ask");
    return true;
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
    final fast = _last(takeoffSpeedS, s.tMs);
    bool heldAbove(double v) =>
        fast.length >= takeoffSpeedS ~/ 2 && fast.every((x) => x.speedMps != null && x.speedMps! >= v);

    // Too fast for walking or running, held for 10 s: walking or not.
    if (heldAbove(takeoffFastMps)) {
      _takeoff(s, "ground speed ${s.speedMps!.toStringAsFixed(1)} m/s for ${takeoffSpeedS}s, too fast to be on foot");
      return true;
    }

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
    if (heldAbove(takeoffSpeedMps)) {
      _takeoff(s, "ground speed ${s.speedMps!.toStringAsFixed(1)} m/s for ${takeoffSpeedS}s, not walking");
      return true;
    }
    return false;
  }

  void _takeoff(FlightStep s, String why) {
    phase = FlightPhase.flying;
    _groundKnock = false;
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
    _moveSinceLanding.clear();
    _stillS = 0;
    _landingPeakG = window.map((x) => x.peakG).fold(1.0, max);
    final int flightMin = ((_landedAtMs - _takeoffAtMs) / 60000).round();
    log("SYLVIA FLIGHT: ${_groundKnock ? 'stopped' : 'landed'} after $flightMin min (height steady ${landedS}s"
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
    _moveSinceLanding.add(!s.still);
    if (_moveSinceLanding.length > gotUpWindowSeconds ~/ 2) _moveSinceLanding.removeAt(0);
    final int moveS = _moveSinceLanding.where((m) => m).length * 2;
    _stillS = s.still ? _stillS + 2 : 0;
    final int sinceS = ((s.tMs - _landedAtMs) / 1000).round();
    LandingVerdict? verdict;
    String? what;
    if (walkS >= walkOkSeconds) {
      verdict = LandingVerdict.walkedOff;
      what = "walking ${walkS}s of the last ${walkWindowSeconds}s after landing → fine, it would not ask";
    } else if (_groundKnock && moveS >= gotUpSeconds) {
      verdict = LandingVerdict.gotUp;
      what = "moving ${moveS}s of the last ${gotUpWindowSeconds}s after the knock → up, fine, it would not ask";
    } else if (_stillS >= stillAskSeconds) {
      verdict = LandingVerdict.stillAsk;
      what = "still ${_stillS}s after landing → it WOULD ask now";
    } else if (sinceS >= maxWaitSeconds) {
      verdict = LandingVerdict.waitedAsk;
      what = "${sinceS}s after landing without walking off → it WOULD ask now";
    }
    if (verdict == null) return;
    _verdict(s, verdict, what!);
  }

  void _verdict(FlightStep s, LandingVerdict verdict, String what) {
    log("SYLVIA FLIGHT: $what");
    _phaseSinceMs = s.tMs;
    _groundKnock = false;
    if (askEnabled && verdict.asks) {
      // The question: walking off answers it, a new take-off cancels it.
      phase = FlightPhase.asking;
      _walkSinceLanding.clear();
    } else {
      phase = FlightPhase.ground;
    }
    onVerdict?.call(verdict, _landedAtMs, s.tMs);
  }
}
