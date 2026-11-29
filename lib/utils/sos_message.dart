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
    'smsCauseFall', 'smsCauseInactivity', 'smsCauseManual', 'smsCauseLanding', 'smsOldFix', 'smsNoFix',
    'smsWhatToDo', 'smsWhatToDoNoFix', 'smsTestHeader', 'smsBatteryLow',
    'smsLastPosition', 'smsNoPosition',
  ];

  Map<String, String> toMap() => {
        'smsCauseFall': causeFall,
        'smsCauseInactivity': causeInactivity,
        'smsCauseManual': causeManual,
        'smsCauseLanding': causeLanding,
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
