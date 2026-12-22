/// What the contact receives: the SOS, the test SMS and the last SMS before the
/// battery dies, built in one place for both isolates (step 4 of the work
/// order, decision 4 of 28-11-2026).
///
///     SOS OKSIGENIA
///     Possible fall at 14:32 (UTC+1), alarm not cancelled.
///     [the person's own note]
///     43.19752 N 4.85733 W +/-8 m alt 1834 m
///     https://maps.google.com/?q=…
///     https://www.openstreetmap.org/?mlat=…&zoom=15
///     Bat 63%. Call me. If I don't answer, call emergency services and give
///     these coordinates.
///
/// No name (Enrique: it could raise doubts about the app's privacy, and the
/// contact already has the number saved). "Emergency services", not 112: the
/// contact may be anywhere. Two GSM-7 parts in every language but Russian once
/// gsmSafe has turned the accents into letters GSM-7 has.
library;

import '../logic/alert_cause.dart';
import 'geo_links.dart';
import 'sms_splitter.dart';

/// First line of every SOS SMS.
const String sosSmsHeader = 'SOS OKSIGENIA';

/// The sentences of the SMS in the app's language, from the ARB keys of the
/// same names, with "{time}" and "{pct}" left for the composer to fill. The UI
/// hands them to Sylvia (toMap / fromMap).
class SmsTexts {
  final String causeFall;
  final String causeInactivity;
  final String causeManual;
  final String causeLanding;
  final String causeOverdue;
  final String oldFix;
  final String noFix;
  final String whatToDo;
  final String whatToDoNoFix;
  final String testHeader;
  final String batteryLow;
  final String lastPosition;
  final String noPosition;

  const SmsTexts({
    required this.causeFall,
    required this.causeInactivity,
    required this.causeManual,
    required this.causeLanding,
    required this.causeOverdue,
    required this.oldFix,
    required this.noFix,
    required this.whatToDo,
    required this.whatToDoNoFix,
    required this.testHeader,
    required this.batteryLow,
    required this.lastPosition,
    required this.noPosition,
  });

  /// What Sylvia uses before the UI has handed it any texts.
  static const SmsTexts english = SmsTexts(
    causeFall: 'Possible fall at {time}, alarm not cancelled.',
    causeInactivity: 'No movement since {time}, alarm not cancelled.',
    causeManual: 'I pressed SOS at {time}.',
    causeLanding: 'No answer after landing at {time}.',
    causeOverdue: 'Not back: I planned to be back by {time}.',
    oldFix: 'Position from {time}, not current:',
    noFix: 'No GPS position yet: it will follow as soon as I have one.',
    whatToDo: "Call me. If I don't answer, call emergency services and give these coordinates.",
    whatToDoNoFix: "Call me. If I don't answer, call emergency services.",
    testHeader: 'TEST of Oksigenia SOS, NOT an emergency: do not call anyone. A real alert looks like this:',
    batteryLow: 'OKSIGENIA: battery at {pct}%, my phone will switch off soon and stop watching over me. Not an SOS.',
    lastPosition: 'Last position {time}:',
    noPosition: 'No GPS position.',
  );

  static const List<String> keys = [
    'smsCauseFall', 'smsCauseInactivity', 'smsCauseManual', 'smsCauseLanding', 'smsCauseOverdue',
    'smsOldFix', 'smsNoFix',
    'smsWhatToDo', 'smsWhatToDoNoFix', 'smsTestHeader', 'smsBatteryLow',
    'smsLastPosition', 'smsNoPosition',
  ];

  Map<String, String> toMap() => {
        'smsCauseFall': causeFall,
        'smsCauseInactivity': causeInactivity,
        'smsCauseManual': causeManual,
        'smsCauseLanding': causeLanding,
        'smsCauseOverdue': causeOverdue,
        'smsOldFix': oldFix,
        'smsNoFix': noFix,
        'smsWhatToDo': whatToDo,
        'smsWhatToDoNoFix': whatToDoNoFix,
        'smsTestHeader': testHeader,
        'smsBatteryLow': batteryLow,
        'smsLastPosition': lastPosition,
        'smsNoPosition': noPosition,
      };

  /// From the texts the UI handed to Sylvia; English for any that is missing.
  factory SmsTexts.fromMap(Map<String, String> m) {
    String pick(String key, String fallback) {
      final String? v = m[key];
      return (v == null || v.isEmpty) ? fallback : v;
    }

    const e = english;
    return SmsTexts(
      causeFall: pick('smsCauseFall', e.causeFall),
      causeInactivity: pick('smsCauseInactivity', e.causeInactivity),
      causeManual: pick('smsCauseManual', e.causeManual),
      causeLanding: pick('smsCauseLanding', e.causeLanding),
      causeOverdue: pick('smsCauseOverdue', e.causeOverdue),
      oldFix: pick('smsOldFix', e.oldFix),
      noFix: pick('smsNoFix', e.noFix),
      whatToDo: pick('smsWhatToDo', e.whatToDo),
      whatToDoNoFix: pick('smsWhatToDoNoFix', e.whatToDoNoFix),
      testHeader: pick('smsTestHeader', e.testHeader),
      batteryLow: pick('smsBatteryLow', e.batteryLow),
      lastPosition: pick('smsLastPosition', e.lastPosition),
      noPosition: pick('smsNoPosition', e.noPosition),
    );
  }

  String cause(AlertCause c) => switch (c) {
        AlertCause.fall => causeFall,
        AlertCause.inactivity => causeInactivity,
        AlertCause.manual => causeManual,
        AlertCause.landing => causeLanding,
        AlertCause.overdue => causeOverdue,
      };
}

/// A position for an SMS.
class SmsFix {
  final double lat;
  final double lon;
  final double accuracyM;
  final double? altitudeM;
  final DateTime at;

  /// From the last known position (or a breadcrumb), not a fix taken now.
  final bool stale;

  const SmsFix({
    required this.lat,
    required this.lon,
    required this.accuracyM,
    this.altitudeM,
    required this.at,
    this.stale = false,
  });

  /// Not the current position: stale, or older than 90 s.
  bool isOld(DateTime now) => stale || now.difference(at).inSeconds > 90;
}

/// "14:32 (UTC+1)", "09:05 (UTC-3)", "21:00 (UTC+5:30)": the contact may be in
/// another time zone, and an operator needs to know which. In the phone's own
/// zone.
String smsClock(DateTime t) => smsClockIn(t, t.timeZoneOffset);

/// [smsClock] in the zone [offset] from UTC.
String smsClockIn(DateTime t, Duration offset) {
  String two(int v) => v.toString().padLeft(2, '0');
  final DateTime wall = t.toUtc().add(offset);
  final String sign = offset.isNegative ? '-' : '+';
  final int mins = offset.inMinutes.abs();
  final String zone = mins % 60 == 0 ? '${mins ~/ 60}' : '${mins ~/ 60}:${two(mins % 60)}';
  return '${two(wall.hour)}:${two(wall.minute)} (UTC$sign$zone)';
}

/// "43.19752 N 4.85733 W +/-8 m alt 1834 m" ("±" is not GSM-7): the altitude only for a current
/// fix (an old one says where it was, not how high you are now).
String _coordinatesLine(SmsFix f, DateTime now) {
  final b = StringBuffer(readableCoordinates(f.lat, f.lon));
  if (f.accuracyM > 0) b.write(' +/-${f.accuracyM.round()} m');
  final double? alt = f.altitudeM;
  if (!f.isOld(now) && alt != null && alt != 0) b.write(' alt ${alt.round()} m');
  return b.toString();
}

/// The SOS. [eventAt]: when the fall alarm started, when the person last
/// moved (inactivity) or when SOS was pressed. [note]: the person's own
/// message, if any. [test]: the inactivity limit was the 30 s test one
/// (decision 3): a short SMS that says it is a test, so nobody calls anyone.
String composeSosSms({
  required SmsTexts t,
  required AlertCause cause,
  required DateTime eventAt,
  required DateTime now,
  String note = '',
  SmsFix? fix,
  int? batteryPct,
  bool test = false,
}) {
  if (test) {
    final b = StringBuffer('${t.testHeader}\n$sosSmsHeader\n');
    if (fix != null) {
      b.write('${readableCoordinates(fix.lat, fix.lon)}\n${mapLinks(fix.lat, fix.lon).split('\n').first}');
    } else {
      b.write(t.noFix);
    }
    return b.toString();
  }

  final lines = <String>[
    sosSmsHeader,
    t.cause(cause).replaceAll('{time}', smsClock(eventAt)),
  ];
  final String ownNote = note.trim();
  if (ownNote.isNotEmpty) lines.add(ownNote);
  if (fix != null) {
    if (fix.isOld(now)) lines.add(t.oldFix.replaceAll('{time}', smsClock(fix.at)));
    lines.add(_coordinatesLine(fix, now));
    lines.add(mapLinks(fix.lat, fix.lon));
  } else {
    lines.add(t.noFix);
  }
  final String what = fix != null ? t.whatToDo : t.whatToDoNoFix;
  lines.add(batteryPct != null ? 'Bat $batteryPct%. $what' : what);
  return lines.join('\n');
}

/// The last SMS before the battery dies: it says it is not an SOS, and where
/// the phone last was.
String composeBatterySms({
  required SmsTexts t,
  required int batteryPct,
  required DateTime now,
  SmsFix? fix,
}) {
  final String head = t.batteryLow.replaceAll('{pct}', '$batteryPct');
  if (fix == null) return '$head ${t.noPosition}';
  return '$head ${t.lastPosition.replaceAll('{time}', smsClock(fix.at))}\n'
      '${locationLines(fix.lat, fix.lon)}';
}

/// "18:00", or "01/12 18:00" when [t] is not on the day of [ref]: a plan can
/// span days. The zone is said once, in the first time of the SMS (smsClock).
String smsClockShort(DateTime t, DateTime ref) {
  String two(int v) => v.toString().padLeft(2, '0');
  final String hm = '${two(t.hour)}:${two(t.minute)}';
  final bool sameDay = t.year == ref.year && t.month == ref.month && t.day == ref.day;
  return sameDay ? hm : '${two(t.day)}/${two(t.month)} $hm';
}

/// The sentences of the exit plan's SMS (lib/logic/exit_plan.dart; wording
/// from DESIGN.md §4, Jujol, 29-11) in the app's language, with "{start}",
/// "{back}", "{deadline}", "{number}" and "{note}" left for the composers to
/// fill. Signed "OKSIGENIA:" like the all-clear.
class PlanSmsTexts {
  final String start;
  final String route;
  final String startPoint;
  final String noFix;
  final String back;
  final String late;

  const PlanSmsTexts({
    required this.start,
    required this.route,
    required this.startPoint,
    required this.noFix,
    required this.back,
    required this.late,
  });

  static const PlanSmsTexts english = PlanSmsTexts(
    start: "OKSIGENIA: I'm heading out at {start} and will be back by {back}. "
        "If you haven't heard from me by {deadline}, call {number}.",
    route: 'Route: {note}',
    startPoint: 'Starting from here:',
    noFix: 'No GPS position at the start.',
    back: "OKSIGENIA: I'm back and I'm OK.",
    late: "OKSIGENIA: running late, now back by {back}. "
        "If you haven't heard from me by {deadline}, call {number}.",
  );

  static const List<String> keys = [
    'smsPlanStart', 'smsPlanRoute', 'smsPlanStartPoint', 'smsPlanNoFix', 'smsPlanBack', 'smsPlanLate',
  ];

  Map<String, String> toMap() => {
        'smsPlanStart': start,
        'smsPlanRoute': route,
        'smsPlanStartPoint': startPoint,
        'smsPlanNoFix': noFix,
        'smsPlanBack': back,
        'smsPlanLate': late,
      };

  /// From the texts the UI handed to Sylvia; English for any that is missing.
  factory PlanSmsTexts.fromMap(Map<String, String> m) {
    String pick(String key, String fallback) {
      final String? v = m[key];
      return (v == null || v.isEmpty) ? fallback : v;
    }

    const e = english;
    return PlanSmsTexts(
      start: pick('smsPlanStart', e.start),
      route: pick('smsPlanRoute', e.route),
      startPoint: pick('smsPlanStartPoint', e.startPoint),
      noFix: pick('smsPlanNoFix', e.noFix),
      back: pick('smsPlanBack', e.back),
      late: pick('smsPlanLate', e.late),
    );
  }
}

/// The plan, as the contacts get it when the person heads out:
///
///     OKSIGENIA: I'm heading out at 14:40 (UTC+0) and will be back by 18:00.
///     If you haven't heard from me by 18:30, call 112.
///     Route: Teide by Montaña Blanca.
///     Starting from here: 28.27093 N 16.64171 W +/-8 m
///     https://maps.google.com/?q=…
///
/// [number]: the emergency number of where the plan starts (112 near a
/// border or without a position, emergency_number.dart). The zone goes with
/// the first time only, as in the SOS: the contact may be elsewhere. The
/// coordinates go with the link, as in the SOS: they are what is read out to
/// the emergency services, and a link needs data.
String composePlanStartSms({
  required PlanSmsTexts t,
  required DateTime start,
  required DateTime back,
  required DateTime deadline,
  required String number,
  required DateTime now,
  String note = '',
  SmsFix? fix,
}) {
  final lines = <String>[
    t.start
        .replaceAll('{start}', smsClock(start))
        .replaceAll('{back}', smsClockShort(back, start))
        .replaceAll('{deadline}', smsClockShort(deadline, start))
        .replaceAll('{number}', number),
  ];
  String route = note.trim();
  if (route.isNotEmpty) {
    if (!RegExp(r'[.!?]$').hasMatch(route)) route = '$route.';
    lines.add(t.route.replaceAll('{note}', route));
  }
  if (fix != null) {
    lines.add('${t.startPoint} ${_coordinatesLine(fix, now)}');
    lines.add(mapLinks(fix.lat, fix.lon).split('\n').first);
  } else {
    lines.add(t.noFix);
  }
  return lines.join('\n');
}

/// The plan as [composePlanStartSms] writes it, in at most [maxParts] SMS:
/// the route is what gets shortened, word by word, with "…" (DESIGN.md §4,
/// Jujol: "the note is the first thing to go"). When even no route would
/// not fit (Cyrillic travels as UCS-2), the route stays whole: cutting it
/// would save nothing.
String composePlanStartSmsFitting({
  required PlanSmsTexts t,
  required DateTime start,
  required DateTime back,
  required DateTime deadline,
  required String number,
  required DateTime now,
  String note = '',
  SmsFix? fix,
  int maxParts = 2,
}) {
  String build(String n) => composePlanStartSms(
      t: t, start: start, back: back, deadline: deadline, number: number, now: now, note: n, fix: fix);
  int parts(String body) => splitSmsSafely(gsmSafe(body)).length;
  final String full = build(note);
  if (parts(full) <= maxParts || parts(build('')) > maxParts) return full;
  List<String> words = note.trim().split(RegExp(r'\s+'));
  while (words.length > 1) {
    words = words.sublist(0, words.length - 1);
    final String body = build('${words.join(' ')}…');
    if (parts(body) <= maxParts) return body;
  }
  return build('');
}

/// "I'm back": the plan is over.
String composePlanBackSms(PlanSmsTexts t) => t.back;

/// "I'll be late": the new return time and deadline, whole, so the SMS says
/// everything even to a contact the first one never reached.
String composePlanLateSms({
  required PlanSmsTexts t,
  required DateTime back,
  required DateTime deadline,
  required String number,
}) =>
    t.late
        .replaceAll('{back}', smsClock(back))
        .replaceAll('{deadline}', smsClockShort(deadline, back))
        .replaceAll('{number}', number);
