// The texts of each alarm cause for the UI, from AppLocalizations. The keys are
// in AlertCause (alert_cause.dart); test/alert_cause_test.dart checks these
// getters return the texts of those keys, so the two cannot drift apart.
import '../l10n/app_localizations.dart';
import 'alert_cause.dart';

/// Alarm title for [cause], or null when the alarm is just "SOS".
String? alertTitle(AppLocalizations l, AlertCause cause) => switch (cause) {
      AlertCause.fall => l.alertFallDetected,
      AlertCause.inactivity => l.alertInactivityDetected,
      AlertCause.landing => l.landingQuestion,
      AlertCause.overdue => l.alarmQuestion,
      AlertCause.manual => null,
    };

/// The line under the title on the alarm screen, or null.
String? alertBody(AppLocalizations l, AlertCause cause) => switch (cause) {
      AlertCause.fall => l.alertFallBody,
      AlertCause.inactivity => l.alertInactivityBody,
      AlertCause.landing => l.alertLandingBody,
      AlertCause.overdue => l.alertOverdueBody,
      AlertCause.manual => null,
    };
