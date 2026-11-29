// Why an alarm started: the one list for the service (Sylvia) and the UI.
//
// The name travels between the two isolates (startAlarm, onAlarmTriggered) and
// sits in prefs (PreferencesService.keyAlarmCause) so a respawn knows what it
// is resuming. Each cause carries the ARB keys of its texts: Sylvia reads them
// from the texts the UI handed it, the UI from AppLocalizations
// (alert_cause_texts.dart), and test/alert_cause_test.dart checks every
// language has them. A new cause is added here, with its texts in the 11 ARB
// files, and both sides name it the same way.
//
// No Flutter imports: Sylvia's isolate uses it too.

enum AlertCause {
  /// An SOS the person started (the button, the widget, a TalkBack action).
  manual(titleKey: null, bodyKey: null, fallbackTitle: 'SOS'),

  /// An impact and no sustained movement after it (Smart Sentinel).
  fall(
      titleKey: 'alertFallDetected',
      bodyKey: 'alertFallBody',
      fallbackTitle: 'IMPACT DETECTED!'),

  /// No movement for the whole inactivity limit.
  inactivity(
      titleKey: 'alertInactivityDetected',
      bodyKey: 'alertInactivityBody',
      fallbackTitle: 'INACTIVITY DETECTED!'),

  /// Paragliding: no answer to "Did you land safely?" (issue #14).
  landing(
      titleKey: 'landingQuestion',
      bodyKey: 'alertLandingBody',
      fallbackTitle: 'Did you land safely?'),

  /// The exit plan's deadline came and nobody said "I'm back" (step 7).
  overdue(
      titleKey: 'alarmQuestion',
      bodyKey: 'alertOverdueBody',
      fallbackTitle: 'Are you OK?');

  const AlertCause({
    required this.titleKey,
    required this.bodyKey,
    required this.fallbackTitle,
  });

  /// ARB key of the alarm title ("IMPACT DETECTED!"); null: the alarm is just
  /// "SOS".
  final String? titleKey;

  /// ARB key of the line under the title on the alarm screen.
  final String? bodyKey;

  /// What Sylvia shows when it has no texts yet (first start, in English).
  final String fallbackTitle;

  /// From what travels between the isolates and sits in prefs: the enum name.
  /// Anything else (missing, or a value from an older version) counts as a
  /// fall, the default it always had.
  static AlertCause parse(Object? raw) =>
      AlertCause.values.where((c) => c.name == raw).firstOrNull ?? AlertCause.fall;
}
