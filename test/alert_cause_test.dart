// The alarm causes: one list (lib/logic/alert_cause.dart) for the service and
// the UI. Sylvia names an alarm through the ARB keys each cause carries; the UI
// through AppLocalizations getters (lib/logic/alert_cause_texts.dart). These
// tests keep the two the same, in every language, and check that a cause
// survives the trip between isolates and through prefs.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import 'package:oksigenia_sos/logic/alert_cause.dart';
import 'package:oksigenia_sos/logic/alert_cause_texts.dart';

void main() {
  final arbs = <String, Map<String, dynamic>>{
    for (final f in Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb')))
      RegExp(r'app_(\w+)\.arb$').firstMatch(f.path)!.group(1)!:
          jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
  };

  test('there are 11 languages', () => expect(arbs.length, 11));

  test('every cause has its texts in every language', () {
    for (final cause in AlertCause.values) {
      for (final key in [cause.titleKey, cause.bodyKey].whereType<String>()) {
        for (final entry in arbs.entries) {
          final Object? text = entry.value[key];
          expect(text is String && text.isNotEmpty, isTrue,
              reason: '$key missing in app_${entry.key}.arb');
        }
      }
    }
  });

  test('the UI shows the texts of the keys Sylvia uses', () {
    for (final entry in arbs.entries) {
      final AppLocalizations l = lookupAppLocalizations(Locale(entry.key));
      for (final cause in AlertCause.values) {
        expect(alertTitle(l, cause), cause.titleKey == null ? isNull : entry.value[cause.titleKey],
            reason: '${cause.name} title, ${entry.key}');
        expect(alertBody(l, cause), cause.bodyKey == null ? isNull : entry.value[cause.bodyKey],
            reason: '${cause.name} body, ${entry.key}');
      }
    }
  });

  test('a cause survives the trip by name; anything else is a fall', () {
    for (final cause in AlertCause.values) {
      expect(AlertCause.parse(cause.name), cause);
    }
    expect(AlertCause.parse(null), AlertCause.fall);
    expect(AlertCause.parse(''), AlertCause.fall);
    expect(AlertCause.parse('dyingGasp'), AlertCause.fall);
  });
}
