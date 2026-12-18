// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Skyddad';

  @override
  String get statusConnecting => 'Ansluter satelliter...';

  @override
  String get statusLocationFixed => 'Plats fastställd';

  @override
  String get statusSent => 'Varning skickad.';

  @override
  String get alarmSendingNow => 'Skickar larm…';

  @override
  String get alarmSendFailed => 'SOS ej skickat';

  @override
  String get btnRetry => 'Försök igen';

  @override
  String get statusSendFailed => '⚠️ SOS ej skickat';

  @override
  String get statusSendFailedBody =>
      'Inget SMS kunde skickas. Kontrollera täckning och kontakter och försök igen.';

  @override
  String get statusSendRetrying =>
      'Alla kontakter har inte fått det än (ingen täckning?). Försöker igen automatiskt.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Återupptas om $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVESPÅRNING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ ALLT ÄR BRA — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Varning skickad till $sent av $total kontakter';
  }

  @override
  String get sentBeaconInfo =>
      'Om du förflyttar dig mer än 300 m skickas din nya position till dina kontakter.';

  @override
  String get sentStopExplain =>
      'Knappen nedan stoppar platsuppdateringarna och de väntande nya försöken. Tryck först när du är i säkerhet.';

  @override
  String get btnSafeStop => 'Jag är i säkerhet: meddela och stoppa';

  @override
  String statusError(Object error) {
    return 'Fel: $error';
  }

  @override
  String get menuWeb => 'Officiell Webbplats';

  @override
  String get menuSupport => 'Teknisk Support';

  @override
  String get menuLanguages => 'Språk';

  @override
  String get menuSettings => 'Inställningar';

  @override
  String get menuPrivacy => 'Sekretess & Juridik';

  @override
  String get menuDonate => 'Donera';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *OKSIGENIA ALERT* 🆘\n\nJag behöver akut hjälp.\n📍 Plats: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'SOS Inställningar';

  @override
  String get settingsLabel => 'Nödtelefon';

  @override
  String get settingsHint => 'Ex: +46 70 123 4567';

  @override
  String get settingsSave => 'Spara';

  @override
  String get settingsSavedMsg => 'Kontakt sparad';

  @override
  String get errorNoContact => '⚠️ Konfigurera en kontakt först!';

  @override
  String get autoModeLabel => 'Falldetektering';

  @override
  String get autoModeDescription => 'Övervakar svåra stötar.';

  @override
  String get inactivityModeLabel => 'Inaktivitetsmonitor';

  @override
  String get inactivityModeDescription => 'Varnar om ingen rörelse upptäcks.';

  @override
  String get alertFallDetected => 'Stöt upptäckt!';

  @override
  String get alertFallBody => 'Svårt fall upptäckt. Är du okej?';

  @override
  String get alertInactivityDetected => 'Inaktivitet upptäckt!';

  @override
  String get alertInactivityBody => 'Ingen rörelse upptäckt. Är du okej?';

  @override
  String get btnImOkay => 'Jag är okej';

  @override
  String get disclaimerTitle => '⚠️ Juridiskt meddelande & sekretess';

  @override
  String get disclaimerText =>
      'Oksigenia SOS är ett stödverktyg, inte en ersättning för professionella nödtjänster. Dess funktion beror på externa faktorer: batteri, GPS-signal och mobiltäckning.\n\nGenom att aktivera denna app accepterar du att programvaran tillhandahålls \'i befintligt skick\' och friskriver utvecklarna från juridiskt ansvar för tekniska fel. Du ansvarar för din egen säkerhet.\n\nSMS-kostnader: Alla meddelandekostnader är användarens ansvar enligt mobiloperatörens taxor. Oksigenia täcker inte eller tar betalt för dessa meddelanden.';

  @override
  String get btnAccept => 'Jag accepterar risken';

  @override
  String get btnDecline => 'Avsluta';

  @override
  String get privacyTitle => 'Villkor & Sekretess';

  @override
  String get privacyPolicyContent =>
      'Sekretesspolicy & villkor\n\n1. Ingen datainsamling\nOksigenia SOS fungerar lokalt. Vi laddar inte upp data till molnet eller säljer din information.\n\n2. Behörigheter\n- Plats: För koordinater vid larm.\n- SMS: Endast för att skicka nödmeddelandet.\n\n3. Ansvarsbegränsning\nAppen tillhandahålls \'i befintligt skick\'. Vi ansvarar inte för täckning eller hårdvarufel.';

  @override
  String get advSettingsTitle => 'Avancerade Funktioner';

  @override
  String get advSettingsSubtitle => 'Flerkontakter, GPS-spårning...';

  @override
  String get dialogCommunityTitle => '💎 Oksigenia Gemenskap';

  @override
  String get dialogCommunityBody => 'Detta är Community-versionen (Gratis).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Prenumerera på PRO för att låsa upp flera kontakter och spårning i realtid.';

  @override
  String get btnDonate => 'Köp mig en kaffe ☕';

  @override
  String get btnSubscribe => 'Prenumerera';

  @override
  String get btnClose => 'Stäng';

  @override
  String get permSmsTitle => 'Fara! SMS-behörighet blockerad';

  @override
  String get permSmsBody =>
      'Appen kan inte skicka larm även med sparade kontakter.';

  @override
  String get permSmsButton => 'Aktivera SMS i Inställningar';

  @override
  String get restrictedSettingsTitle => 'Begränsade Inställningar';

  @override
  String get restrictedSettingsBody =>
      'Android har begränsat denna behörighet eftersom appen installerades manuellt.';

  @override
  String get contactsTitle => 'Nödkontakter';

  @override
  String get contactsSubtitle => 'Den första (Huvud) tar emot GPS-spårning.';

  @override
  String get contactsAddHint => 'Lägg till nummer';

  @override
  String get contactsEmpty =>
      '⚠️ Inga kontakter. Larm kommer inte att skickas.';

  @override
  String get messageTitle => 'Anpassat Meddelande';

  @override
  String get messageSubtitle => 'Skickas före koordinaterna.';

  @override
  String get messageHint => 'Ex: Diabetiker. Norra rutten...';

  @override
  String get trackingTitle => 'GPS-spårning';

  @override
  String get trackingSubtitle =>
      'Skickar position till Huvudkontakt varje X tid.';

  @override
  String get trackOff => '❌ Inaktiverad';

  @override
  String get track30 => '⏱️ Var 30:e min';

  @override
  String get track60 => '⏱️ Varje timme';

  @override
  String get track120 => '⏱️ Varannan timme';

  @override
  String get inactivityTimeTitle => 'Tid före Larm';

  @override
  String get inactivityTimeSubtitle => 'Hur länge utan rörelse innan larm?';

  @override
  String get ina30s => '🧪 30 sek (testläge)';

  @override
  String get ina1h => '⏱️ 1 timme (Rekommenderas)';

  @override
  String get ina2h => '⏱️ 2 timmar (Lång paus)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Med kort tid kan larmet gå under en paus eller när telefonen ligger stilla i ryggsäcken. Det ljuder i 30 s innan dina kontakter får besked, så att du hinner stoppa det.';

  @override
  String get testModeWarning => 'Testläge: larmet går om 30 s.';

  @override
  String get toastHoldToSOS => 'Håll knappen för SOS';

  @override
  String get donateDialogTitle => '💎 Stöd Projektet';

  @override
  String get donateDialogBody =>
      'Denna app är fri och öppen källkod. Om den håller dig säker, köp oss en kaffe.';

  @override
  String get donateBtn => 'Donera via PayPal';

  @override
  String get donateClose => 'Stäng';

  @override
  String get alertSendingIn => 'Jag larmar dina kontakter om';

  @override
  String get alertCancel => 'Avbryt';

  @override
  String get warningKeepAlive =>
      'Låt appen vara öppen i bakgrunden. Om du sveper bort den från senaste appar kan skyddet sluta fungera.';

  @override
  String get aboutTitle => 'Om';

  @override
  String get menuShareLog => 'Dela loggen';

  @override
  String get menuShareLogSubtitle =>
      'För att rapportera ett fel. Telefonnummer dolda, positioner avrundade till cirka 100 m.';

  @override
  String get shareLogEmpty => 'Det finns ingen logg än.';

  @override
  String get shadowModeTitle => 'Inspelningsläge (beta)';

  @override
  String get shadowModeBody =>
      'Antecknar stötar över 4 G och hur de slutar, med sensordata, för att finjustera falldetekteringen, även vid Ridning, som ännu saknar den. Och varannan sekund om telefonen rör sig och hur fort du rör dig, för att finjustera inaktiviteten. Vid Skärmflygning antecknar den flygningen: start, landning och om den skulle ha frågat (slå på Inaktivitetsmonitor). Låter aldrig och ändrar inte larmet. Använder GPS:en, lite mer batteri och upp till 25 MB. Skickas med ”Dela loggen”.';

  @override
  String get homeAlertDndSilent =>
      'Stör ej tystar allt: larmet kommer inte att låta. Tryck för att ändra.';

  @override
  String get dndDialogTitle => 'Larmet kan inte låta';

  @override
  String get dndDialogBody =>
      'Stör ej är inställt på total tystnad (eller ett läge som inte släpper igenom alarm). Då tystar Android alla larm, vibrationen och skärmen. SOS-sms:et skickas ändå när nedräkningen är slut, och ficklampan blinkar under larmet. Släpp igenom alarm i inställningarna för Stör ej.';

  @override
  String get dndOpenSettings => 'Inställningar för Stör ej';

  @override
  String get dndAllowAccess => 'Släpp igenom larmet';

  @override
  String get dndAccessExplain =>
      'På den här Android-versionen kan appen gå förbi Stör ej medan larmet låter, om du ger den åtkomst till Stör ej.';

  @override
  String get backstopTitle => 'Oksigenia SOS har slutat bevaka';

  @override
  String get backstopBody =>
      'Android stängde appen. Öppna den för att vara skyddad igen.';

  @override
  String get keepAliveTitle => 'Hindra Android från att stänga den';

  @override
  String get keepAliveIntro =>
      'Vissa telefoner stänger appar i bakgrunden även med obegränsat batteri, och skyddet slutar utan förvarning.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Inställningar › Batteri › Gränser för bakgrundsanvändning › ”Appar som aldrig försätts i viloläge” och lägg till Oksigenia SOS. I appens batteri: ”Obegränsad”.';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi och POCO: slå på ”Autostart”, sätt appens batterisparläge på ”Inga begränsningar” och lås den med hänglåset bland de senaste apparna.';

  @override
  String get keepAliveHuawei =>
      'Huawei och Honor: under ”Appstart”, hantera den manuellt med de tre reglagen på, och lås den med hänglåset bland de senaste apparna.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme och OnePlus: tillåt autostart och bakgrundsaktivitet, och optimera inte dess batteri. Kontrollera efter varje uppdatering.';

  @override
  String get keepAliveOther =>
      'I appens batteri: ”Obegränsad”. Om du använder extremt batterisparläge, lägg till den bland de viktiga apparna.';

  @override
  String get keepAliveOpenSettings => 'Öppna inställningarna';

  @override
  String get keepAliveUnusedOff =>
      'Android kan pausa den och ta bort dess behörigheter om du inte öppnar den på flera månader.';

  @override
  String get keepAliveUnusedOk =>
      'Android pausar den inte även om du inte öppnar den.';

  @override
  String get keepAliveUnusedFix => 'Förhindra det';

  @override
  String get homeAlertUnusedPause =>
      'Android kan pausa Oksigenia om du inte öppnar den på flera månader. Tryck för att förhindra det.';

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'Ingen sensor';

  @override
  String get gpsSearching => 'Söker…';

  @override
  String get gpsNoPermission => 'Ingen behörighet';

  @override
  String smsCauseFall(String time) {
    return 'Möjligt fall kl. $time, larmet avbröts inte.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Ingen rörelse sedan kl. $time, larmet avbröts inte.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Jag tryckte på SOS kl. $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Position från kl. $time, inte aktuell:';
  }

  @override
  String get smsNoFix =>
      'Ingen GPS-position än: den kommer så snart jag har en.';

  @override
  String get smsWhatToDo =>
      'Ring mig. Svarar jag inte, ring larmnumret och uppge de här koordinaterna.';

  @override
  String get smsWhatToDoNoFix => 'Ring mig. Svarar jag inte, ring larmnumret.';

  @override
  String get smsTestHeader =>
      'TEST av Oksigenia SOS, INTE ett nödläge: ring ingen. Ett riktigt larm ser ut så här:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: batteriet på $pct%, min telefon stängs snart av och slutar bevaka mig. Inte ett SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Senaste position $time:';
  }

  @override
  String get smsNoPosition => 'Ingen GPS-position.';

  @override
  String get sentYourPosition => 'Din position';

  @override
  String sentPositionFrom(String time) {
    return 'Din position kl. $time';
  }

  @override
  String get sentCoordinatesCopied => 'Koordinater kopierade';

  @override
  String sentCallNumber(String number) {
    return 'Ring $number';
  }

  @override
  String get welcomeDialogTitle => 'Meddela din kontakt';

  @override
  String welcomeDialogBody(String number) {
    return 'Skicka ett sms till $number som förklarar vad som kommer om ett larm går och vad man ska göra?';
  }

  @override
  String get welcomeSend => 'Skicka';

  @override
  String get welcomeLater => 'Inte nu';

  @override
  String get welcomeSent => 'Meddelandet skickat';

  @override
  String get welcomeFailed => 'Meddelandet kunde inte skickas';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: jag har lagt till dig som nödkontakt. Om jag faller och inte rör mig, eller trycker på SOS, får du ett sms som börjar med SOS OKSIGENIA med min position. Ring mig då; svarar jag inte, ring larmnumret och uppge koordinaterna. Du behöver inte svara.';

  @override
  String get bandProtected => 'Skyddad';

  @override
  String get bandPaused => 'Pausad';

  @override
  String get bandUnprotected => 'Inte skyddad';

  @override
  String bandResumesAt(String time) {
    return 'Startar igen av sig själv kl. $time';
  }

  @override
  String get bandTurnOn => 'Slå på Fall eller Inaktivitet';

  @override
  String get modeFalls => 'Fall';

  @override
  String modeInactivity(String time) {
    return '$time inaktivitet';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Fall och $time inaktivitet';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, stöt på $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Stilla i $time';
  }

  @override
  String get warnNoContactTitle => 'Ingen får SOS:et';

  @override
  String get warnNoContactWhy => 'Det finns ingen kontakt';

  @override
  String get warnDndTitle => 'Larmet hörs inte';

  @override
  String get warnDndWhy => 'Stör ej tystar allt';

  @override
  String warnBatteryTitle(String pct) {
    return 'Batteri $pct %';
  }

  @override
  String get warnBatteryWhy => 'Vid 8 % får dina kontakter ett meddelande';

  @override
  String get verbAdd => 'Lägg till';

  @override
  String get verbFix => 'Åtgärda';

  @override
  String get verbStop => 'Stoppa';

  @override
  String get sosHoldHint => 'Håll inne 3 s för att be om hjälp';

  @override
  String get holdHint => 'Håll inne';

  @override
  String get sentTitle => 'SOS skickat';

  @override
  String sentReachedOf(String sent, String total) {
    return 'Till $sent av $total kontakter.';
  }

  @override
  String get sentRetryingRest => 'Resten fortsätter jag att försöka nå.';

  @override
  String get sentStatusSent => 'Skickat';

  @override
  String sentStatusRetrying(String time) {
    return 'Ingen täckning, nytt försök om $time';
  }

  @override
  String get sentStatusNotSent => 'Inte skickat';

  @override
  String get sentCopy => 'Kopiera';

  @override
  String get sentAltitude => 'höjd';

  @override
  String get sentAccuracy => 'noggrannhet';

  @override
  String get tileBattery => 'Batteri';

  @override
  String get alarmQuestion => 'Är du okej?';

  @override
  String get alarmWhatFall => 'En hård stöt, sedan stilla.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Du har inte rört dig på $time.';
  }

  @override
  String get alarmWhatManual => 'Du har bett om hjälp.';

  @override
  String get alarmIfNoAnswer =>
      'Om du inte svarar larmar jag dina kontakter om';

  @override
  String get alarmHelpNow => 'Be om hjälp nu';

  @override
  String get alarmImOk => 'Jag är okej';

  @override
  String get alarmSoundsUntil => 'Ringer och vibrerar tills du svarar';

  @override
  String get sentToYourContact => 'Till din kontakt.';

  @override
  String sentToAllContacts(String total) {
    return 'Till dina $total kontakter.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: jag är okej. SOS:et kl. $time är över, ingen hjälp behövs. Inga fler meddelanden kommer.';
  }

  @override
  String get verbImSafe => 'I säkerhet';

  @override
  String get safeDialogTitle => 'Är du i säkerhet?';

  @override
  String get safeDialogBody =>
      'Jag meddelar dina kontakter att du är okej och stoppar positionsmeddelandena.';

  @override
  String get safeDialogConfirm => 'Meddela och stoppa';

  @override
  String get landingQuestion => 'Landade du säkert?';

  @override
  String get landingWhat => 'Du har landat och inte gått iväg.';

  @override
  String get landingWalkHint =>
      'Går du iväg tolkar jag det som att du är okej.';

  @override
  String get alertLandingBody => 'Inget svar efter landningen.';

  @override
  String smsCauseLanding(String time) {
    return 'Inget svar efter landningen kl. $time.';
  }

  @override
  String get settingsLandingTitle => 'Fråga efter landningen (testas)';

  @override
  String get settingsLandingBody =>
      'Efter en flygning frågar den om du är okej om du är stilla eller inte går iväg. Utan svar larmas dina kontakter. Kräver inaktivitetsövervakningen.';

  @override
  String get settingsLandingWindow => 'Tid att svara';

  @override
  String notifAnswerWithin(String time) {
    return 'Svara inom $time, annars larmar jag dina kontakter.';
  }

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDisclaimer => 'Juridisk Friskrivning';

  @override
  String get aboutPrivacy => 'Sekretesspolicy';

  @override
  String get aboutSourceCode => 'Källkod (GitHub)';

  @override
  String get aboutLicenses => 'Programvarulicenser';

  @override
  String get aboutDevelopedBy => 'Utvecklad med ❤️ av Oksigenia';

  @override
  String get dialogClose => 'Stäng';

  @override
  String get permSmsText =>
      'SMS-behörigheter saknas. Appen kan inte skicka larm.';

  @override
  String get phoneLabel => 'Telefon (t.ex. +46...)';

  @override
  String get btnAdd => 'Lägg till';

  @override
  String get noContacts => 'Inga kontakter konfigurerade.';

  @override
  String get inactivityTitle => 'Inaktivitetstid';

  @override
  String get invalidNumberWarning => 'Ogiltigt eller för kort nummer';

  @override
  String get contactMain => 'Huvudkontakt — får även Livespårning';

  @override
  String get inactivitySubtitle => 'Tid utan rörelse innan hjälp tillkallas.';

  @override
  String get dialogPermissionTitle => 'Hur man aktiverar behörigheter';

  @override
  String get dialogPermissionStep1 =>
      '1. Tryck på \'Gå till inställningar\' nedan.';

  @override
  String get dialogPermissionStep2 =>
      '2. På nya skärmen, tryck på de 3 prickarna (⠇) uppe till höger.';

  @override
  String get dialogPermissionStep3 =>
      '3. Välj \'Tillåt begränsade inställningar\' (om synligt).';

  @override
  String get dialogPermissionStep4 => '4. Återgå till denna app.';

  @override
  String get btnGoToSettings => 'Gå till inställningar';

  @override
  String get timerLabel => 'Timer';

  @override
  String get timerSeconds => 'sek';

  @override
  String get permSmsOk => 'SMS-behörighet aktiv';

  @override
  String get permSensorsOk => 'Sensorer aktiva';

  @override
  String get permNotifOk => 'Aviseringar aktiva';

  @override
  String get permSmsMissing => 'SMS-behörighet saknas';

  @override
  String get permSensorsMissing => 'Sensorer saknas';

  @override
  String get permNotifMissing => 'Aviseringar saknas';

  @override
  String get permOverlayMissing => 'Överlagring saknas';

  @override
  String get permDialogTitle => 'Behörighet krävs';

  @override
  String get permSmsHelpTitle => 'SMS Hjälp';

  @override
  String get permGoSettings => 'Gå till Inställningar';

  @override
  String get gpsHelpTitle => 'Om GPS';

  @override
  String get gpsHelpBody =>
      'Noggrannheten beror på telefonens fysiska chip och fri sikt mot himlen.\n\nInomhus, i garage eller tunnlar blockeras satellitsignalen och platsen kan vara ungefärlig eller saknas.\n\nOksigenia kommer alltid att försöka triangulera bästa möjliga position.';

  @override
  String get holdToCancel => 'Håll intryckt för att avbryta';

  @override
  String get statusMonitorStopped => 'Övervakning stoppad.';

  @override
  String get statusScreenSleep => 'Skärmen släcks snart...';

  @override
  String get btnRestartSystem => 'Starta om systemet';

  @override
  String get smsDyingGasp => 'BATTERI <5%. Systemet stängs av. Plats:';

  @override
  String get smsHelpMessage => 'HJÄLP! Jag behöver assistans.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - uppföljning (INTE ett nytt larm):';

  @override
  String get batteryDialogTitle => 'Batteribegränsning';

  @override
  String get btnDisableBatterySaver => 'Inaktivera sparläge';

  @override
  String get batteryDialogBody =>
      'Systemet begränsar batteriet. För att SOS ska fungera i bakgrunden, välj \'Ingen begränsning\' eller \'Optimera inte\'.';

  @override
  String get permBgLocationTitle => 'GPS i bakgrunden';

  @override
  String get bgLocationDialogBody =>
      'När larmet utlöses ligger telefonen oftast i fickan med släckt skärm. För att SOS:et ska skickas med din exakta position i det ögonblicket kräver Android platsnivån \'Tillåt alltid\'.\n\nDin plats lämnar aldrig telefonen: inget internet, inget moln, inga spårare — den färdas bara i SOS-sms:et till dina egna kontakter.\n\nVälj \'Tillåt alltid\' på nästa skärm.';

  @override
  String get whyPermsBgLocation =>
      'Hämtar din GPS-position när skärmen är släckt eller appen är i bakgrunden — precis när ett SOS utlöses. Platsen skickas endast i SOS-sms:et till dina kontakter; den lämnar aldrig telefonen på annat sätt.';

  @override
  String get btnEnableBgLocation => 'Tillåt alltid';

  @override
  String get permLocMissing => 'Platsbehörighet saknas';

  @override
  String get slideStopSystem => 'Håll inne för att stoppa allt';

  @override
  String get onboardingTitle => 'Konfigurera ditt säkerhetssystem';

  @override
  String get onboardingSubtitle =>
      'Dessa behörigheter är nödvändiga för att Oksigenia SOS ska kunna skydda dig i fält.';

  @override
  String get onboardingGrant => 'Bevilja';

  @override
  String get onboardingGranted => 'Beviljad ✓';

  @override
  String get onboardingNext => 'Fortsätt';

  @override
  String get onboardingFinish => 'Klart — öppna appen';

  @override
  String get onboardingMandatory => 'Krävs för att aktivera övervakning';

  @override
  String get onboardingSkip => 'Hoppa över';

  @override
  String get fullScreenIntentTitle => 'Larm på låsskärmen';

  @override
  String get fullScreenIntentBody =>
      'Tillåter larmet att visas ovanpå låsskärmen. Utan detta låter larmet men skärmen vaknar inte. På Android 14+: Inställningar → Appar → Oksigenia SOS → Helskärmsaviseringar.';

  @override
  String get btnEnableFullScreenIntent => 'Aktivera';

  @override
  String get pauseMonitoringSheet =>
      'Pausa all övervakning i… (återupptas av sig själv)';

  @override
  String get pauseTitle => 'Övervakning pausad';

  @override
  String get pauseResumeNow => 'Återuppta nu';

  @override
  String get pauseResumedMsg => 'Övervakning återupptagen';

  @override
  String get pauseHoldHint => 'Håll för att pausa';

  @override
  String get pauseSec5 => '5 sekunder';

  @override
  String get liveTrackingTitle => 'Livespårning';

  @override
  String get liveTrackingSubtitle =>
      'Skickar din GPS-position via SMS med jämna intervall.';

  @override
  String get liveTrackingInterval => 'Sändningsintervall';

  @override
  String get liveTrackingShutdownReminder => 'Avstängningspåminnelse';

  @override
  String get liveTrackingNoReminder => '❌ Ingen påminnelse';

  @override
  String get liveTrackingReminder2h => '⏰ Efter 2 timmar';

  @override
  String get liveTrackingReminder3h => '⏰ Efter 3 timmar';

  @override
  String get liveTrackingReminder4h => '⏰ Efter 4 timmar';

  @override
  String get liveTrackingReminder5h => '⏰ Efter 5 timmar';

  @override
  String get liveTrackingLegalTitle => '⚠️ SMS-kostnader';

  @override
  String get liveTrackingLegalBody =>
      'Livespårning skickar ett SMS per intervall till din primära kontakt. Din operatörs taxor gäller. Du är ensam ansvarig för alla meddelandekostnader.';

  @override
  String get liveTrackingActivate => 'Aktivera spårning';

  @override
  String get liveTrackingDeactivate => 'Inaktivera';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Nästa uppdatering om $time';
  }

  @override
  String get liveTrackingCardTitle => 'Livespårning Aktiv';

  @override
  String get liveTrackingPausedSOS => 'Pausad — SOS aktiv';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Testläge: Livespårning skickar var $time.';
  }

  @override
  String get selectLanguage => 'Välj språk';

  @override
  String get whyPermsTitle => 'Varför dessa behörigheter?';

  @override
  String get whyPermsSms =>
      'Skickar nödmeddelanden via SMS till dina kontakter. Fungerar utan internet.';

  @override
  String get whyPermsLocation =>
      'Inkluderar GPS-koordinater i larmet så att räddare vet exakt var du är.';

  @override
  String get whyPermsNotifications =>
      'Visar övervakningsstatus och låter dig avbryta falskt larm från låsskärmen.';

  @override
  String get whyPermsActivity =>
      'Identifierar rörelsemönster för att undvika falsklarm vid gång eller löpning.';

  @override
  String get whyPermsSensors =>
      'Läser accelerometern för att upptäcka G-kraften vid ett fall.';

  @override
  String get whyPermsBattery =>
      'Hindrar Android från att avsluta appen under bakgrundsövervakning.';

  @override
  String get whyPermsFullScreen =>
      'Visar larmet över låsskärmen så att du kan svara utan att låsa upp.';

  @override
  String get sentinelGreen => 'System aktivt';

  @override
  String get sentinelYellow => 'Stöt upptäckt. Analyserar…';

  @override
  String get sentinelOrange => 'Larm omedelbart förestående!';

  @override
  String get sentinelRed => 'Larm aktivt';

  @override
  String get activityProfileTitle => 'Aktivitetsprofil';

  @override
  String get activityProfileSubtitle =>
      'Välj den aktivitet som liknar din mest: den avgör vilken stöt som räknas som ett fall och hur länge det dröjer innan larmet.';

  @override
  String get profileTrekking => 'Trekking / Vandring';

  @override
  String get profileTrekkingDesc =>
      'Standard. Vandring utomhus med telefonen i ficka eller ryggsäck. Balanserad känslighet.';

  @override
  String get profileRunning => 'Löpning (väg)';

  @override
  String get profileRunningDesc =>
      'Löpning på asfalt eller hård beläggning. Högre stöttröskel (10G) och adaptiv kadensdetektor — hanterar löpningens ihållande horisontella G-regim som bryter standardkadensdetektorn.';

  @override
  String get profileTrailMtb => 'Trail / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Högre tröskel för stötar och mer tolerant kadens — den ständiga vibrationen på ojämn terräng skulle annars utlösa falska larm.';

  @override
  String get profileMountaineering => 'Bergsklättring';

  @override
  String get profileMountaineeringDesc =>
      'Samma bas som trekking med ett förlängt observationsfönster på 90 sekunder för långsam återhämtning i teknisk terräng.';

  @override
  String get profileParagliding => 'Skärmflygning';

  @override
  String get profileParaglidingDesc =>
      'Automatisk falldetektering är avstängd — accelerometern kan inte tillförlitligt skilja flygmanövrer från ett verkligt fall. Manuellt SOS och inaktivitetsmonitor förblir aktiva.';

  @override
  String get profileKayak => 'Kajak / Vattensport';

  @override
  String get profileKayakDesc =>
      'Automatisk falldetektering är avstängd — vatten dämpar stötar och flytrörelser är inte informativa. Använd inaktivitetsmonitor och manuellt SOS.';

  @override
  String get profileEquitation => 'Ridning';

  @override
  String get profileEquitationDesc =>
      'Automatisk falldetektering är avstängd — hästens kadens (trav, galopp) stör detektorn för mänsklig gång. Inaktivitetsmonitor och manuellt SOS skyddar under ritten.';

  @override
  String get profileProfessional => 'Professionell / Räddning';

  @override
  String get profileProfessionalDesc =>
      'Förlängt observationsfönster på 120 sekunder för avancerad operativ användning där återhämtning efter ett fall kan överskrida standardtidsgränserna.';

  @override
  String get homeAlertSensorPermDenied => 'Sensorbehörighet nekad';

  @override
  String get homeConfirmTitleImpact => 'Stötdetektering';

  @override
  String get homeConfirmTitleObservation => 'Observation';

  @override
  String get homeConfirmTitleGps => 'GPS-intervall';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'På, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Av';

  @override
  String get homeProfileNoFallWarning =>
      'Denna profil upptäcker inte fall. Slå på Inaktivitetsmonitorn; SOS-knappen fungerar alltid.';

  @override
  String get homeActionApply => 'Tillämpa';

  @override
  String get smsBeaconDistance => 'från SOS-punkten.';

  @override
  String get homeBeaconBanner =>
      'Skickar platsuppdateringar till din kontakt efter SOS — tryck för att stoppa';

  @override
  String get beaconStopped => 'Rörelseaviseringar stoppade';

  @override
  String get smsLimitBanner =>
      'För låg SMS-gräns: ditt SOS kanske inte skickas';

  @override
  String get smsLimitTitle => 'Androids SMS-gräns är för låg';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Den här telefonen begär bekräftelse när en app skickar fler än $limit SMS på kort tid. Ditt SOS behöver $needed ($parts per kontakt): om ingen bekräftar skickas inte allt.\n\nHöj gränsen till minst $needed (i LineageOS: Trust → Gräns för SMS-meddelande) och starta om telefonen för säkerhets skull: på vissa telefoner gäller ändringen först efter en omstart. Eller använd färre kontakter eller ett kortare anpassat meddelande.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Den här telefonen begär bekräftelse innan en app skickar något SMS (\'Bekräfta alltid\'): om ingen bekräftar skickas inte ditt SOS.\n\nVälj en gräns på minst $needed (i LineageOS: Trust → Gräns för SMS-meddelande) och starta om telefonen för säkerhets skull: på vissa telefoner gäller ändringen först efter en omstart.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Inte skyddad — den här profilen upptäcker inte fall. Slå på Inaktivitetsmonitorn.';

  @override
  String get homeFallUnavailable => 'Inte tillgängligt i den här profilen';

  @override
  String homeAlertPaused(String time) {
    return 'Pausad till $time';
  }

  @override
  String get a11ySosHint => 'Håll in i 3 sekunder för att larma dina kontakter';

  @override
  String get a11ySosLongPress => 'skicka ett SOS';

  @override
  String get a11ySosCountdown =>
      'SOS om 3 sekunder. Dubbeltryck för att avbryta.';

  @override
  String get a11yStopLabel => 'Stäng av Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Håll in i 2 sekunder. Stoppar all övervakning och stänger appen.';

  @override
  String get a11yStopLongPress => 'stoppa övervakningen och stänga appen';

  @override
  String get a11yStopCountdown =>
      'Stängs av om 2 sekunder. Dubbeltryck för att avbryta.';

  @override
  String get a11yAlarmCancelHint =>
      'Håll in i 2 sekunder för att avbryta larmet';

  @override
  String get a11yAlarmCancelLongPress => 'avbryta larmet';

  @override
  String get a11yAlarmCancelCountdown =>
      'Larmet avbryts om 2 sekunder. Dubbeltryck för att behålla det.';

  @override
  String get a11yMotionOk => 'Rörelsesensor aktiv';

  @override
  String get a11yMotionOff => 'Rörelsesensor inte tillåten';

  @override
  String a11yBattery(int level) {
    return 'Batteri $level %';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Batteri $level %, begränsat av Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS-noggrannhet $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: ingen position än';

  @override
  String get a11yAddContact => 'Lägg till kontakt';

  @override
  String a11yDeleteContact(String number) {
    return 'Ta bort $number';
  }

  @override
  String get a11yStopTracking => 'Stoppa livespårning';

  @override
  String get contactCheckTitle => 'Stämmer landsnumret?';

  @override
  String contactCheckBody(String number) {
    return 'Ditt SOS skickas till $number. Om landsnumret är fel, skriv numret med + och landsnummer.';
  }

  @override
  String get contactCheckSave => 'Ja, spara';

  @override
  String get contactCheckEdit => 'Rätta';

  @override
  String get onboardingPermLocation => 'GPS / Plats';

  @override
  String get onboardingPermNotifications => 'Aviseringar';

  @override
  String get onboardingPermActivity => 'Fysisk aktivitet';

  @override
  String get onboardingPermSensors => 'Rörelsesensorer';

  @override
  String get onboardingSettingsLocation => 'Plats';

  @override
  String get onboardingSettingsSensors => 'Sensorer';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Inställningar → Appar → Oksigenia SOS → Behörigheter → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Steg 1 klart: Android har visat sitt säkerhetsmeddelande.';

  @override
  String get onboardingSmsStep2 => '2. Öppna Inställningar (knappen nedan).';

  @override
  String get onboardingSmsStep3 =>
      '3. Tryck på ⋮ (uppe till höger) → \'Tillåt begränsade inställningar\' → pinkod.';

  @override
  String get onboardingSmsStep4 => '4. Behörigheter → SMS → Tillåt.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: jag ger mig av kl. $start och är tillbaka kl. $back. Om du inte har hört av mig kl. $deadline, ring $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Rutt: $note';
  }

  @override
  String get smsPlanStartPoint => 'Jag startar här:';

  @override
  String get smsPlanNoFix => 'Ingen GPS-position vid start.';

  @override
  String get smsPlanBack => 'OKSIGENIA: jag är tillbaka och mår bra.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: jag blir sen, nu tillbaka kl. $back. Om du inte har hört av mig kl. $deadline, ring $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Inte tillbaka: jag skulle vara tillbaka kl. $time.';
  }

  @override
  String get alertOverdueBody =>
      'Du har inte kommit tillbaka från din turplan.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Du skulle vara tillbaka kl. $time';
  }

  @override
  String get planReminderTitle => 'Är du tillbaka?';

  @override
  String planReminderBody(String time) {
    return 'Svara före kl. $time, annars larmar jag dina kontakter.';
  }

  @override
  String planCardBack(String time) {
    return 'Tillbaka kl. $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Annars larmar jag dina kontakter kl. $time';
  }

  @override
  String get planBack => 'Jag är tillbaka';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Turplan';

  @override
  String get planRowSub => 'Dina kontakter vet när du är tillbaka';

  @override
  String get planRowAction => 'Förbered';

  @override
  String planOverdueTitle(String time) {
    return 'Är du tillbaka? Du skulle komma kl. $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Jag larmar dina kontakter kl. $time, om $left';
  }

  @override
  String get planSnoozedTitle => 'Du mår bra, men du är inte tillbaka än';

  @override
  String planSnoozedAsk(String time) {
    return 'Jag frågar dig igen kl. $time';
  }

  @override
  String get planSentOne => 'Skickat till din kontakt';

  @override
  String planSentAll(String count) {
    return 'Skickat till dina $count kontakter';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Skickat till $sent av $total. Jag fortsätter försöka med de andra';
  }

  @override
  String get planSentNone =>
      'Dina kontakter har det inte än: jag fortsätter försöka';

  @override
  String get planLate => 'Jag blir sen';

  @override
  String get planLateTitle => 'Hur mycket senare?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, tillbaka kl. $time';
  }

  @override
  String get planDetailCalm =>
      'Planen gäller redan i din telefon: om du inte kommer tillbaka går larmet ändå.';

  @override
  String get planEnded => 'Planen avslutad. Jag har sagt att du mår bra';

  @override
  String get planEndedNoSignal =>
      'Planen avslutad. Jag säger det så fort det finns täckning';

  @override
  String get planEndedNotSent =>
      'Planen avslutad. Dina kontakter fick den aldrig.';

  @override
  String get planStopTitle => 'Du har en turplan igång';

  @override
  String get planStopBody =>
      'Om du stoppar nu vet dina kontakter inte att du är tillbaka.';

  @override
  String get planStopBack => 'Jag är tillbaka: meddela och stoppa';

  @override
  String get planScreenTitle => 'Turplan';

  @override
  String get planBackAtLabel => 'Tillbaka kl.';

  @override
  String planIn(String time) {
    return 'om $time';
  }

  @override
  String get planDeadlineLabel => 'Om jag inte är tillbaka, larm kl.';

  @override
  String get planRouteLabel => 'Rutt (valfritt)';

  @override
  String get planRouteHint => 'Kebnekaise via västra leden';

  @override
  String get planWhoLabel => 'Till vem';

  @override
  String get planNoContacts => 'Lägg först till en nödkontakt.';

  @override
  String get planNoneChosen => 'Välj minst en kontakt';

  @override
  String get planWhatTheyGet => 'Det här får de';

  @override
  String planSmsCount(int count) {
    return '$count sms';
  }

  @override
  String get planSend => 'Skicka planen';

  @override
  String get planSending => 'Skickar…';

  @override
  String get afterOkTitle => 'Okej, jag håller fortfarande vakt';

  @override
  String get afterOkNobody => 'Dina kontakter har inte fått något.';

  @override
  String get afterOkHeading =>
      'Så att larmet inte går igen under det här stoppet';

  @override
  String afterOkPause(String time) {
    return 'Pausa $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Återupptas av sig själv kl. $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Byt till $time';
  }

  @override
  String get afterOkLongerDetail => 'Från och med nu, tills du ändrar det';

  @override
  String get afterOkKeep => 'Låt det vara';

  @override
  String afterOkKeepDetail(String time) {
    return 'Förblir $time';
  }

  @override
  String get afterOkAutoClose =>
      'Om du inte väljer något förblir allt som det är.';
}
