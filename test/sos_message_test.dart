// What the contact receives (decision 4, 28-11-2026): the SOS, the test SMS
// and the last one before the battery dies, with the texts of every language
// as the ARB files have them. The format, and that it stays in two SMS.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/logic/alert_cause.dart';
import 'package:oksigenia_sos/utils/geo_links.dart';
import 'package:oksigenia_sos/utils/sms_budget.dart';
import 'package:oksigenia_sos/utils/sms_splitter.dart';
import 'package:oksigenia_sos/utils/sos_message.dart';

// GSM 03.38 default alphabet and extension table, as Android's GsmAlphabet.
const String _gsmDefault =
    '@£\$¥èéùìòÇ\nØø\rÅåΔ_ΦΓΛΩΠΨΣΘΞÆæßÉ !"#¤%&\'()*+,-./0123456789:;<=>?'
    '¡ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÑÜ§¿abcdefghijklmnopqrstuvwxyzäöñüà';
const String _gsmExt = '^{}\\[~]|€';
bool _isGsm7(String s) => s.split('').every((c) => _gsmDefault.contains(c) || _gsmExt.contains(c));

/// SMS segments a GSM-7 body takes once concatenated (153 septets each).
int _segments(String body) {
  final int septets = gsmSeptets(body);
  return septets <= 160 ? 1 : (septets / 153).ceil();
}

Map<String, SmsTexts> _textsByLanguage() => {
      for (final f in Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb')))
        RegExp(r'app_(\w+)\.arb$').firstMatch(f.path)!.group(1)!: SmsTexts.fromMap({
          for (final e in (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>).entries)
            if (e.value is String && SmsTexts.keys.contains(e.key)) e.key: e.value as String,
        }),
    };

final DateTime _at = DateTime.utc(2026, 11, 28, 14, 32);
final SmsFix _fresh =
    SmsFix(lat: 43.197521, lon: -4.857333, accuracyM: 8, altitudeM: 1834, at: _at);

void main() {
  final texts = _textsByLanguage();

  test('every language has every SMS text', () {
    expect(texts.length, 11);
    for (final f in Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'))) {
      final arb = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final k in SmsTexts.keys) {
        expect(arb[k] is String && (arb[k] as String).isNotEmpty, isTrue, reason: '$k in ${f.path}');
      }
    }
  });

  test('the Spanish SOS of a fall, as the contact reads it', () {
    final body = composeSosSms(
        t: texts['es']!, cause: AlertCause.fall, eventAt: _at, now: _at, fix: _fresh, batteryPct: 63);
    expect(body, 'SOS OKSIGENIA\n'
        'Posible caída a las 14:32 (UTC+0), alarma no cancelada.\n'
        '43.19752 N 4.85733 W +/-8 m alt 1834 m\n'
        'https://maps.google.com/?q=43.19752,-4.85733\n'
        'https://osm.org/?mlat=43.19752&mlon=-4.85733&zoom=15\n'
        'Bat 63%. Llámame. Si no contesto, llama a emergencias y da estas coordenadas.');
    expect(body, isNot(contains('geo:')));
  });

  test('inactivity counts from the last movement; an own note goes under the cause', () {
    final body = composeSosSms(
        t: texts['es']!,
        cause: AlertCause.inactivity,
        eventAt: _at.subtract(const Duration(hours: 1)),
        now: _at,
        note: 'Diabético. Ruta Norte.',
        fix: _fresh,
        batteryPct: 63);
    final lines = body.split('\n');
    expect(lines[1], 'Sin moverme desde las 13:32 (UTC+0), alarma no cancelada.');
    expect(lines[2], 'Diabético. Ruta Norte.');
  });

  test('an old fix says when it is from and drops the altitude', () {
    final old = SmsFix(lat: 43.197521, lon: -4.857333, accuracyM: 8, altitudeM: 1834,
        at: _at.subtract(const Duration(minutes: 12)), stale: true);
    final body = composeSosSms(
        t: texts['en']!, cause: AlertCause.fall, eventAt: _at, now: _at, fix: old, batteryPct: 63);
    expect(body, contains('Position from 14:20 (UTC+0), not current:\n43.19752 N 4.85733 W +/-8 m\n'));
    expect(body, isNot(contains('alt 1834')));
  });

  test('without a fix it promises one and does not mention coordinates', () {
    final body = composeSosSms(
        t: texts['en']!, cause: AlertCause.manual, eventAt: _at, now: _at, batteryPct: 63);
    expect(body, 'SOS OKSIGENIA\nI pressed SOS at 14:32 (UTC+0).\n'
        'No GPS position yet: it will follow as soon as I have one.\n'
        "Bat 63%. Call me. If I don't answer, call emergency services.");
  });

  test('a test SMS says so first and stays short', () {
    for (final entry in texts.entries) {
      final body = gsmSafe(composeSosSms(
          t: entry.value, cause: AlertCause.inactivity, eventAt: _at, now: _at, fix: _fresh, test: true));
      expect(body.startsWith(gsmSafe(entry.value.testHeader)), isTrue, reason: entry.key);
      expect(body, isNot(contains('osm.org')), reason: entry.key);
      if (entry.key != 'ru') expect(_segments(body), lessThanOrEqualTo(2), reason: '${entry.key}: $body');
    }
  });

  test('a current-fix SOS is two SMS in every language but Russian, and GSM-7', () {
    for (final entry in texts.entries) {
      if (entry.key == 'ru') continue;
      for (final cause in AlertCause.values) {
        final body = gsmSafe(composeSosSms(
            t: entry.value, cause: cause, eventAt: _at, now: _at, fix: _fresh, batteryPct: 100));
        expect(_isGsm7(body), isTrue, reason: '${entry.key} ${cause.name}: $body');
        expect(_segments(body), lessThanOrEqualTo(2), reason: '${entry.key} ${cause.name}: ${gsmSeptets(body)} septets');
      }
    }
  });

  test('the battery SMS says it is not an SOS and where the phone was', () {
    final body = composeBatterySms(t: texts['es']!, batteryPct: 8, now: _at, fix: _fresh);
    expect(body, startsWith('OKSIGENIA: batería al 8%'));
    expect(body, contains('No es un SOS. Última posición 14:32 (UTC+0):\n43.19752 N'));
    expect(composeBatterySms(t: texts['es']!, batteryPct: 8, now: _at), endsWith('Sin posición GPS.'));
    for (final entry in texts.entries) {
      if (entry.key == 'ru') continue;
      final b = gsmSafe(composeBatterySms(t: entry.value, batteryPct: 8, now: _at, fix: _fresh));
      expect(_segments(b), lessThanOrEqualTo(2), reason: entry.key);
    }
  });

  test('the SMS for a new contact is two GSM-7 SMS in every language but Russian', () {
    for (final f in Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'))) {
      if (f.path.endsWith('app_ru.arb')) continue;
      final arb = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final body = gsmSafe(arb['smsWelcome'] as String);
      expect(_isGsm7(body), isTrue, reason: '${f.path}: $body');
      expect(_segments(body), lessThanOrEqualTo(2), reason: '${f.path}: ${gsmSeptets(body)} septets');
    }
  });

  test('the all-clear after I am safe is one GSM-7 SMS in every language but Russian', () {
    for (final f in Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'))) {
      if (f.path.endsWith('app_ru.arb')) continue;
      final arb = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final body = gsmSafe((arb['smsAllClear'] as String).replaceAll('{time}', '14:32 (UTC+5:30)'));
      expect(_isGsm7(body), isTrue, reason: '${f.path}: $body');
      expect(gsmSeptets(body), lessThanOrEqualTo(160), reason: '${f.path}: ${gsmSeptets(body)} septets');
    }
  });

  test('the clock says its time zone, also half hours and negative ones', () {
    expect(smsClock(_at), '14:32 (UTC+0)');
    expect(smsClockIn(_at, const Duration(hours: 5, minutes: 30)), '20:02 (UTC+5:30)');
    expect(smsClockIn(_at, const Duration(hours: -3)), '11:32 (UTC-3)');
  });

  test('readable coordinates and links, south and west too', () {
    expect(readableCoordinates(-33.5, -70.25), '33.50000 S 70.25000 W');
    expect(mapLinks(-33.5, -70.25),
        'https://maps.google.com/?q=-33.50000,-70.25000\n'
        'https://osm.org/?mlat=-33.50000&mlon=-70.25000&zoom=15');
  });

  test('accents become letters GSM-7 has, and GSM-7 ones stay', () {
    expect(gsmSafe('Llámame, posición, llegará'), 'Llamame, posicion, llegara');
    expect(gsmSafe('Zadzwoń, współrzędne'), 'Zadzwon, wspolrzedne');
    expect(gsmSafe('não, já, coordonnées, être, ça'), 'nao, ja, coordonnées, etre, ca');
    expect(gsmSafe('é è à ì ò ù ä ö ü ñ É Ñ Ç'), 'é è à ì ò ù ä ö ü ñ É Ñ Ç');
    expect(gsmSafe('Позвони'), 'Позвони');
  });

  test('the budget prices the longest SOS a language can produce', () {
    for (final entry in texts.entries) {
      final worst = worstCaseSosBody('', entry.value);
      expect(worst, startsWith(sosSmsHeader), reason: entry.key);
      if (entry.key != 'ru') expect(_isGsm7(worst), isTrue, reason: entry.key);
    }
  });
}
