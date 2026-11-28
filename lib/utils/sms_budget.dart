import 'package:oksigenia_sms/oksigenia_sms.dart';

import '../logic/alert_cause.dart';
import 'sms_splitter.dart';
import 'sos_message.dart';

export 'sos_message.dart' show sosSmsHeader;

/// The longest SOS the composer can produce with [note] in the language of
/// [t]: every cause, a current fix and an old one, worst-case coordinates and
/// accuracy. Lets the app price an SOS in SMS parts before any GPS fix
/// exists. Passed through [gsmSafe], as every SMS is before it is sent.
String worstCaseSosBody(String note, [SmsTexts t = SmsTexts.english]) {
  final DateTime now = DateTime(2026, 1, 1, 23, 59);
  final fixes = [
    SmsFix(lat: -89.999999, lon: -179.999999, accuracyM: 9999, altitudeM: -9999, at: now),
    SmsFix(lat: -89.999999, lon: -179.999999, accuracyM: 9999,
        at: now.subtract(const Duration(hours: 2)), stale: true),
  ];
  String longest = '';
  for (final cause in AlertCause.values) {
    for (final fix in fixes) {
      final String body = gsmSafe(composeSosSms(
          t: t, cause: cause, eventAt: now, now: now, note: note, fix: fix, batteryPct: 100));
      if (body.length > longest.length) longest = body;
    }
  }
  return longest;
}

/// How one SOS fits Android's per-app SMS rate limit (issue #13).
///
/// Past the limit, Android holds every further SMS part behind a system
/// "Allow / Deny" dialog with no timeout, so with nobody there to confirm, the
/// rest of the SOS never leaves the phone.
class SmsBudget {
  final int contacts;
  final int partsPerContact;
  final OksigeniaSmsRateLimit limit;

  const SmsBudget({
    required this.contacts,
    required this.partsPerContact,
    required this.limit,
  });

  /// SMS parts one SOS sends: every contact gets the whole message.
  int get needed => contacts * partsPerContact;

  /// True if the whole SOS goes out without a confirmation dialog.
  bool get ok => limit.allows(needed);
}

/// Prices an SOS for [contacts] recipients with [note], or returns null if the
/// platform can't tell (the app then assumes the SOS fits).
Future<SmsBudget?> sosSmsBudget({
  required int contacts,
  required String note,
  SmsTexts texts = SmsTexts.english,
}) async {
  try {
    final limit = await OksigeniaSms.rateLimit();
    final parts = await OksigeniaSms.partCount(worstCaseSosBody(note, texts));
    return SmsBudget(contacts: contacts, partsPerContact: parts, limit: limit);
  } catch (_) {
    return null;
  }
}
