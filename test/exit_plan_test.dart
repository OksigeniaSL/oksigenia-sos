// The exit plan (step 7; Enrique, 29-11-2026): its times, when it reminds and
// when it raises the alarm, and the SMS the contacts get, with the texts of
// every language as the ARB files have them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/logic/alert_cause.dart';
import 'package:oksigenia_sos/logic/exit_plan.dart';
import 'package:oksigenia_sos/utils/sms_splitter.dart';
import 'package:oksigenia_sos/utils/sos_message.dart';

Iterable<File> _arbs() =>
    Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'));

Map<String, PlanSmsTexts> _planTextsByLanguage() => {
      for (final f in _arbs())
        RegExp(r'app_(\w+)\.arb$').firstMatch(f.path)!.group(1)!: PlanSmsTexts.fromMap({
          for (final e in (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>).entries)
            if (e.value is String && PlanSmsTexts.keys.contains(e.key)) e.key: e.value as String,
        }),
    };

void main() {
  test('the default return time is three hours on, to the next quarter', () {
    expect(defaultPlanReturn(DateTime(2026, 11, 29, 14, 40)), DateTime(2026, 11, 29, 17, 45));
    expect(defaultPlanReturn(DateTime(2026, 11, 29, 14, 45)), DateTime(2026, 11, 29, 17, 45));
    expect(defaultPlanReturn(DateTime(2026, 11, 29, 14, 45, 10)), DateTime(2026, 11, 29, 18, 0));
    expect(defaultPlanReturn(DateTime(2026, 11, 29, 22, 50)), DateTime(2026, 11, 30, 2, 0));
  });

  test('it waits, reminds once at the return time, and alarms at the deadline', () {
    final back = DateTime(2026, 11, 29, 18, 0);
    final deadline = DateTime(2026, 11, 29, 18, 30);
    PlanStep at(int h, int m, {bool reminded = false}) =>
        planStepAt(now: DateTime(2026, 11, 29, h, m), back: back, deadline: deadline, reminded: reminded);
    expect(at(17, 59), PlanStep.wait);
    expect(at(18, 0), PlanStep.remind);
    expect(at(18, 10, reminded: true), PlanStep.wait);
    expect(at(18, 30, reminded: true), PlanStep.alarm);
    expect(at(18, 30), PlanStep.alarm, reason: 'a phone asleep through the return time still alarms');
  });

  test('"I\'ll be late" moves from the return time, or from now once it has gone by', () {
    final back = DateTime(2026, 11, 29, 17, 45);
    expect(planLateTimes(back: back, now: DateTime(2026, 11, 29, 17, 0), minutes: 30, marginMin: 30),
        (DateTime(2026, 11, 29, 18, 15), DateTime(2026, 11, 29, 18, 45)));
    // "+30 min" on the reminder, a few seconds after the return time: from it.
    expect(planLateTimes(back: back, now: DateTime(2026, 11, 29, 17, 45, 20), minutes: 30, marginMin: 30),
        (DateTime(2026, 11, 29, 18, 15), DateTime(2026, 11, 29, 18, 45)));
    // Already overdue at 18:22: from 18:25, never in the past.
    expect(planLateTimes(back: back, now: DateTime(2026, 11, 29, 18, 22), minutes: 60, marginMin: 15),
        (DateTime(2026, 11, 29, 19, 25), DateTime(2026, 11, 29, 19, 40)));
  });

  test('the overdue alarm names the plan', () {
    expect(AlertCause.parse('overdue'), AlertCause.overdue);
    expect(AlertCause.overdue.bodyKey, 'alertOverdueBody');
  });

  test('the plan SMS, in English', () {
    final start = DateTime(2026, 11, 29, 14, 40);
    final fix = SmsFix(lat: 28.27093, lon: -16.64171, accuracyM: 8, at: start);
    final String sms = composePlanStartSms(
        t: PlanSmsTexts.english,
        start: start,
        back: DateTime(2026, 11, 29, 17, 45),
        deadline: DateTime(2026, 11, 29, 18, 15),
        number: '112',
        now: start,
        note: 'Teide by Montaña Blanca',
        fix: fix);
    final lines = sms.split('\n');
    expect(lines[0], startsWith("OKSIGENIA: I'm heading out at ${smsClock(start)} and will be back by 17:45."));
    expect(lines[0], endsWith("If you haven't heard from me by 18:15, call 112."));
    expect(lines[1], 'Route: Teide by Montaña Blanca.');
    expect(lines[2], startsWith('Starting from here: 28.27093 N 16.64171 W +/-8 m'));
    expect(lines[3], startsWith('https://'));
    expect(lines.length, 4, reason: 'one link, not two: the plan is not an SOS');
  });

  test('without a position or a route the plan still says the times', () {
    final start = DateTime(2026, 11, 29, 14, 40);
    final String sms = composePlanStartSms(
        t: PlanSmsTexts.english,
        start: start,
        back: DateTime(2026, 11, 30, 11, 0),
        deadline: DateTime(2026, 11, 30, 12, 0),
        number: '911',
        now: start);
    expect(sms, contains('back by 30/11 11:00'), reason: 'a plan over the night says the day');
    expect(sms, contains('by 30/11 12:00, call 911.'));
    expect(sms.split('\n').last, 'No GPS position at the start.');
  });

  test('late and back', () {
    final back = DateTime(2026, 11, 29, 18, 45);
    expect(
        composePlanLateSms(
            t: PlanSmsTexts.english, back: back, deadline: DateTime(2026, 11, 29, 19, 15), number: '112'),
        "OKSIGENIA: running late, now back by ${smsClock(back)}. "
        "If you haven't heard from me by 19:15, call 112.");
    expect(composePlanBackSms(PlanSmsTexts.english), "OKSIGENIA: I'm back and I'm OK.");
  });

  test('the texts travel to Sylvia and back', () {
    expect(PlanSmsTexts.fromMap(PlanSmsTexts.english.toMap()).toMap(), PlanSmsTexts.english.toMap());
    expect(PlanSmsTexts.fromMap(const {}).late, PlanSmsTexts.english.late);
  });

  test('every language has the plan texts, with their placeholders', () {
    for (final f in _arbs()) {
      final arb = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final k in [...PlanSmsTexts.keys, 'smsCauseOverdue', 'alertOverdueBody', 'alarmWhatOverdue']) {
        expect(arb[k] is String && (arb[k] as String).isNotEmpty, isTrue, reason: '$k in ${f.path}');
      }
      for (final ph in ['{start}', '{back}', '{deadline}', '{number}']) {
        expect(arb['smsPlanStart'], contains(ph), reason: '$ph in smsPlanStart of ${f.path}');
      }
      for (final ph in ['{back}', '{deadline}', '{number}']) {
        expect(arb['smsPlanLate'], contains(ph), reason: '$ph in smsPlanLate of ${f.path}');
      }
    }
  });

  test('the plan fits in two SMS: a long route is shortened, not the times', () {
    final start = DateTime(2026, 11, 29, 14, 40);
    final fix = SmsFix(lat: -33.45123, lon: -70.66789, accuracyM: 12, at: start);
    // 60 characters, as the field allows.
    const String route = 'Teide por Montaña Blanca y Pico Viejo, vuelta por Chafarí';
    _planTextsByLanguage().forEach((lang, t) {
      final String body = gsmSafe(composePlanStartSmsFitting(
          t: t,
          start: start,
          back: DateTime(2026, 11, 30, 17, 45),
          deadline: DateTime(2026, 11, 30, 19, 45),
          number: '10177',
          now: start,
          note: route,
          fix: fix));
      final int parts = splitSmsSafely(body).length;
      // Russian travels as UCS-2 (66 characters a part): it cannot fit in
      // two, so its route stays whole.
      expect(parts, lessThanOrEqualTo(lang == 'ru' ? 6 : 2), reason: '$lang: $parts parts\n$body');
      if (lang != 'ru') expect(body, contains('Teide'), reason: '$lang: the route went whole');
    });
  });
}
