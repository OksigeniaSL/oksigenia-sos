// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Geschützt';

  @override
  String get statusConnecting => 'Verbinde Satelliten...';

  @override
  String get statusLocationFixed => 'STANDORT FIXIERT';

  @override
  String get statusSent => 'Alarm erfolgreich gesendet.';

  @override
  String get alarmSendingNow => 'Alarm wird gesendet…';

  @override
  String get alarmSendFailed => 'SOS NICHT GESENDET';

  @override
  String get btnRetry => 'Erneut versuchen';

  @override
  String get statusSendFailed => '⚠️ SOS NICHT GESENDET';

  @override
  String get statusSendFailedBody =>
      'Es konnte keine SMS gesendet werden. Prüfen Sie Empfang und Kontakte und versuchen Sie es dann erneut.';

  @override
  String get statusSendRetrying =>
      'Noch nicht alle Kontakte haben es erhalten (kein Netz?). Wird automatisch erneut versucht.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Geht in $time weiter';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVE-TRACKING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ ALLES OK — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alarm an $sent von $total Kontakten gesendet';
  }

  @override
  String get sentBeaconInfo =>
      'Wenn du dich mehr als 300 m bewegst, wird dein neuer Standort an deine Kontakte gesendet.';

  @override
  String get sentStopExplain =>
      'Die Taste unten stoppt die Standort-Updates und die ausstehenden Sendeversuche. Drücke sie erst, wenn du in Sicherheit bist.';

  @override
  String get btnSafeStop => 'ICH BIN IN SICHERHEIT — STOPPEN';

  @override
  String statusError(Object error) {
    return 'FEHLER: $error';
  }

  @override
  String get menuWeb => 'Offizielle Webseite';

  @override
  String get menuSupport => 'Support';

  @override
  String get menuLanguages => 'Sprache';

  @override
  String get menuSettings => 'Einstellungen';

  @override
  String get menuPrivacy => 'Datenschutz';

  @override
  String get menuDonate => 'Spenden';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *OKSIGENIA ALARM* 🆘\n\nBrauche Hilfe.\n📍 Standort: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'SOS Konfiguration';

  @override
  String get settingsLabel => 'Notrufnummer';

  @override
  String get settingsHint => 'Bsp: +49 170 0000000';

  @override
  String get settingsSave => 'SPEICHERN';

  @override
  String get settingsSavedMsg => 'Kontakt gespeichert';

  @override
  String get errorNoContact => '⚠️ Kontakt konfigurieren!';

  @override
  String get autoModeLabel => 'Sturzerkennung';

  @override
  String get autoModeDescription => 'Überwacht Stürze.';

  @override
  String get inactivityModeLabel => 'Inaktivitätsmonitor';

  @override
  String get inactivityModeDescription => 'Alarm bei Ruhe.';

  @override
  String get alertFallDetected => 'STURZ ERKANNT!';

  @override
  String get alertFallBody => 'Sturz erkannt. Alles okay?';

  @override
  String get alertInactivityDetected => 'INAKTIVITÄT!';

  @override
  String get alertInactivityBody => 'Keine Bewegung. Alles okay?';

  @override
  String get btnImOkay => 'MIR GEHT ES GUT';

  @override
  String get disclaimerTitle => '⚠️ RECHTLICHER HINWEIS & DATENSCHUTZ';

  @override
  String get disclaimerText =>
      'Oksigenia SOS ist ein unterstützendes Tool und kein Ersatz für professionelle Rettungsdienste. Der Betrieb hängt von externen Faktoren ab: Batterie, GPS-Signal und Mobilfunkabdeckung.\n\nDurch die Aktivierung dieser App akzeptieren Sie, dass die Software \'wie besehen\' bereitgestellt wird, und stellen die Entwickler von der rechtlichen Haftung für technische Fehler frei. Sie sind für Ihre eigene Sicherheit verantwortlich.\n\nSMS-Servicekosten: Alle Verbindungskosten liegen in der Verantwortung des Nutzers gemäß den Tarifen seines Mobilfunkanbieters. Oksigenia übernimmt keine Kosten und erhebt keine Gebühren für diese Nachrichten.';

  @override
  String get btnAccept => 'AKZEPTIEREN';

  @override
  String get btnDecline => 'BEENDEN';

  @override
  String get privacyTitle => 'Nutzungsbedingungen & Datenschutz';

  @override
  String get privacyPolicyContent =>
      'DATENSCHUTZRICHTLINIE & BEDINGUNGEN\n\n1. KEINE DATENSAMMLUNG\nOksigenia SOS arbeitet lokal. Wir laden keine Daten in die Cloud hoch und verkaufen Ihre Informationen nicht.\n\n2. BERECHTIGUNGEN\n- Standort: Für Koordinaten im Alarmfall.\n- SMS: Ausschließlich zum Senden der Notrufnachricht.\n\n3. HAFTUNGSBESCHRÄNKUNG\nDie App wird \'wie besehen\' bereitgestellt. Wir haften nicht für Netzabdeckungs- oder Hardwarefehler.';

  @override
  String get advSettingsTitle => 'Erweiterte Funktionen';

  @override
  String get advSettingsSubtitle => 'GPS-Tracking...';

  @override
  String get dialogCommunityTitle => '💎 Oksigenia Community';

  @override
  String get dialogCommunityBody => 'COMMUNITY-Version (Gratis).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody => 'PRO abonnieren.';

  @override
  String get btnDonate => 'Kaffee spendieren ☕';

  @override
  String get btnSubscribe => 'Abonnieren';

  @override
  String get btnClose => 'Schließen';

  @override
  String get permSmsTitle => 'GEFAHR! SMS blockiert';

  @override
  String get permSmsBody => 'Die App kann keine Alarme senden.';

  @override
  String get permSmsButton => 'SMS aktivieren';

  @override
  String get restrictedSettingsTitle => 'Einstellungen';

  @override
  String get restrictedSettingsBody =>
      'Android hat die Berechtigung eingeschränkt.';

  @override
  String get contactsTitle => 'Notfallkontakte';

  @override
  String get contactsSubtitle => 'Hauptkontakt erhält GPS.';

  @override
  String get contactsAddHint => 'Nummer hinzufügen';

  @override
  String get contactsEmpty => '⚠️ Keine Kontakte.';

  @override
  String get messageTitle => 'Eigene Nachricht';

  @override
  String get messageSubtitle => 'Vor Koordinaten gesendet.';

  @override
  String get messageHint => 'Z.B.: Diabetiker...';

  @override
  String get trackingTitle => 'GPS-Tracking';

  @override
  String get trackingSubtitle => 'Sendet Position.';

  @override
  String get trackOff => '❌ Deaktiviert';

  @override
  String get track30 => '⏱️ 30 Min.';

  @override
  String get track60 => '⏱️ 1 Std.';

  @override
  String get track120 => '⏱️ 2 Std.';

  @override
  String get inactivityTimeTitle => 'Zeit vor Alarm';

  @override
  String get inactivityTimeSubtitle => 'Zeit ohne Bewegung?';

  @override
  String get ina30s => '🧪 30 Sek.';

  @override
  String get ina1h => '⏱️ 1 Std.';

  @override
  String get ina2h => '⏱️ 2 Std.';

  @override
  String get testModeWarning => 'TESTMODUS: 30s.';

  @override
  String get toastHoldToSOS => 'Gedrückt halten';

  @override
  String get donateDialogTitle => '💎 Unterstützung';

  @override
  String get donateDialogBody => 'Kaffee spendieren.';

  @override
  String get donateBtn => 'PayPal';

  @override
  String get donateClose => 'SCHLIESSEN';

  @override
  String get alertSendingIn => 'Warnung wird gesendet...';

  @override
  String get alertCancel => 'ABBRECHEN';

  @override
  String get warningKeepAlive =>
      'Lassen Sie die App im Hintergrund geöffnet. Wenn Sie sie aus den zuletzt verwendeten Apps wegwischen, kann der Schutz aufhören.';

  @override
  String get aboutTitle => 'Über';

  @override
  String get menuShareLog => 'Protokoll teilen';

  @override
  String get menuShareLogSubtitle =>
      'Um einen Fehler zu melden. Telefonnummern verborgen, Positionen auf etwa 100 m gerundet.';

  @override
  String get shareLogEmpty => 'Noch kein Protokoll vorhanden.';

  @override
  String get shadowModeTitle => 'Aufzeichnungsmodus (Beta)';

  @override
  String get shadowModeBody =>
      'Notiert Stöße über 4 G und wie sie enden, mit den Sensordaten, um die Sturzerkennung abzustimmen. Klingelt nie und ändert den Alarm nicht. Braucht etwas mehr Akku und bis zu 25 MB. Wird mit „Protokoll teilen“ gesendet. Beim Gleitschirmfliegen notiert er den Flug: Start, Landung und ob er nachgefragt hätte (Inaktivitätsmonitor einschalten).';

  @override
  String get homeAlertDndSilent =>
      '„Bitte nicht stören“ schaltet alles stumm: Der Alarm wird nicht klingeln. Zum Ändern tippen.';

  @override
  String get dndDialogTitle => 'Der Alarm kann nicht klingeln';

  @override
  String get dndDialogBody =>
      '„Bitte nicht stören“ ist auf völliger Ruhe (oder in einem Modus, der keine Alarme durchlässt). Android schaltet dann jeden Alarm, die Vibration und den Bildschirm stumm. Die SOS-SMS wird nach dem Countdown trotzdem gesendet, und die Taschenlampe blinkt während des Alarms. Lassen Sie Alarme in den Einstellungen von „Bitte nicht stören“ durch.';

  @override
  String get dndOpenSettings => 'Einstellungen für „Bitte nicht stören“';

  @override
  String get dndAllowAccess => 'Alarm durchlassen';

  @override
  String get dndAccessExplain =>
      'Auf dieser Android-Version kann die App „Bitte nicht stören“ umgehen, solange ihr Alarm klingelt, wenn Sie ihr Zugriff auf „Bitte nicht stören“ geben.';

  @override
  String get backstopTitle => 'Oksigenia SOS überwacht nicht mehr';

  @override
  String get backstopBody =>
      'Android hat die App geschlossen. Öffnen Sie sie, um wieder geschützt zu sein.';

  @override
  String get keepAliveTitle => 'Verhindern, dass Android sie schließt';

  @override
  String get keepAliveIntro =>
      'Manche Handys schließen Apps im Hintergrund, auch wenn der Akku nicht eingeschränkt ist, und der Schutz endet ohne Warnung.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Einstellungen › Akku › Einschränkungen der Hintergrundnutzung › „Nie in den Standby versetzte Apps“ und Oksigenia SOS hinzufügen. Im App-Akku „Uneingeschränkt“.';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi und POCO: „Autostart“ aktivieren, den Energiesparmodus der App auf „Keine Einschränkungen“ stellen und sie mit dem Schloss in den letzten Apps sperren.';

  @override
  String get keepAliveHuawei =>
      'Huawei und Honor: unter „App-Start“ manuell verwalten, alle drei Schalter an, und sie mit dem Schloss in den letzten Apps sperren.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme und OnePlus: Autostart und Hintergrundaktivität erlauben und den Akku nicht optimieren. Nach jedem Update erneut prüfen.';

  @override
  String get keepAliveOther =>
      'Im App-Akku „Uneingeschränkt“. Wenn Sie den extremen Energiesparmodus nutzen, fügen Sie sie zu den wichtigen Apps hinzu.';

  @override
  String get keepAliveOpenSettings => 'Einstellungen öffnen';

  @override
  String get keepAliveUnusedOff =>
      'Android kann sie pausieren und ihr die Berechtigungen entziehen, wenn Sie sie monatelang nicht öffnen.';

  @override
  String get keepAliveUnusedOk =>
      'Android pausiert sie nicht, auch wenn Sie sie nicht öffnen.';

  @override
  String get keepAliveUnusedFix => 'Verhindern';

  @override
  String get homeAlertUnusedPause =>
      'Android kann Oksigenia pausieren, wenn Sie sie monatelang nicht öffnen. Zum Verhindern tippen.';

  @override
  String homeStatusProtected(String modes) {
    return 'Geschützt · $modes';
  }

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'Kein Sensor';

  @override
  String get gpsSearching => 'Suche…';

  @override
  String get gpsNoPermission => 'Keine Erlaubnis';

  @override
  String smsCauseFall(String time) {
    return 'Möglicher Sturz um $time, Alarm nicht abgebrochen.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Keine Bewegung seit $time, Alarm nicht abgebrochen.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Ich habe um $time SOS gedrückt.';
  }

  @override
  String smsOldFix(String time) {
    return 'Position von $time, nicht aktuell:';
  }

  @override
  String get smsNoFix =>
      'Noch keine GPS-Position: Sie folgt, sobald ich eine habe.';

  @override
  String get smsWhatToDo =>
      'Ruf mich an. Wenn ich nicht antworte, ruf den Notruf und nenne diese Koordinaten.';

  @override
  String get smsWhatToDoNoFix =>
      'Ruf mich an. Wenn ich nicht antworte, ruf den Notruf.';

  @override
  String get smsTestHeader =>
      'TEST von Oksigenia SOS, KEIN Notfall: ruf niemanden an. Ein echter Alarm sieht so aus:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: Akku bei $pct%, mein Handy geht bald aus und überwacht mich dann nicht mehr. Kein SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Letzte Position $time:';
  }

  @override
  String get smsNoPosition => 'Keine GPS-Position.';

  @override
  String get sentYourPosition => 'Ihre Position';

  @override
  String sentPositionFrom(String time) {
    return 'Ihre Position um $time';
  }

  @override
  String get sentCoordinatesCopied => 'Koordinaten kopiert';

  @override
  String get sentCall112 => '112 anrufen';

  @override
  String get welcomeDialogTitle => 'Ihren Kontakt informieren';

  @override
  String welcomeDialogBody(String number) {
    return '$number eine SMS schicken, die erklärt, was bei einem Alarm ankommt und was zu tun ist?';
  }

  @override
  String get welcomeSend => 'Senden';

  @override
  String get welcomeLater => 'Jetzt nicht';

  @override
  String get welcomeSent => 'Nachricht gesendet';

  @override
  String get welcomeFailed => 'Die Nachricht konnte nicht gesendet werden';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: Ich habe dich als Notfallkontakt eingetragen. Wenn ich stürze und mich nicht bewege oder SOS drücke, bekommst du eine SMS, die mit SOS OKSIGENIA beginnt, mit meiner Position. Ruf mich dann an; wenn ich nicht antworte, ruf den Notruf und nenne die Koordinaten. Du musst nicht antworten.';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDisclaimer => 'Rechtliche Hinweise';

  @override
  String get aboutPrivacy => 'Datenschutzerklärung';

  @override
  String get aboutSourceCode => 'Quellcode (GitHub)';

  @override
  String get aboutLicenses => 'Softwarelizenzen';

  @override
  String get aboutDevelopedBy => 'Entwickelt mit ❤️ von Oksigenia';

  @override
  String get dialogClose => 'Schließen';

  @override
  String get permSmsText =>
      'SMS-Berechtigung fehlt. App kann keine Warnung senden.';

  @override
  String get phoneLabel => 'Telefon (z.B. +49...)';

  @override
  String get btnAdd => 'HINZUFÜGEN';

  @override
  String get noContacts => 'Keine Kontakte konfiguriert.';

  @override
  String get inactivityTitle => 'Inaktivitätszeit';

  @override
  String get invalidNumberWarning => 'Ungültige oder zu kurze Nummer';

  @override
  String get contactMain => 'Hauptkontakt — erhält auch das Live-Tracking';

  @override
  String get inactivitySubtitle => 'Zeit ohne Bewegung vor dem Notruf.';

  @override
  String get dialogPermissionTitle => 'Berechtigungen aktivieren';

  @override
  String get dialogPermissionStep1 =>
      '1. Tippen Sie unten auf \'EINSTELLUNGEN\'.';

  @override
  String get dialogPermissionStep2 =>
      '2. Tippen Sie im neuen Bildschirm oben rechts auf die 3 Punkte (⠇).';

  @override
  String get dialogPermissionStep3 =>
      '3. Wählen Sie \'Eingeschränkte Einstellungen zulassen\' (falls sichtbar).';

  @override
  String get dialogPermissionStep4 => '4. Kehren Sie zu dieser App zurück.';

  @override
  String get btnGoToSettings => 'ZU DEN EINSTELLUNGEN';

  @override
  String get timerLabel => 'Timer';

  @override
  String get timerSeconds => 'Sek';

  @override
  String get permSmsOk => 'SMS-Erlaubnis aktiv';

  @override
  String get permSensorsOk => 'Sensoren aktiv';

  @override
  String get permNotifOk => 'Benachrichtigungen aktiv';

  @override
  String get permSmsMissing => 'SMS-Erlaubnis fehlt';

  @override
  String get permSensorsMissing => 'Sensoren fehlen';

  @override
  String get permNotifMissing => 'Benachrichtigungen fehlen';

  @override
  String get permOverlayMissing => 'Überlagerung fehlt';

  @override
  String get permDialogTitle => 'Erlaubnis erforderlich';

  @override
  String get permSmsHelpTitle => 'SMS Hilfe';

  @override
  String get permGoSettings => 'Zu den Einstellungen';

  @override
  String get gpsHelpTitle => 'Über das GPS';

  @override
  String get gpsHelpBody =>
      'Die Genauigkeit hängt vom physischen Chip Ihres Handys und der direkten Sicht zum Himmel ab.\n\nIn Innenräumen, Garagen oder Tunneln wird das Satellitensignal blockiert und der Standort kann ungenau oder gar nicht verfügbar sein.\n\nOksigenia wird immer versuchen, die bestmögliche Position zu triangulieren.';

  @override
  String get holdToCancel => 'Gedrückt halten zum Abbrechen';

  @override
  String get statusMonitorStopped => 'Überwachung gestoppt.';

  @override
  String get statusScreenSleep => 'Bildschirm schaltet ab...';

  @override
  String get btnRestartSystem => 'SYSTEM NEUSTARTEN';

  @override
  String get smsDyingGasp => 'AKKU <5%. System schaltet ab. Standort:';

  @override
  String get smsHelpMessage => 'HILFE! Ich brauche dringend Unterstützung.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - Folgemeldung (KEIN neuer Alarm):';

  @override
  String get batteryDialogTitle => 'Akku-Einschränkung';

  @override
  String get btnDisableBatterySaver => 'SPARMODUS AUS';

  @override
  String get batteryDialogBody =>
      'Das System schränkt den Akku ein. Damit SOS im Hintergrund läuft, wählen Sie \'Keine Einschränkung\' oder \'Nicht optimieren\'.';

  @override
  String get permBgLocationTitle => 'GPS im Hintergrund';

  @override
  String get bgLocationDialogBody =>
      'Wenn der Alarm auslöst, steckt das Handy meist mit ausgeschaltetem Bildschirm in der Tasche. Damit das SOS in diesem Moment mit Ihrer genauen Position rausgeht, verlangt Android die Standortstufe „Immer zulassen“.\n\nIhr Standort verlässt das Telefon nie: kein Internet, keine Cloud, keine Tracker — er reist nur in der SOS-SMS an Ihre eigenen Kontakte.\n\nWählen Sie auf dem nächsten Bildschirm „Immer zulassen“.';

  @override
  String get whyPermsBgLocation =>
      'Ermittelt Ihre GPS-Position bei ausgeschaltetem Bildschirm oder App im Hintergrund — genau dann, wenn ein SOS auslöst. Der Standort wird ausschließlich in der SOS-SMS an Ihre Kontakte gesendet und verlässt das Telefon sonst nie.';

  @override
  String get btnEnableBgLocation => 'Immer zulassen';

  @override
  String get permLocMissing => 'Standortberechtigung fehlt';

  @override
  String get slideStopSystem => 'HALTEN, UM ALLES ZU STOPPEN';

  @override
  String get onboardingTitle => 'Sicherheitssystem einrichten';

  @override
  String get onboardingSubtitle =>
      'Diese Berechtigungen sind notwendig, damit Oksigenia SOS Sie schützen kann.';

  @override
  String get onboardingGrant => 'ERLAUBEN';

  @override
  String get onboardingGranted => 'ERLAUBT ✓';

  @override
  String get onboardingNext => 'WEITER';

  @override
  String get onboardingFinish => 'BEREIT — APP ÖFFNEN';

  @override
  String get onboardingMandatory => 'Erforderlich zur Aktivierung';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get fullScreenIntentTitle => 'Sperrbildschirm-Alarm';

  @override
  String get fullScreenIntentBody =>
      'Ermöglicht die Anzeige des Alarms auf dem Sperrbildschirm. Ohne diese Berechtigung ertönt der Alarm, aber der Bildschirm wacht nicht auf. Ab Android 14: Einstellungen → Apps → Oksigenia SOS → Vollbild-Benachrichtigungen.';

  @override
  String get btnEnableFullScreenIntent => 'AKTIVIEREN';

  @override
  String get pauseMonitoringSheet =>
      'Gesamte Überwachung pausieren für… (läuft danach von selbst weiter)';

  @override
  String get pauseTitle => 'Überwachung pausiert';

  @override
  String pauseResumesIn(Object time) {
    return '⏸ Pausiert · noch $time';
  }

  @override
  String get pauseResumeNow => 'Jetzt fortsetzen';

  @override
  String get pauseResumedMsg => 'Überwachung fortgesetzt';

  @override
  String get pauseHoldHint => 'Halten zum Pausieren';

  @override
  String get pauseSec5 => '5 Sekunden';

  @override
  String get liveTrackingTitle => 'Live-Tracking';

  @override
  String get liveTrackingSubtitle =>
      'Sendet Ihre GPS-Position per SMS in regelmäßigen Abständen.';

  @override
  String get liveTrackingInterval => 'Sendeintervall';

  @override
  String get liveTrackingShutdownReminder => 'Abschalterinnerung';

  @override
  String get liveTrackingNoReminder => '❌ Keine Erinnerung';

  @override
  String get liveTrackingReminder2h => '⏰ Nach 2 Stunden';

  @override
  String get liveTrackingReminder3h => '⏰ Nach 3 Stunden';

  @override
  String get liveTrackingReminder4h => '⏰ Nach 4 Stunden';

  @override
  String get liveTrackingReminder5h => '⏰ Nach 5 Stunden';

  @override
  String get liveTrackingLegalTitle => '⚠️ SMS-Kosten';

  @override
  String get liveTrackingLegalBody =>
      'Live-Tracking sendet pro Intervall eine SMS an Ihren Hauptkontakt. Es gelten die Tarife Ihres Mobilfunkanbieters. Sie sind allein für alle Nachrichtenkosten verantwortlich.';

  @override
  String get liveTrackingActivate => 'TRACKING AKTIVIEREN';

  @override
  String get liveTrackingDeactivate => 'DEAKTIVIEREN';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Nächste Aktualisierung in $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live-Tracking Aktiv';

  @override
  String get liveTrackingPausedSOS => 'Pausiert — SOS aktiv';

  @override
  String get liveTrackingTest1m => '🧪 1 Min. (TEST)';

  @override
  String get liveTrackingTest2m => '🧪 2 Min. (TEST)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'TESTMODUS: Live-Tracking sendet alle $time.';
  }

  @override
  String get selectLanguage => 'Sprache auswählen';

  @override
  String get whyPermsTitle => 'Warum diese Berechtigungen?';

  @override
  String get whyPermsSms =>
      'Sendet Notfall-SMS an Ihre Kontakte. Funktioniert ohne Internet.';

  @override
  String get whyPermsLocation =>
      'Fügt GPS-Koordinaten in die Meldung ein, damit Retter genau wissen, wo Sie sind.';

  @override
  String get whyPermsNotifications =>
      'Zeigt den Überwachungsstatus und ermöglicht das Abbrechen eines Fehlalarms vom Sperrbildschirm.';

  @override
  String get whyPermsActivity =>
      'Erkennt Bewegungsmuster, um Fehlalarme beim Gehen oder Laufen zu vermeiden.';

  @override
  String get whyPermsSensors =>
      'Liest den Beschleunigungssensor, um die G-Kraft eines Sturzes zu erkennen.';

  @override
  String get whyPermsBattery =>
      'Verhindert, dass Android die App während der Hintergrundüberwachung beendet.';

  @override
  String get whyPermsFullScreen =>
      'Zeigt den Alarm über dem Sperrbildschirm, damit Sie reagieren können, ohne zu entsperren.';

  @override
  String get sentinelGreen => 'System aktiv';

  @override
  String get sentinelYellow => 'Aufprall erkannt · wird analysiert...';

  @override
  String get sentinelOrange => 'Alarm unmittelbar bevorstehend!';

  @override
  String get sentinelRed => 'ALARM AKTIV';

  @override
  String get activityProfileTitle => 'Aktivitätsprofil';

  @override
  String get activityProfileSubtitle =>
      'Wählen Sie die Aktivität, die Ihrer am nächsten kommt: Sie legt fest, welcher Stoß als Sturz zählt und wie lange bis zum Alarm gewartet wird.';

  @override
  String get profileTrekking => 'Wandern / Trekking';

  @override
  String get profileTrekkingDesc =>
      'Standard. Outdoor-Wandern mit dem Handy in Tasche oder Rucksack. Ausgewogene Empfindlichkeit.';

  @override
  String get profileRunning => 'Running (Straße)';

  @override
  String get profileRunningDesc =>
      'Laufen auf Asphalt oder hartem Belag. Höhere Aufprallschwelle (10G) und adaptiver Kadenz-Detektor — bewältigt den anhaltenden horizontalen G-Modus des Laufens, der den Standard-Kadenz-Detektor stört.';

  @override
  String get profileTrailMtb => 'Trail / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Höhere Aufprallschwelle und tolerantere Kadenz — die ständige Vibration auf unebenem Gelände würde sonst Fehlalarme auslösen.';

  @override
  String get profileMountaineering => 'Bergsteigen';

  @override
  String get profileMountaineeringDesc =>
      'Gleiche Basis wie Wandern mit verlängertem 90-Sekunden-Beobachtungsfenster für langsame Erholung in technischem Gelände.';

  @override
  String get profileParagliding => 'Gleitschirmfliegen';

  @override
  String get profileParaglidingDesc =>
      'Automatische Sturzerkennung ist DEAKTIVIERT — der Beschleunigungssensor kann Flugmanöver nicht zuverlässig von einem Sturz unterscheiden. Manueller SOS und Inaktivitätsmonitor bleiben aktiv.';

  @override
  String get profileKayak => 'Kajak / Wassersport';

  @override
  String get profileKayakDesc =>
      'Automatische Sturzerkennung ist DEAKTIVIERT — Wasser dämpft Aufprälle und Schwimmbewegung ist nicht aussagekräftig. Nutzen Sie den Inaktivitätsmonitor und den manuellen SOS.';

  @override
  String get profileEquitation => 'Reiten';

  @override
  String get profileEquitationDesc =>
      'Automatische Sturzerkennung ist DEAKTIVIERT — der Pferdetakt (Trab, Galopp) stört den menschlichen Gangerkenner. Inaktivitätsmonitor und manueller SOS schützen während des Ritts.';

  @override
  String get profileProfessional => 'Professionell / Rettung';

  @override
  String get profileProfessionalDesc =>
      'Erweitertes 120-Sekunden-Beobachtungsfenster für fortgeschrittene Einsätze, bei denen die Erholungszeit nach einem Sturz die Standard-Timeouts überschreiten kann.';

  @override
  String homeSummaryWithImpact(int imp, int obs, String gps) {
    return 'Alarm, wenn Sie nach einem Stoß von $imp G $obs s still bleiben · GPS alle $gps';
  }

  @override
  String homeSummaryNoImpact(String gps) {
    return 'Keine Sturzerkennung · GPS alle $gps';
  }

  @override
  String get homeAlertNotArmed =>
      'Nicht geschützt · unten einen Alarm einschalten';

  @override
  String get homeAlertSensorPermDenied => 'Sensor-Berechtigung verweigert';

  @override
  String get homeConfirmTitleImpact => 'Aufprallerkennung';

  @override
  String get homeConfirmTitleObservation => 'Beobachtung';

  @override
  String get homeConfirmTitleGps => 'GPS-Intervall';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'AN · ${threshold}G';
  }

  @override
  String get homeConfirmValueOff => 'AUS';

  @override
  String get homeProfileNoFallWarning =>
      'Dieses Profil erkennt KEINE Stürze. Schalten Sie den Inaktivitätsmonitor ein; die SOS-Taste funktioniert immer.';

  @override
  String get homeActionApply => 'Anwenden';

  @override
  String get smsBeaconDistance => 'vom SOS-Punkt entfernt.';

  @override
  String get homeBeaconBanner =>
      'Standort-Updates an Ihren Kontakt nach dem SOS — zum Stoppen tippen';

  @override
  String get beaconStopped => 'Bewegungsmeldungen gestoppt';

  @override
  String get smsLimitBanner =>
      'SMS-Limit zu niedrig: Ihr SOS wird eventuell nicht gesendet';

  @override
  String get smsLimitTitle => 'Das SMS-Limit von Android ist zu niedrig';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Dieses Telefon verlangt eine Bestätigung, sobald eine App mehr als $limit SMS in kurzer Zeit sendet. Ihr SOS braucht $needed ($parts pro Kontakt): Bestätigt niemand, wird ein Teil nicht gesendet.\n\nErhöhen Sie das Limit auf mindestens $needed (unter LineageOS: Trust → SMS-Begrenzung) und starten Sie das Telefon sicherheitshalber neu: Auf manchen Telefonen wirkt die Änderung erst nach einem Neustart. Oder verwenden Sie weniger Kontakte oder eine kürzere eigene Nachricht.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Dieses Telefon verlangt vor jeder SMS einer App eine Bestätigung („Immer bestätigen“): Bestätigt niemand, wird Ihr SOS nicht gesendet.\n\nWählen Sie ein Limit von mindestens $needed (unter LineageOS: Trust → SMS-Begrenzung) und starten Sie das Telefon sicherheitshalber neu: Auf manchen Telefonen wirkt die Änderung erst nach einem Neustart.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'NICHT GESCHÜTZT — dieses Profil erkennt keine Stürze. Schalten Sie den Inaktivitätsmonitor ein.';

  @override
  String get homeFallUnavailable => 'In diesem Profil nicht verfügbar';

  @override
  String homeAlertPaused(String time) {
    return 'PAUSIERT bis $time';
  }

  @override
  String get a11ySosHint =>
      '3 Sekunden gedrückt halten, um Ihre Kontakte zu alarmieren';

  @override
  String get a11ySosLongPress => 'SOS senden';

  @override
  String get a11ySosCountdown =>
      'SOS in 3 Sekunden. Zum Abbrechen doppelt tippen.';

  @override
  String get a11yStopLabel => 'Oksigenia SOS beenden';

  @override
  String get a11yStopHint =>
      '2 Sekunden gedrückt halten. Beendet die gesamte Überwachung und schließt die App.';

  @override
  String get a11yStopLongPress => 'Überwachung beenden und App schließen';

  @override
  String get a11yStopCountdown =>
      'Wird in 2 Sekunden beendet. Zum Abbrechen doppelt tippen.';

  @override
  String get a11yAlarmCancelHint =>
      '2 Sekunden gedrückt halten, um den Alarm abzubrechen';

  @override
  String get a11yAlarmCancelLongPress => 'Alarm abbrechen';

  @override
  String get a11yAlarmCancelCountdown =>
      'Der Alarm wird in 2 Sekunden abgebrochen. Doppelt tippen, um ihn beizubehalten.';

  @override
  String get a11yMotionOk => 'Bewegungssensor aktiv';

  @override
  String get a11yMotionOff => 'Bewegungssensor nicht erlaubt';

  @override
  String a11yBattery(int level) {
    return 'Akku $level %';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Akku $level %, von Android eingeschränkt';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS-Genauigkeit $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: noch keine Position';

  @override
  String get a11yAddContact => 'Kontakt hinzufügen';

  @override
  String a11yDeleteContact(String number) {
    return '$number löschen';
  }

  @override
  String get a11yStopTracking => 'Live-Tracking beenden';

  @override
  String get contactCheckTitle => 'Stimmt die Ländervorwahl?';

  @override
  String contactCheckBody(String number) {
    return 'Ihr SOS geht an $number. Wenn die Ländervorwahl falsch ist, geben Sie die Nummer mit + und Ländervorwahl ein.';
  }

  @override
  String get contactCheckSave => 'Ja, speichern';

  @override
  String get contactCheckEdit => 'Korrigieren';

  @override
  String get onboardingPermLocation => 'GPS / Standort';

  @override
  String get onboardingPermNotifications => 'Benachrichtigungen';

  @override
  String get onboardingPermActivity => 'Körperliche Aktivität';

  @override
  String get onboardingPermSensors => 'Bewegungssensoren';

  @override
  String get onboardingSettingsLocation => 'Standort';

  @override
  String get onboardingSettingsSensors => 'Sensoren';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Einstellungen → Apps → Oksigenia SOS → Berechtigungen → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Schritt 1 erledigt: Android hat seinen Sicherheitshinweis angezeigt.';

  @override
  String get onboardingSmsStep2 =>
      '2. Öffnen Sie die Einstellungen (Schaltfläche unten).';

  @override
  String get onboardingSmsStep3 =>
      '3. Tippen Sie auf ⋮ (oben rechts) → „Eingeschränkte Einstellungen zulassen“ → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Berechtigungen → SMS → Zulassen.';
}
