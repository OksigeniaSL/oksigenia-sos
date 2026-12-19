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
  String get statusLocationFixed => 'Standort fixiert';

  @override
  String get statusSent => 'Alarm erfolgreich gesendet.';

  @override
  String get alarmSendingNow => 'Alarm wird gesendet…';

  @override
  String get alarmSendFailed => 'SOS nicht gesendet';

  @override
  String get btnRetry => 'Erneut versuchen';

  @override
  String get statusSendFailed => '⚠️ SOS nicht gesendet';

  @override
  String get statusSendFailedBody =>
      'Es konnte keine SMS gesendet werden. Prüfe Empfang und Kontakte und versuche es dann erneut.';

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
  String get btnSafeStop => 'Ich bin in Sicherheit: Bescheid geben und stoppen';

  @override
  String statusError(Object error) {
    return 'Fehler: $error';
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
  String get settingsSave => 'Speichern';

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
  String get alertFallDetected => 'Sturz erkannt!';

  @override
  String get alertFallBody => 'Sturz erkannt. Alles okay?';

  @override
  String get alertInactivityDetected => 'Inaktivität!';

  @override
  String get alertInactivityBody => 'Keine Bewegung. Alles okay?';

  @override
  String get btnImOkay => 'Mir geht es gut';

  @override
  String get disclaimerTitle => '⚠️ Rechtlicher Hinweis & Datenschutz';

  @override
  String get disclaimerText =>
      'Oksigenia SOS ist ein unterstützendes Tool und kein Ersatz für professionelle Rettungsdienste. Der Betrieb hängt von externen Faktoren ab: Batterie, GPS-Signal und Mobilfunkabdeckung.\n\nDurch die Aktivierung dieser App akzeptierst du, dass die Software \'wie besehen\' bereitgestellt wird, und stellst die Entwickler von der rechtlichen Haftung für technische Fehler frei. Du bist für deine eigene Sicherheit verantwortlich.\n\nSMS-Servicekosten: Alle Verbindungskosten liegen in der Verantwortung des Nutzers gemäß den Tarifen seines Mobilfunkanbieters. Oksigenia übernimmt keine Kosten und erhebt keine Gebühren für diese Nachrichten.';

  @override
  String get btnAccept => 'Akzeptieren';

  @override
  String get btnDecline => 'Beenden';

  @override
  String get privacyTitle => 'Nutzungsbedingungen & Datenschutz';

  @override
  String get privacyPolicyContent =>
      'Datenschutzrichtlinie & Bedingungen\n\n1. Keine Datensammlung\nOksigenia SOS arbeitet lokal. Wir laden keine Daten in die Cloud hoch und verkaufen deine Informationen nicht.\n\n2. Berechtigungen\n- Standort: Für Koordinaten im Alarmfall.\n- SMS: Ausschließlich zum Senden der Notrufnachricht.\n\n3. Haftungsbeschränkung\nDie App wird \'wie besehen\' bereitgestellt. Wir haften nicht für Netzabdeckungs- oder Hardwarefehler.';

  @override
  String get advSettingsTitle => 'Erweiterte Funktionen';

  @override
  String get advSettingsSubtitle => 'GPS-Tracking...';

  @override
  String get dialogCommunityTitle => '💎 Oksigenia Community';

  @override
  String get dialogCommunityBody => 'Community-Version (Gratis).';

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
  String get permSmsTitle => 'Gefahr! SMS blockiert';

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
  String get ina30m => '⏱️ 30 Min.';

  @override
  String get ina45m => '⏱️ 45 Min.';

  @override
  String get inactivityShortWarning =>
      'Bei einer kurzen Zeit kann der Alarm in einer Pause losgehen oder wenn das Handy ruhig im Rucksack liegt. Er klingelt 30 s, bevor er deine Kontakte benachrichtigt, damit du ihn stoppen kannst.';

  @override
  String get testModeWarning => 'Testmodus: Der Alarm geht in 30 s los.';

  @override
  String get toastHoldToSOS => 'Gedrückt halten';

  @override
  String get donateDialogTitle => '💎 Unterstützung';

  @override
  String get donateDialogBody => 'Kaffee spendieren.';

  @override
  String get donateBtn => 'PayPal';

  @override
  String get donateClose => 'Schließen';

  @override
  String get alertSendingIn => 'Ich benachrichtige deine Kontakte in';

  @override
  String get alertCancel => 'Abbrechen';

  @override
  String get warningKeepAlive =>
      'Lass die App im Hintergrund geöffnet. Wenn du sie aus den zuletzt verwendeten Apps wegwischst, kann der Schutz aufhören.';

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
      'Notiert Stöße über 4 G und wie sie enden, mit den Sensordaten, um die Sturzerkennung abzustimmen, auch beim Reiten, wo es sie noch nicht gibt. Und alle 2 s, ob sich das Handy bewegt und wie schnell du unterwegs bist, um die Inaktivität abzustimmen. Beim Gleitschirmfliegen notiert er den Flug: Start, Landung und ob er nachgefragt hätte (Inaktivitätsmonitor einschalten). Klingelt nie und ändert den Alarm nicht. Nutzt das GPS, etwas mehr Akku und bis zu 25 MB. Wird mit „Protokoll teilen“ gesendet.';

  @override
  String get homeAlertDndSilent =>
      '„Bitte nicht stören“ schaltet alles stumm: Der Alarm wird nicht klingeln. Zum Ändern tippen.';

  @override
  String get dndDialogTitle => 'Der Alarm kann nicht klingeln';

  @override
  String get dndDialogBody =>
      '„Bitte nicht stören“ ist auf völliger Ruhe (oder in einem Modus, der keine Alarme durchlässt). Android schaltet dann jeden Alarm, die Vibration und den Bildschirm stumm. Die SOS-SMS wird nach dem Countdown trotzdem gesendet, und die Taschenlampe blinkt während des Alarms. Lass Alarme in den Einstellungen von „Bitte nicht stören“ durch.';

  @override
  String get dndOpenSettings => 'Einstellungen für „Bitte nicht stören“';

  @override
  String get dndAllowAccess => 'Alarm durchlassen';

  @override
  String get dndAccessExplain =>
      'Auf dieser Android-Version kann die App „Bitte nicht stören“ umgehen, solange ihr Alarm klingelt, wenn du ihr Zugriff auf „Bitte nicht stören“ gibst.';

  @override
  String get backstopTitle => 'Oksigenia SOS überwacht nicht mehr';

  @override
  String get backstopBody =>
      'Android hat die App geschlossen. Öffne sie, um wieder geschützt zu sein.';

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
      'Im App-Akku „Uneingeschränkt“. Wenn du den extremen Energiesparmodus nutzt, füge sie zu den wichtigen Apps hinzu.';

  @override
  String get keepAliveOpenSettings => 'Einstellungen öffnen';

  @override
  String get keepAliveUnusedOff =>
      'Android kann sie pausieren und ihr die Berechtigungen entziehen, wenn du sie monatelang nicht öffnest.';

  @override
  String get keepAliveUnusedOk =>
      'Android pausiert sie nicht, auch wenn du sie nicht öffnest.';

  @override
  String get keepAliveUnusedFix => 'Verhindern';

  @override
  String get homeAlertUnusedPause =>
      'Android kann Oksigenia pausieren, wenn du sie monatelang nicht öffnest. Zum Verhindern tippen.';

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
  String get sentYourPosition => 'Deine Position';

  @override
  String sentPositionFrom(String time) {
    return 'Deine Position um $time';
  }

  @override
  String get sentCoordinatesCopied => 'Koordinaten kopiert';

  @override
  String sentCallNumber(String number) {
    return '$number anrufen';
  }

  @override
  String get welcomeDialogTitle => 'Deinen Kontakt informieren';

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
  String get bandProtected => 'Geschützt';

  @override
  String get bandPaused => 'Pausiert';

  @override
  String get bandUnprotected => 'Nicht geschützt';

  @override
  String bandResumesAt(String time) {
    return 'Läuft um $time von selbst weiter';
  }

  @override
  String get bandTurnOn => 'Schalte Stürze oder Inaktivität ein';

  @override
  String get modeFalls => 'Stürze';

  @override
  String modeInactivity(String time) {
    return '$time Inaktivität';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Stürze und $time Inaktivität';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, Stoß ab $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return '$time ohne Bewegung';
  }

  @override
  String get warnNoContactTitle => 'Niemand bekommt das SOS';

  @override
  String get warnNoContactWhy => 'Kein Kontakt eingetragen';

  @override
  String get warnDndTitle => 'Der Alarm bleibt stumm';

  @override
  String get warnDndWhy => '„Bitte nicht stören“ schaltet alles stumm';

  @override
  String warnBatteryTitle(String pct) {
    return 'Akku bei $pct %';
  }

  @override
  String get warnBatteryWhy => 'Bei 8 % bekommen deine Kontakte eine Nachricht';

  @override
  String get verbAdd => 'Hinzufügen';

  @override
  String get verbFix => 'Beheben';

  @override
  String get verbStop => 'Stoppen';

  @override
  String get sosHoldHint => '3 s gedrückt halten, um Hilfe zu holen';

  @override
  String get holdHint => 'Gedrückt halten';

  @override
  String get sentTitle => 'SOS gesendet';

  @override
  String sentReachedOf(String sent, String total) {
    return 'An $sent von $total Kontakten.';
  }

  @override
  String get sentRetryingRest => 'Die anderen versuche ich weiter.';

  @override
  String get sentStatusSent => 'Gesendet';

  @override
  String sentStatusRetrying(String time) {
    return 'Kein Netz, neuer Versuch in $time';
  }

  @override
  String get sentStatusNotSent => 'Nicht gesendet';

  @override
  String get sentCopy => 'Kopieren';

  @override
  String get sentAltitude => 'Höhe';

  @override
  String get sentAccuracy => 'Genauigkeit';

  @override
  String get tileBattery => 'Akku';

  @override
  String get alarmQuestion => 'Alles in Ordnung?';

  @override
  String get alarmWhatFall => 'Ein harter Stoß, danach keine Bewegung.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Du hast dich seit $time nicht bewegt.';
  }

  @override
  String get alarmWhatManual => 'Du hast um Hilfe gebeten.';

  @override
  String get alarmIfNoAnswer =>
      'Wenn du nicht antwortest, benachrichtige ich deine Kontakte in';

  @override
  String get alarmHelpNow => 'Jetzt Hilfe holen';

  @override
  String get alarmImOk => 'Mir geht\'s gut';

  @override
  String get alarmSoundsUntil => 'Klingelt und vibriert, bis du antwortest';

  @override
  String get sentToYourContact => 'An deinen Kontakt.';

  @override
  String sentToAllContacts(String total) {
    return 'An deine $total Kontakte.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: Mir geht es gut. Das SOS von $time ist vorbei, keine Hilfe nötig. Es kommen keine weiteren Meldungen.';
  }

  @override
  String get verbImSafe => 'In Sicherheit';

  @override
  String get safeDialogTitle => 'Bist du in Sicherheit?';

  @override
  String get safeDialogBody =>
      'Ich sage deinen Kontakten, dass es dir gut geht, und stoppe die Positionsmeldungen.';

  @override
  String get safeDialogConfirm => 'Bescheid geben und stoppen';

  @override
  String get landingQuestion => 'Bist du gut gelandet?';

  @override
  String get landingWhat => 'Du bist gelandet und nicht losgegangen.';

  @override
  String get landingWalkHint =>
      'Wenn du losgehst, nehme ich an, dass alles gut ist.';

  @override
  String get alertLandingBody => 'Keine Antwort nach der Landung.';

  @override
  String smsCauseLanding(String time) {
    return 'Keine Antwort nach der Landung um $time.';
  }

  @override
  String get settingsLandingTitle => 'Nach der Landung fragen (im Test)';

  @override
  String get settingsLandingBody =>
      'Nach einem Flug fragt es, ob alles gut ist, wenn du still bleibst oder nicht losgehst. Ohne Antwort benachrichtigt es deine Kontakte. Braucht den Inaktivitätsmonitor.';

  @override
  String get settingsLandingWindow => 'Zeit zum Antworten';

  @override
  String notifAnswerWithin(String time) {
    return 'Antworte in $time, sonst benachrichtige ich deine Kontakte.';
  }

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
  String get btnAdd => 'Hinzufügen';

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
  String get dialogPermissionStep1 => '1. Tippe unten auf \'Einstellungen\'.';

  @override
  String get dialogPermissionStep2 =>
      '2. Tippe im neuen Bildschirm oben rechts auf die 3 Punkte (⠇).';

  @override
  String get dialogPermissionStep3 =>
      '3. Wähle \'Eingeschränkte Einstellungen zulassen\' (falls sichtbar).';

  @override
  String get dialogPermissionStep4 => '4. Kehre zu dieser App zurück.';

  @override
  String get btnGoToSettings => 'Zu den Einstellungen';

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
      'Die Genauigkeit hängt vom physischen Chip deines Handys und der direkten Sicht zum Himmel ab.\n\nIn Innenräumen, Garagen oder Tunneln wird das Satellitensignal blockiert und der Standort kann ungenau oder gar nicht verfügbar sein.\n\nOksigenia wird immer versuchen, die bestmögliche Position zu triangulieren.';

  @override
  String get holdToCancel => 'Gedrückt halten zum Abbrechen';

  @override
  String get statusMonitorStopped => 'Überwachung gestoppt.';

  @override
  String get statusScreenSleep => 'Bildschirm schaltet ab...';

  @override
  String get btnRestartSystem => 'System neustarten';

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
  String get btnDisableBatterySaver => 'Sparmodus aus';

  @override
  String get batteryDialogBody =>
      'Das System schränkt den Akku ein. Damit SOS im Hintergrund läuft, wähle \'Keine Einschränkung\' oder \'Nicht optimieren\'.';

  @override
  String get permBgLocationTitle => 'GPS im Hintergrund';

  @override
  String get bgLocationDialogBody =>
      'Wenn der Alarm auslöst, steckt das Handy meist mit ausgeschaltetem Bildschirm in der Tasche. Damit das SOS in diesem Moment mit deiner genauen Position rausgeht, verlangt Android die Standortstufe „Immer zulassen“.\n\nDein Standort verlässt das Telefon nie: kein Internet, keine Cloud, keine Tracker — er reist nur in der SOS-SMS an deine eigenen Kontakte.\n\nWähle auf dem nächsten Bildschirm „Immer zulassen“.';

  @override
  String get whyPermsBgLocation =>
      'Ermittelt deine GPS-Position bei ausgeschaltetem Bildschirm oder App im Hintergrund — genau dann, wenn ein SOS auslöst. Der Standort wird ausschließlich in der SOS-SMS an deine Kontakte gesendet und verlässt das Telefon sonst nie.';

  @override
  String get btnEnableBgLocation => 'Immer zulassen';

  @override
  String get permLocMissing => 'Standortberechtigung fehlt';

  @override
  String get slideStopSystem => 'Gedrückt halten, um alles zu stoppen';

  @override
  String get onboardingTitle => 'Sicherheitssystem einrichten';

  @override
  String get onboardingSubtitle =>
      'Diese Berechtigungen sind notwendig, damit Oksigenia SOS dich schützen kann.';

  @override
  String get onboardingGrant => 'Erlauben';

  @override
  String get onboardingGranted => 'Erlaubt ✓';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingFinish => 'Bereit — App öffnen';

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
  String get btnEnableFullScreenIntent => 'Aktivieren';

  @override
  String get pauseMonitoringSheet =>
      'Gesamte Überwachung pausieren für… (läuft danach von selbst weiter)';

  @override
  String get pauseTitle => 'Überwachung pausiert';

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
      'Sendet deine GPS-Position per SMS in regelmäßigen Abständen.';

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
      'Live-Tracking sendet pro Intervall eine SMS an deinen Hauptkontakt. Es gelten die Tarife deines Mobilfunkanbieters. Du bist allein für alle Nachrichtenkosten verantwortlich.';

  @override
  String get liveTrackingActivate => 'Tracking aktivieren';

  @override
  String get liveTrackingDeactivate => 'Deaktivieren';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Nächste Aktualisierung in $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live-Tracking Aktiv';

  @override
  String get liveTrackingPausedSOS => 'Pausiert — SOS aktiv';

  @override
  String get liveTrackingTest1m => '🧪 1 Min. (Test)';

  @override
  String get liveTrackingTest2m => '🧪 2 Min. (Test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Testmodus: Live-Tracking sendet alle $time.';
  }

  @override
  String get selectLanguage => 'Sprache auswählen';

  @override
  String get whyPermsTitle => 'Warum diese Berechtigungen?';

  @override
  String get whyPermsSms =>
      'Sendet Notfall-SMS an deine Kontakte. Funktioniert ohne Internet.';

  @override
  String get whyPermsLocation =>
      'Fügt GPS-Koordinaten in die Meldung ein, damit Retter genau wissen, wo du bist.';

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
      'Zeigt den Alarm über dem Sperrbildschirm, damit du reagieren kannst, ohne zu entsperren.';

  @override
  String get sentinelGreen => 'System aktiv';

  @override
  String get sentinelYellow => 'Aufprall erkannt. Wird analysiert…';

  @override
  String get sentinelOrange => 'Alarm unmittelbar bevorstehend!';

  @override
  String get sentinelRed => 'Alarm aktiv';

  @override
  String get activityProfileTitle => 'Aktivitätsprofil';

  @override
  String get activityProfileSubtitle =>
      'Wähle die Aktivität, die deiner am nächsten kommt: Sie legt fest, welcher Stoß als Sturz zählt und wie lange bis zum Alarm gewartet wird.';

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
      'Automatische Sturzerkennung ist deaktiviert — der Beschleunigungssensor kann Flugmanöver nicht zuverlässig von einem Sturz unterscheiden. Manueller SOS und Inaktivitätsmonitor bleiben aktiv.';

  @override
  String get profileKayak => 'Kajak / Wassersport';

  @override
  String get profileKayakDesc =>
      'Automatische Sturzerkennung ist deaktiviert — Wasser dämpft Aufprälle und Schwimmbewegung ist nicht aussagekräftig. Nutze den Inaktivitätsmonitor und den manuellen SOS.';

  @override
  String get profileEquitation => 'Reiten';

  @override
  String get profileEquitationDesc =>
      'Automatische Sturzerkennung ist deaktiviert — der Pferdetakt (Trab, Galopp) stört den menschlichen Gangerkenner. Inaktivitätsmonitor und manueller SOS schützen während des Ritts.';

  @override
  String get profileProfessional => 'Professionell / Rettung';

  @override
  String get profileProfessionalDesc =>
      'Erweitertes 120-Sekunden-Beobachtungsfenster für fortgeschrittene Einsätze, bei denen die Erholungszeit nach einem Sturz die Standard-Timeouts überschreiten kann.';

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
    return 'An, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Aus';

  @override
  String get homeProfileNoFallWarning =>
      'Dieses Profil erkennt keine Stürze. Schalte den Inaktivitätsmonitor ein; die SOS-Taste funktioniert immer.';

  @override
  String get homeActionApply => 'Anwenden';

  @override
  String get smsBeaconDistance => 'vom SOS-Punkt entfernt.';

  @override
  String get homeBeaconBanner =>
      'Standort-Updates an deinen Kontakt nach dem SOS — zum Stoppen tippen';

  @override
  String get beaconStopped => 'Bewegungsmeldungen gestoppt';

  @override
  String get smsLimitBanner =>
      'SMS-Limit zu niedrig: Dein SOS wird eventuell nicht gesendet';

  @override
  String get smsLimitTitle => 'Das SMS-Limit von Android ist zu niedrig';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Dieses Telefon verlangt eine Bestätigung, sobald eine App mehr als $limit SMS in kurzer Zeit sendet. Dein SOS braucht $needed ($parts pro Kontakt): Bestätigt niemand, wird ein Teil nicht gesendet.\n\nErhöhe das Limit auf mindestens $needed (unter LineageOS: Trust → SMS-Begrenzung) und starte das Telefon sicherheitshalber neu: Auf manchen Telefonen wirkt die Änderung erst nach einem Neustart. Oder verwende weniger Kontakte oder eine kürzere eigene Nachricht.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Dieses Telefon verlangt vor jeder SMS einer App eine Bestätigung („Immer bestätigen“): Bestätigt niemand, wird dein SOS nicht gesendet.\n\nWähle ein Limit von mindestens $needed (unter LineageOS: Trust → SMS-Begrenzung) und starte das Telefon sicherheitshalber neu: Auf manchen Telefonen wirkt die Änderung erst nach einem Neustart.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Nicht geschützt — dieses Profil erkennt keine Stürze. Schalte den Inaktivitätsmonitor ein.';

  @override
  String get homeFallUnavailable => 'In diesem Profil nicht verfügbar';

  @override
  String homeAlertPaused(String time) {
    return 'Pausiert bis $time';
  }

  @override
  String get a11ySosHint =>
      '3 Sekunden gedrückt halten, um deine Kontakte zu alarmieren';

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
    return 'Dein SOS geht an $number. Wenn die Ländervorwahl falsch ist, gib die Nummer mit + und Ländervorwahl ein.';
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
      '2. Öffne die Einstellungen (Schaltfläche unten).';

  @override
  String get onboardingSmsStep3 =>
      '3. Tippe auf ⋮ (oben rechts) → „Eingeschränkte Einstellungen zulassen“ → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Berechtigungen → SMS → Zulassen.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: Ich breche um $start auf und bin um $back zurück. Wenn du bis $deadline nichts von mir hörst, ruf die $number an.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Route: $note';
  }

  @override
  String get smsPlanStartPoint => 'Ich starte hier:';

  @override
  String get smsPlanNoFix => 'Keine GPS-Position beim Aufbruch.';

  @override
  String get smsPlanBack => 'OKSIGENIA: Ich bin zurück, alles in Ordnung.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: Es wird später, ich bin jetzt um $back zurück. Wenn du bis $deadline nichts von mir hörst, ruf die $number an.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Nicht zurück: Ich wollte um $time zurück sein.';
  }

  @override
  String get alertOverdueBody => 'Du bist von deinem Tourenplan nicht zurück.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Du wolltest um $time zurück sein';
  }

  @override
  String get planReminderTitle => 'Bist du zurück?';

  @override
  String planReminderBody(String time) {
    return 'Antworte bis $time, sonst benachrichtige ich deine Kontakte.';
  }

  @override
  String planCardBack(String time) {
    return 'Zurück um $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Sonst benachrichtige ich deine Kontakte um $time';
  }

  @override
  String get planBack => 'Ich bin zurück';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Tourenplan';

  @override
  String get planRowSub => 'Deine Kontakte wissen, wann du zurück bist';

  @override
  String get planRowAction => 'Vorbereiten';

  @override
  String planOverdueTitle(String time) {
    return 'Bist du zurück? Geplant war $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Ich benachrichtige deine Kontakte um $time, in $left';
  }

  @override
  String get planSnoozedTitle =>
      'Dir geht es gut, aber du bist noch nicht zurück';

  @override
  String planSnoozedAsk(String time) {
    return 'Ich frage dich um $time noch einmal';
  }

  @override
  String get planSentOne => 'An deinen Kontakt gesendet';

  @override
  String planSentAll(String count) {
    return 'An deine $count Kontakte gesendet';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'An $sent von $total gesendet. Bei den anderen versuche ich es weiter';
  }

  @override
  String get planSentNone =>
      'Deine Kontakte haben ihn noch nicht: Ich versuche es weiter';

  @override
  String get planLate => 'Es wird später';

  @override
  String get planLateTitle => 'Wie viel später?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, zurück um $time';
  }

  @override
  String get planDetailCalm =>
      'Der Plan gilt schon auf deinem Handy: Wenn du nicht zurückkommst, geht der Alarm trotzdem los.';

  @override
  String get planEnded =>
      'Plan beendet. Ich habe ihnen gesagt, dass es dir gut geht';

  @override
  String get planEndedNoSignal =>
      'Plan beendet. Ich sage es ihnen, sobald es Netz gibt';

  @override
  String get planEndedNotSent =>
      'Plan beendet. Deine Kontakte haben ihn nie bekommen.';

  @override
  String get planStopTitle => 'Du hast einen Tourenplan laufen';

  @override
  String get planStopBody =>
      'Wenn du jetzt stoppst, wissen deine Kontakte nicht, dass du zurück bist.';

  @override
  String get planStopBack => 'Ich bin zurück: Bescheid geben und stoppen';

  @override
  String get planScreenTitle => 'Tourenplan';

  @override
  String get planBackAtLabel => 'Zurück um';

  @override
  String planIn(String time) {
    return 'in $time';
  }

  @override
  String get planDeadlineLabel => 'Wenn ich nicht zurück bin, Alarm um';

  @override
  String get planRouteLabel => 'Route (optional)';

  @override
  String get planRouteHint => 'Zugspitze durch das Reintal';

  @override
  String get planWhoLabel => 'An wen';

  @override
  String get planNoContacts => 'Füge zuerst einen Notfallkontakt hinzu.';

  @override
  String get planNoneChosen => 'Wähle mindestens einen Kontakt';

  @override
  String get planWhatTheyGet => 'Was sie bekommen';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Plan senden';

  @override
  String get planSending => 'Wird gesendet…';

  @override
  String get afterOkTitle => 'Okay, ich passe weiter auf';

  @override
  String get afterOkNobody => 'Deine Kontakte haben nichts erhalten.';

  @override
  String get afterOkHeading =>
      'Damit der Alarm bei diesem Halt nicht wieder losgeht';

  @override
  String afterOkPause(String time) {
    return '$time pausieren';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Geht um $time von selbst weiter';
  }

  @override
  String afterOkLonger(String time) {
    return 'Auf $time stellen';
  }

  @override
  String get afterOkLongerDetail => 'Ab jetzt, bis du es änderst';

  @override
  String get afterOkKeep => 'So lassen';

  @override
  String afterOkKeepDetail(String time) {
    return 'Bleibt bei $time';
  }

  @override
  String get afterOkAutoClose =>
      'Wenn du nichts wählst, bleibt alles, wie es ist.';
}
