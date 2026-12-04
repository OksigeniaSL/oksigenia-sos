// Paragliding flight phases (record mode): take-off by height or by speed,
// landing, and what it would do after it. Synthetic 2 s steps; the numbers
// are the first guesses in FlightTracker, the record-mode flights will tune
// them.
import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/detector/flight_tracker.dart';

/// Builds a session step by step, 2 s apart.
class _Session {
  final logs = <String>[];
  final verdicts = <LandingVerdict>[];
  final askEnds = <String>[];
  late final FlightTracker t = FlightTracker(
      log: logs.add, onVerdict: (v, _, __) => verdicts.add(v), onAskEnded: askEnds.add);
  int ms = 0;
  double alt = 1500;

  /// [seconds] of steps; [climb] m/s of height change; [speed] m/s ground speed.
  void run(int seconds,
      {double climb = 0,
      double? speed,
      bool walking = false,
      bool still = false,
      bool baro = true,
      double peak = 1.0,
      bool knock = false}) {
    for (int i = 0; i < seconds ~/ 2; i++) {
      ms += 2000;
      alt += climb * 2;
      t.step(FlightStep(ms,
          altM: baro ? alt : null,
          speedMps: speed,
          walking: walking,
          still: still,
          peakG: peak,
          knock: knock));
    }
  }
}

void main() {
  test('a hike gains height walking: no take-off', () {
    final s = _Session()..run(600, climb: 0.3, walking: true, speed: 1.2);
    expect(s.t.phase, FlightPhase.ground);
    expect(s.logs, isEmpty);
  });

  test('a near-vertical launch in strong wind: take-off by height', () {
    final s = _Session()
      ..run(60, still: true) // ready at the launch, standing
      ..run(40, climb: 1.2, speed: 0.5); // lifted almost on the spot
    expect(s.t.phase, FlightPhase.flying);
    expect(s.logs.single, contains('take-off (height +'));
  });

  test('a running launch: take-off by ground speed', () {
    final s = _Session()
      ..run(30, still: true)
      ..run(6, walking: true, speed: 3) // the run
      ..run(14, speed: 9, climb: 0.2); // in the air, height barely changing yet
    expect(s.t.phase, FlightPhase.flying);
    expect(s.logs.single, contains('ground speed'));
  });

  test('landing and walking off: fine, nothing to ask', () {
    final s = _Session()
      ..run(30, still: true)
      ..run(60, climb: 1.5, speed: 6)
      ..run(1200, climb: -0.5, speed: 8) // a 20 min flight
      ..run(40, speed: 0.3) // landed, folding the wing
      ..run(40, walking: true, speed: 1.2);
    expect(s.logs.any((l) => l.contains('landed after')), isTrue);
    expect(s.verdicts, [LandingVerdict.walkedOff]);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('landing and lying still: it would ask after 90 s', () {
    final s = _Session()
      ..run(30, still: true)
      ..run(60, climb: 1.5, speed: 6)
      ..run(600, climb: -0.5, speed: 8)
      ..run(120, still: true, speed: 0);
    expect(s.verdicts, [LandingVerdict.stillAsk]);
    expect(s.logs.last, contains('still 90s'));
  });

  test('landing and moving without walking: it waits 5 min, then would ask', () {
    final s = _Session()
      ..run(30, still: true)
      ..run(60, climb: 1.5, speed: 6)
      ..run(600, climb: -0.5, speed: 8)
      ..run(400, speed: 0.4); // moving, not walking, not still
    expect(s.verdicts, [LandingVerdict.waitedAsk]);
  });

  test('the final glide does not read as a new launch after landing', () {
    final s = _Session()
      ..run(30, still: true)
      ..run(60, climb: 1.5, speed: 6)
      ..run(120, climb: -2.0, speed: 9) // steep final glide
      ..run(36, speed: 0.2) // landed
      ..run(20, speed: 0.2);
    expect(s.logs.where((l) => l.contains('take-off')), hasLength(1));
    expect(s.t.phase, FlightPhase.landed);
  });

  test('without a barometer, GPS alone takes off and lands', () {
    final s = _Session()
      ..run(30, still: true, baro: false)
      ..run(20, speed: 8, baro: false)
      ..run(300, speed: 9, baro: false)
      ..run(40, speed: 0.5, baro: false)
      ..run(40, walking: true, speed: 1.3, baro: false);
    expect(s.verdicts, [LandingVerdict.walkedOff]);
  });

  // ---- The landing check (step 6): asking, and what ends the question ----

  _Session flownAndStill() => _Session()
    ..t.askEnabled = true
    ..run(30, still: true)
    ..run(60, climb: 1.5, speed: 6)
    ..run(600, climb: -0.5, speed: 8)
    ..run(130, speed: 0, still: true); // landed and lying still

  test('with the landing check on, lying still opens the question', () {
    final s = flownAndStill();
    expect(s.verdicts, [LandingVerdict.stillAsk]);
    expect(s.t.phase, FlightPhase.asking);
  });

  test('without it (record mode) the same landing only notes what it would do', () {
    final s = _Session()
      ..run(30, still: true)
      ..run(60, climb: 1.5, speed: 6)
      ..run(600, climb: -0.5, speed: 8)
      ..run(130, speed: 0, still: true);
    expect(s.verdicts, [LandingVerdict.stillAsk]);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('walking off while asked answers the question', () {
    final s = flownAndStill()..run(40, walking: true, speed: 1.2);
    expect(s.askEnds, ['walked']);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('a few steps are not walking off: the question stays', () {
    final s = flownAndStill()..run(10, walking: true, speed: 1.2)..run(20, still: true);
    expect(s.askEnds, isEmpty);
    expect(s.t.phase, FlightPhase.asking);
  });

  test('flying again withdraws the question (a top landing and relaunch)', () {
    final s = flownAndStill()..run(40, climb: 1.2, speed: 0.5);
    expect(s.askEnds, ['flying']);
    expect(s.t.phase, FlightPhase.flying);
  });

  test('an answer on the screen closes the question, armed for a relaunch', () {
    final s = flownAndStill();
    s.t.endAsk(s.ms);
    expect(s.t.phase, FlightPhase.ground);
    s.run(40, climb: 1.2, speed: 0.5);
    expect(s.t.phase, FlightPhase.flying);
  });

  test('an impact on the ground waits until stopped, then asks if still', () {
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, speed: 1.2) // hiking up
      ..run(2, peak: 8.0, knock: true) // a hard knock (dragged by the wing, a fall)
      ..run(140, speed: 0, still: true);
    expect(s.logs.any((l) => l.contains('impact 8.0G on the ground')), isTrue);
    expect(s.verdicts, [LandingVerdict.stillAsk]);
    expect(s.t.phase, FlightPhase.asking);
  });

  test('a phantom knock the raw accelerometer does not confirm: nothing', () {
    // Pilot's flight of 4-12-2026, 17:07 at the launch: 12.8 G linear, raw
    // peak 24 m/s². Marked, it would have asked before the take-off.
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, speed: 1.2)
      ..run(2, peak: 12.8)
      ..run(400, speed: 0, still: true);
    expect(s.logs, isEmpty);
    expect(s.verdicts, isEmpty);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('an impact on the ground and walking on: fine, nothing asked', () {
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, speed: 1.2)
      ..run(2, peak: 8.0, knock: true)
      ..run(120, walking: true, speed: 1.2);
    expect(s.verdicts, [LandingVerdict.walkedOff]);
    expect(s.t.phase, FlightPhase.ground);
  });
}
