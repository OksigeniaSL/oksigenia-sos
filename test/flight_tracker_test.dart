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

  test('the walking check firing in the air does not hold the take-off back', () {
    // Pilot's flight of 5-12-2026: a short launch, then 90 s in the air with
    // the walking check on most 2 s steps, at 8-11 m/s.
    final s = _Session()
      ..run(30, still: true)
      ..run(8, walking: true, speed: 3) // the run
      ..run(10, walking: true, speed: 9.5, climb: -1.5)
      ..run(2, speed: 9, climb: -1.5);
    expect(s.t.phase, FlightPhase.flying);
    expect(s.logs.single, contains('too fast to be on foot'));
  });

  test('walking downhill fast is no take-off', () {
    final s = _Session()..run(300, walking: true, speed: 2.5, climb: -0.6);
    expect(s.t.phase, FlightPhase.ground);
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

  test('a knock standing at the launch (the gear) is not marked', () {
    // Pilot's flight of 4-12-2026, 17:14: 6.6 G real, putting on the harness.
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, speed: 1.2) // the hike
      ..run(120, still: true) // at the launch
      ..run(2, peak: 6.6, knock: true)
      ..run(400, still: true);
    expect(s.logs.single, contains('not marked'));
    expect(s.verdicts, isEmpty);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('a stumble on the hike and climbing on: closed walking, nothing at the launch', () {
    // 4-12-2026, 16:40: 7.1 G hiking up. The height never settles on the climb,
    // so before it was closed only at the launch, where it would have asked.
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, climb: 0.2, speed: 1.0)
      ..run(2, peak: 7.1, knock: true)
      ..run(780, walking: true, climb: 0.2, speed: 1.0) // 13 min more of climb
      ..run(600, still: true); // preparing at the launch
    expect(s.verdicts, [LandingVerdict.walkedOff]);
    expect(s.askEnds, isEmpty);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('an aborted launch: up, laying out the wing, waiting for the wind, relaunch: nothing sounds', () {
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, still: true, peak: 1.05) // ready at the launch, the phone on the pilot
      ..run(8, walking: true, speed: 3) // the run
      ..run(2, peak: 7.0, knock: true) // aborted, a fall
      ..run(10, still: true) // down a moment
      ..run(180) // up: pulling the wing back, laying it out again
      ..run(400, still: true) // clipped in, waiting for a cycle
      ..run(6, walking: true, speed: 3) // the second run
      ..run(14, speed: 9, climb: 0.2);
    expect(s.verdicts, [LandingVerdict.gotUp]);
    expect(s.askEnds, isEmpty);
    expect(s.t.phase, FlightPhase.flying);
  });

  test('a fall in the run and lying there: it asks', () {
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, still: true, peak: 1.05) // standing ready: carried, it reads 1.02-1.14 G
      ..run(8, walking: true, speed: 3)
      ..run(2, peak: 7.0, knock: true)
      ..run(140, still: true);
    expect(s.verdicts, [LandingVerdict.stillAsk]);
    expect(s.t.phase, FlightPhase.asking);
  });

  test('a fall in the run and moving only now and then: it asks at 5 min', () {
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, still: true, peak: 1.05) // standing ready: carried, it reads 1.02-1.14 G
      ..run(8, walking: true, speed: 3)
      ..run(2, peak: 7.0, knock: true);
    for (int i = 0; i < 40; i++) {
      s
        ..run(4) // a movement
        ..run(10, still: true);
    }
    expect(s.verdicts, [LandingVerdict.waitedAsk]);
    expect(s.t.phase, FlightPhase.asking);
  });

  test('after a flight, folding the wing (moving, not walking) still waits and asks', () {
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, still: true)
      ..run(40, climb: 1.2, speed: 0.5) // take-off
      ..run(300, climb: -0.4, speed: 8) // the flight
      ..run(400); // landed, folding
    expect(s.verdicts, [LandingVerdict.waitedAsk]);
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

  test('picking up the bag that lay on the ground: the knock is not marked', () {
    // Pilot's flight of 6-12-2026, 09:54 at the launch: the phone lay still for
    // minutes (1.00 G), was picked up (8 s read as walking), then 7.5 G.
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, speed: 1.2) // the hike
      ..run(300, still: true) // the bag on the ground
      ..run(8, walking: true, peak: 3.0) // picked up
      ..run(2, peak: 7.5, knock: true)
      ..run(400, still: true);
    expect(s.logs.single, contains('lay on its own'));
    expect(s.verdicts, isEmpty);
    expect(s.t.phase, FlightPhase.ground);
  });

  test("the knock's own step is not walking before it", () {
    // 6-12-2026, 10:28, 18 min after landing: picked up, 10 s still, then
    // 6.3 G, and the knock itself read as walking. Marked, it would have asked.
    final s = _Session()
      ..t.askEnabled = true
      ..run(12, walking: true, peak: 3.0, speed: 0.2)
      ..run(10, still: true, peak: 1.05)
      ..run(2, peak: 6.3, knock: true, walking: true)
      ..run(400, still: true);
    expect(s.logs.single, contains('not walking before'));
    expect(s.verdicts, isEmpty);
    expect(s.t.phase, FlightPhase.ground);
  });

  test('a short rest does not hide a fall: lying needs 20 s in a row', () {
    // An alarm, a pause or the 10 s after a cancel give empty steps.
    final s = _Session()
      ..t.askEnabled = true
      ..run(60, walking: true, speed: 1.2)
      ..run(10, still: true) // 10 s of empty steps
      ..run(20, walking: true, speed: 1.2)
      ..run(2, peak: 7.0, knock: true)
      ..run(140, still: true);
    expect(s.verdicts, [LandingVerdict.stillAsk]);
    expect(s.t.phase, FlightPhase.asking);
  });
}
