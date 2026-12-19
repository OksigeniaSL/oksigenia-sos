// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Beschermd';

  @override
  String get statusConnecting => 'Verbinden met satellieten...';

  @override
  String get statusLocationFixed => 'Locatie vastgesteld';

  @override
  String get statusSent => 'Alarm succesvol verzonden.';

  @override
  String get alarmSendingNow => 'Alarm wordt verzonden…';

  @override
  String get alarmSendFailed => 'SOS niet verzonden';

  @override
  String get btnRetry => 'Opnieuw proberen';

  @override
  String get statusSendFailed => '⚠️ SOS niet verzonden';

  @override
  String get statusSendFailedBody =>
      'Er kon geen sms worden verzonden. Controleer bereik en contacten en probeer opnieuw.';

  @override
  String get statusSendRetrying =>
      'Nog niet alle contacten hebben het ontvangen (geen bereik?). Wordt automatisch opnieuw geprobeerd.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Hervat over $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVE TRACKING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ ALLES GOED — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alarm verzonden naar $sent van $total contacten';
  }

  @override
  String get sentBeaconInfo =>
      'Als je meer dan 300 m beweegt, wordt je nieuwe locatie naar je contacten gestuurd.';

  @override
  String get sentStopExplain =>
      'De knop hieronder stopt de locatie-updates en de openstaande nieuwe pogingen. Druk er pas op als je veilig bent.';

  @override
  String get btnSafeStop => 'Ik ben veilig: laten weten en stoppen';

  @override
  String statusError(Object error) {
    return 'Fout: $error';
  }

  @override
  String get menuWeb => 'Officiële Website';

  @override
  String get menuSupport => 'Technische Ondersteuning';

  @override
  String get menuLanguages => 'Taal';

  @override
  String get menuSettings => 'Instellingen';

  @override
  String get menuPrivacy => 'Privacy & Juridisch';

  @override
  String get menuDonate => 'Doneren';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *OKSIGENIA ALERT* 🆘\n\nIk heb dringend hulp nodig.\n📍 Locatie: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'SOS Instellingen';

  @override
  String get settingsLabel => 'Noodtelefoon';

  @override
  String get settingsHint => 'Bijv: +31 6 12345678';

  @override
  String get settingsSave => 'Opslaan';

  @override
  String get settingsSavedMsg => 'Contact succesvol opgeslagen';

  @override
  String get errorNoContact => '⚠️ Configureer eerst een contact!';

  @override
  String get autoModeLabel => 'Valdetectie';

  @override
  String get autoModeDescription => 'Bewaakt zware schokken.';

  @override
  String get inactivityModeLabel => 'Inactiviteitsmonitor';

  @override
  String get inactivityModeDescription =>
      'Waarschuwt als er geen beweging wordt gedetecteerd.';

  @override
  String get alertFallDetected => 'Schok gedetecteerd!';

  @override
  String get alertFallBody => 'Zware val gedetecteerd. Ben je in orde?';

  @override
  String get alertInactivityDetected => 'Inactiviteit gedetecteerd!';

  @override
  String get alertInactivityBody =>
      'Geen beweging gedetecteerd. Ben je in orde?';

  @override
  String get btnImOkay => 'Ik ben oké';

  @override
  String get disclaimerTitle => '⚠️ Juridische kennisgeving & privacy';

  @override
  String get disclaimerText =>
      'Oksigenia SOS is een hulpmiddel, geen vervanging voor professionele hulpdiensten. De werking hangt af van externe factoren: batterij, GPS-signaal en mobiel bereik.\n\nDoor deze app te activeren, accepteert u dat de software \'as is\' wordt geleverd en ontheft u de ontwikkelaars van wettelijke aansprakelijkheid voor technische storingen. U bent verantwoordelijk voor uw eigen veiligheid.\n\nSMS-kosten: Alle berichtkosten zijn de verantwoordelijkheid van de gebruiker volgens de tarieven van de provider. Oksigenia dekt of berekent deze kosten niet.';

  @override
  String get btnAccept => 'Ik accepteer het risico';

  @override
  String get btnDecline => 'Afsluiten';

  @override
  String get privacyTitle => 'Voorwaarden & Privacy';

  @override
  String get privacyPolicyContent =>
      'Privacybeleid & voorwaarden\n\n1. Geen gegevensverzameling\nOksigenia SOS werkt lokaal. We uploaden geen gegevens naar de cloud en verkopen uw informatie niet.\n\n2. Toestemmingen\n- Locatie: Voor coördinaten in geval van alarm.\n- SMS: Uitsluitend om het noodbericht te verzenden.\n\n3. Beperking van aansprakelijkheid\nApp geleverd \'as is\'. Wij zijn niet verantwoordelijk voor dekkings- of hardwarestoringen.';

  @override
  String get advSettingsTitle => 'Geavanceerde Functies';

  @override
  String get advSettingsSubtitle => 'Multi-contact, GPS Tracking...';

  @override
  String get dialogCommunityTitle => '💎 Oksigenia Gemeenschap';

  @override
  String get dialogCommunityBody => 'Dit is de Community-versie (Gratis).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Abonneer op PRO om meerdere contacten en real-time tracking te ontgrendelen.';

  @override
  String get btnDonate => 'Koop een koffie voor ons ☕';

  @override
  String get btnSubscribe => 'Abonneren';

  @override
  String get btnClose => 'Sluiten';

  @override
  String get permSmsTitle => 'Gevaar! SMS-toestemming geblokkeerd';

  @override
  String get permSmsBody =>
      'App kan geen alarmen verzenden, zelfs met opgeslagen contacten.';

  @override
  String get permSmsButton => 'SMS inschakelen in Instellingen';

  @override
  String get restrictedSettingsTitle => 'Beperkte Instellingen';

  @override
  String get restrictedSettingsBody =>
      'Android heeft deze toestemming beperkt omdat de app handmatig is geïnstalleerd.';

  @override
  String get contactsTitle => 'Noodcontacten';

  @override
  String get contactsSubtitle => 'De eerste (Hoofd) ontvangt GPS-tracking.';

  @override
  String get contactsAddHint => 'Nummer toevoegen';

  @override
  String get contactsEmpty => '⚠️ Geen contacten. Alarm wordt niet verzonden.';

  @override
  String get messageTitle => 'Aangepast Bericht';

  @override
  String get messageSubtitle => 'Verzonden vóór de coördinaten.';

  @override
  String get messageHint => 'Bijv: Diabeet. Noordelijke route...';

  @override
  String get trackingTitle => 'GPS Tracking';

  @override
  String get trackingSubtitle =>
      'Stuurt positie naar Hoofdcontact elke X tijd.';

  @override
  String get trackOff => '❌ Uitgeschakeld';

  @override
  String get track30 => '⏱️ Elke 30 min';

  @override
  String get track60 => '⏱️ Elk uur';

  @override
  String get track120 => '⏱️ Elke 2 uur';

  @override
  String get inactivityTimeTitle => 'Tijd voor Alarm';

  @override
  String get inactivityTimeSubtitle => 'Hoe lang zonder beweging voor alarm?';

  @override
  String get ina30s => '🧪 30 sec (testmodus)';

  @override
  String get ina1h => '⏱️ 1 uur (Aanbevolen)';

  @override
  String get ina2h => '⏱️ 2 uur (Lange pauze)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Met een korte tijd kan het alarm afgaan tijdens een pauze of als je telefoon stil in je rugzak ligt. Het klinkt 30 s voordat je contacten worden gewaarschuwd, zodat je het kunt stoppen.';

  @override
  String get testModeWarning => 'Testmodus: het alarm gaat over 30 s af.';

  @override
  String get toastHoldToSOS => 'Houd knop ingedrukt voor SOS';

  @override
  String get donateDialogTitle => '💎 Steun het Project';

  @override
  String get donateDialogBody =>
      'Deze app is gratis en open source. Als het je veilig houdt, koop een koffie voor ons.';

  @override
  String get donateBtn => 'Doneren via PayPal';

  @override
  String get donateClose => 'Sluiten';

  @override
  String get alertSendingIn => 'Ik waarschuw je contacten over';

  @override
  String get alertCancel => 'Annuleren';

  @override
  String get warningKeepAlive =>
      'Laat de app op de achtergrond open. Als je de app uit de recente apps wegveegt, kan de bescherming stoppen.';

  @override
  String get aboutTitle => 'Over';

  @override
  String get menuShareLog => 'Logboek delen';

  @override
  String get menuShareLogSubtitle =>
      'Om een probleem te melden. Telefoonnummers verborgen, posities afgerond op ongeveer 100 m.';

  @override
  String get shareLogEmpty => 'Er is nog geen logboek.';

  @override
  String get shadowModeTitle => 'Opnamemodus (bèta)';

  @override
  String get shadowModeBody =>
      'Noteert stoten boven 4 G en hoe ze aflopen, met de sensorgegevens, om de valdetectie af te stellen, ook bij Paardrijden, dat die nog niet heeft. En elke 2 s of de telefoon beweegt en hoe snel je gaat, om de inactiviteit af te stellen. Bij Paragliden noteert hij de vlucht: start, landing en of hij het gevraagd zou hebben (zet de Inactiviteitsmonitor aan). Gaat nooit af en verandert het alarm niet. Gebruikt de gps, iets meer batterij en tot 25 MB. Wordt verstuurd met ‘Logboek delen’.';

  @override
  String get homeAlertDndSilent =>
      '‘Niet storen’ zet alles stil: het alarm gaat niet af. Tik om dit op te lossen.';

  @override
  String get dndDialogTitle => 'Het alarm kan niet afgaan';

  @override
  String get dndDialogBody =>
      '‘Niet storen’ staat op totale stilte (of op een modus die geen alarmen doorlaat). Android legt dan elk alarm, de trilling en het scherm stil. De SOS-sms gaat na het aftellen toch weg, en de zaklamp knippert tijdens het alarm. Laat alarmen door in de instellingen van ‘Niet storen’.';

  @override
  String get dndOpenSettings => 'Instellingen van ‘Niet storen’';

  @override
  String get dndAllowAccess => 'Het alarm doorlaten';

  @override
  String get dndAccessExplain =>
      'Op deze Android-versie kan de app ‘Niet storen’ omzeilen zolang het alarm klinkt, als je de app toegang tot ‘Niet storen’ geeft.';

  @override
  String get backstopTitle => 'Oksigenia SOS bewaakt niet meer';

  @override
  String get backstopBody =>
      'Android heeft de app gesloten. Open hem om weer beschermd te zijn.';

  @override
  String get keepAliveTitle => 'Voorkomen dat Android hem sluit';

  @override
  String get keepAliveIntro =>
      'Sommige telefoons sluiten apps op de achtergrond, ook met een onbeperkte batterij, en de bescherming stopt zonder waarschuwing.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Instellingen › Batterij › Limieten voor achtergrondgebruik › ‘Apps die nooit in slaapstand gaan’ en voeg Oksigenia SOS toe. Bij de batterij van de app: ‘Onbeperkt’.';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi en POCO: zet ‘Automatisch starten’ aan, zet de batterijbesparing op ‘Geen beperkingen’ en zet hem vast met het slotje bij Recent.';

  @override
  String get keepAliveHuawei =>
      'Huawei en Honor: beheer hem bij ‘App starten’ handmatig met de drie schakelaars aan, en zet hem vast met het slotje bij Recent.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme en OnePlus: sta automatisch starten en activiteit op de achtergrond toe, en optimaliseer de batterij niet. Controleer het na elke update.';

  @override
  String get keepAliveOther =>
      'Bij de batterij van de app: ‘Onbeperkt’. Gebruik je extreme batterijbesparing, voeg hem dan toe aan de essentiële apps.';

  @override
  String get keepAliveOpenSettings => 'Instellingen openen';

  @override
  String get keepAliveUnusedOff =>
      'Android kan hem pauzeren en zijn rechten afnemen als je hem maandenlang niet opent.';

  @override
  String get keepAliveUnusedOk =>
      'Android pauzeert hem niet, ook als je hem niet opent.';

  @override
  String get keepAliveUnusedFix => 'Voorkomen';

  @override
  String get homeAlertUnusedPause =>
      'Android kan Oksigenia pauzeren als je hem maandenlang niet opent. Tik om dit te voorkomen.';

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'Geen sensor';

  @override
  String get gpsSearching => 'Zoeken…';

  @override
  String get gpsNoPermission => 'Geen toestemming';

  @override
  String smsCauseFall(String time) {
    return 'Mogelijke val om $time, alarm niet geannuleerd.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Geen beweging sinds $time, alarm niet geannuleerd.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Ik heb om $time op SOS gedrukt.';
  }

  @override
  String smsOldFix(String time) {
    return 'Positie van $time, niet actueel:';
  }

  @override
  String get smsNoFix => 'Nog geen GPS-positie: die volgt zodra ik er een heb.';

  @override
  String get smsWhatToDo =>
      'Bel me. Als ik niet opneem, bel de hulpdiensten en geef deze coördinaten.';

  @override
  String get smsWhatToDoNoFix =>
      'Bel me. Als ik niet opneem, bel de hulpdiensten.';

  @override
  String get smsTestHeader =>
      'TEST van Oksigenia SOS, GEEN noodgeval: bel niemand. Een echt alarm ziet er zo uit:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: batterij op $pct%, mijn telefoon gaat zo uit en bewaakt me dan niet meer. Geen SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Laatste positie $time:';
  }

  @override
  String get smsNoPosition => 'Geen GPS-positie.';

  @override
  String get sentYourPosition => 'Je positie';

  @override
  String sentPositionFrom(String time) {
    return 'Je positie om $time';
  }

  @override
  String get sentCoordinatesCopied => 'Coördinaten gekopieerd';

  @override
  String sentCallNumber(String number) {
    return '$number bellen';
  }

  @override
  String get welcomeDialogTitle => 'Je contact inlichten';

  @override
  String welcomeDialogBody(String number) {
    return '$number een sms sturen die uitlegt wat er binnenkomt als er een alarm afgaat, en wat te doen?';
  }

  @override
  String get welcomeSend => 'Versturen';

  @override
  String get welcomeLater => 'Niet nu';

  @override
  String get welcomeSent => 'Bericht verstuurd';

  @override
  String get welcomeFailed => 'Het bericht kon niet worden verstuurd';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: ik heb je als noodcontact ingesteld. Als ik val en niet beweeg, of op SOS druk, krijg je een sms die begint met SOS OKSIGENIA, met mijn positie. Bel me dan; als ik niet opneem, bel de hulpdiensten en geef de coördinaten. Je hoeft niet te antwoorden.';

  @override
  String get bandProtected => 'Beschermd';

  @override
  String get bandPaused => 'Gepauzeerd';

  @override
  String get bandUnprotected => 'Niet beschermd';

  @override
  String bandResumesAt(String time) {
    return 'Gaat om $time vanzelf verder';
  }

  @override
  String get bandTurnOn => 'Zet Vallen of Inactiviteit aan';

  @override
  String get modeFalls => 'Vallen';

  @override
  String modeInactivity(String time) {
    return '$time inactiviteit';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Vallen en $time inactiviteit';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, klap van $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return '$time niet bewegen';
  }

  @override
  String get warnNoContactTitle => 'Niemand krijgt de SOS';

  @override
  String get warnNoContactWhy => 'Er is geen contact';

  @override
  String get warnDndTitle => 'Het alarm gaat niet af';

  @override
  String get warnDndWhy => '‘Niet storen’ zet alles op stil';

  @override
  String warnBatteryTitle(String pct) {
    return 'Batterij op $pct%';
  }

  @override
  String get warnBatteryWhy => 'Bij 8% krijgen je contacten een bericht';

  @override
  String get verbAdd => 'Toevoegen';

  @override
  String get verbFix => 'Oplossen';

  @override
  String get verbStop => 'Stoppen';

  @override
  String get sosHoldHint => 'Houd 3 s ingedrukt om hulp te vragen';

  @override
  String get holdHint => 'Ingedrukt houden';

  @override
  String get sentTitle => 'SOS verstuurd';

  @override
  String sentReachedOf(String sent, String total) {
    return 'Naar $sent van $total contacten.';
  }

  @override
  String get sentRetryingRest => 'De rest blijf ik proberen.';

  @override
  String get sentStatusSent => 'Verstuurd';

  @override
  String sentStatusRetrying(String time) {
    return 'Geen bereik, nieuwe poging over $time';
  }

  @override
  String get sentStatusNotSent => 'Niet verstuurd';

  @override
  String get sentCopy => 'Kopiëren';

  @override
  String get sentAltitude => 'hoogte';

  @override
  String get sentAccuracy => 'nauwkeurigheid';

  @override
  String get tileBattery => 'Batterij';

  @override
  String get alarmQuestion => 'Gaat het goed?';

  @override
  String get alarmWhatFall => 'Een harde klap, daarna geen beweging.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Je hebt $time niet bewogen.';
  }

  @override
  String get alarmWhatManual => 'Je hebt om hulp gevraagd.';

  @override
  String get alarmIfNoAnswer =>
      'Als je niet reageert, waarschuw ik je contacten over';

  @override
  String get alarmHelpNow => 'Nu hulp vragen';

  @override
  String get alarmImOk => 'Het gaat goed';

  @override
  String get alarmSoundsUntil => 'Gaat af en trilt tot je reageert';

  @override
  String get sentToYourContact => 'Naar je contact.';

  @override
  String sentToAllContacts(String total) {
    return 'Naar je $total contacten.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: het gaat goed met me. De SOS van $time is voorbij, geen hulp nodig. Er komen geen berichten meer.';
  }

  @override
  String get verbImSafe => 'Ik ben veilig';

  @override
  String get safeDialogTitle => 'Ben je veilig?';

  @override
  String get safeDialogBody =>
      'Ik laat je contacten weten dat het goed gaat en stop de positieberichten.';

  @override
  String get safeDialogConfirm => 'Laten weten en stoppen';

  @override
  String get landingQuestion => 'Ben je goed geland?';

  @override
  String get landingWhat => 'Je bent geland en niet weggelopen.';

  @override
  String get landingWalkHint =>
      'Als je wegloopt, ga ik ervan uit dat het goed is.';

  @override
  String get alertLandingBody => 'Geen reactie na de landing.';

  @override
  String smsCauseLanding(String time) {
    return 'Geen reactie na de landing om $time.';
  }

  @override
  String get settingsLandingTitle => 'Vragen na de landing (testfase)';

  @override
  String get settingsLandingBody =>
      'Na een vlucht vraagt het of alles goed is als je stil blijft of niet wegloopt. Zonder antwoord waarschuwt het je contacten. Vereist de inactiviteitsmonitor.';

  @override
  String get settingsLandingWindow => 'Tijd om te reageren';

  @override
  String notifAnswerWithin(String time) {
    return 'Reageer binnen $time of ik waarschuw je contacten.';
  }

  @override
  String get aboutVersion => 'Versie';

  @override
  String get aboutDisclaimer => 'Juridische Disclaimer';

  @override
  String get aboutPrivacy => 'Privacybeleid';

  @override
  String get aboutSourceCode => 'Broncode (GitHub)';

  @override
  String get aboutLicenses => 'Softwarelicenties';

  @override
  String get aboutDevelopedBy => 'Ontwikkeld met ❤️ door Oksigenia';

  @override
  String get dialogClose => 'Sluiten';

  @override
  String get permSmsText =>
      'SMS-toestemmingen ontbreken. App kan geen alarmen verzenden.';

  @override
  String get phoneLabel => 'Telefoon (bijv. +31...)';

  @override
  String get btnAdd => 'Toevoegen';

  @override
  String get noContacts => 'Geen contacten geconfigureerd.';

  @override
  String get inactivityTitle => 'Inactiviteitstijd';

  @override
  String get invalidNumberWarning => 'Ongeldig of te kort nummer';

  @override
  String get contactMain => 'Hoofdcontact — ontvangt ook Live Tracking';

  @override
  String get inactivitySubtitle =>
      'Tijd zonder beweging voordat hulp wordt ingeroepen.';

  @override
  String get dialogPermissionTitle => 'Hoe toestemmingen in te schakelen';

  @override
  String get dialogPermissionStep1 =>
      '1. Tik hieronder op \'Ga naar instellingen\'.';

  @override
  String get dialogPermissionStep2 =>
      '2. Tik op het nieuwe scherm op de 3 puntjes (⠇) rechtsboven.';

  @override
  String get dialogPermissionStep3 =>
      '3. Selecteer \'Beperkte instellingen toestaan\' (indien zichtbaar).';

  @override
  String get dialogPermissionStep4 => '4. Keer terug naar deze app.';

  @override
  String get btnGoToSettings => 'Ga naar instellingen';

  @override
  String get timerLabel => 'Timer';

  @override
  String get timerSeconds => 'sec';

  @override
  String get permSmsOk => 'SMS-toestemming actief';

  @override
  String get permSensorsOk => 'Sensoren actief';

  @override
  String get permNotifOk => 'Meldingen actief';

  @override
  String get permSmsMissing => 'SMS-toestemming ontbreekt';

  @override
  String get permSensorsMissing => 'Sensoren ontbreken';

  @override
  String get permNotifMissing => 'Meldingen ontbreken';

  @override
  String get permOverlayMissing => 'Overlay ontbreekt';

  @override
  String get permDialogTitle => 'Toestemming vereist';

  @override
  String get permSmsHelpTitle => 'SMS Hulp';

  @override
  String get permGoSettings => 'Ga naar Instellingen';

  @override
  String get gpsHelpTitle => 'Over GPS';

  @override
  String get gpsHelpBody =>
      'De nauwkeurigheid hangt af van de fysieke chip in uw telefoon en direct zicht op de hemel.\n\nBinnenshuis, in garages of tunnels wordt het satellietsignaal geblokkeerd en kan de locatie onnauwkeurig of niet beschikbaar zijn.\n\nOksigenia zal altijd proberen de best mogelijke positie te bepalen.';

  @override
  String get holdToCancel => 'Ingedrukt houden om te annuleren';

  @override
  String get statusMonitorStopped => 'Monitor gestopt.';

  @override
  String get statusScreenSleep => 'Scherm gaat uit...';

  @override
  String get btnRestartSystem => 'Systeem herstarten';

  @override
  String get smsDyingGasp => 'BATTERIJ <5%. Systeem sluit af. Loc:';

  @override
  String get smsHelpMessage => 'HELP! Ik heb dringend hulp nodig.';

  @override
  String get smsBeaconHeader => 'OKSIGENIA SOS - update (GEEN nieuw alarm):';

  @override
  String get batteryDialogTitle => 'Batterij Beperking';

  @override
  String get btnDisableBatterySaver => 'Besparing uit';

  @override
  String get batteryDialogBody =>
      'Het systeem beperkt de batterij. Om SOS op de achtergrond te laten werken, selecteer \'Onbeperkt\' of \'Niet optimaliseren\'.';

  @override
  String get permBgLocationTitle => 'GPS op de achtergrond';

  @override
  String get bgLocationDialogBody =>
      'Wanneer het alarm afgaat, zit de telefoon meestal in je zak met het scherm uit. Om de SOS op dat moment met je exacte positie te versturen, vereist Android het locatieniveau \'Altijd toestaan\'.\n\nJe locatie verlaat de telefoon nooit: geen internet, geen cloud, geen trackers — ze reist alleen mee in de SOS-sms naar je eigen contacten.\n\nKies op het volgende scherm \'Altijd toestaan\'.';

  @override
  String get whyPermsBgLocation =>
      'Bepaalt je GPS-positie terwijl het scherm uit is of de app op de achtergrond draait — precies wanneer een SOS afgaat. De locatie wordt alleen verzonden in de SOS-sms naar je contacten; ze verlaat je telefoon verder nooit.';

  @override
  String get btnEnableBgLocation => 'Altijd toestaan';

  @override
  String get permLocMissing => 'Locatietoestemming ontbreekt';

  @override
  String get slideStopSystem => 'Ingedrukt houden om alles te stoppen';

  @override
  String get onboardingTitle => 'Configureer uw veiligheidssysteem';

  @override
  String get onboardingSubtitle =>
      'Deze toestemmingen zijn essentieel om u te beschermen in het veld.';

  @override
  String get onboardingGrant => 'Verlenen';

  @override
  String get onboardingGranted => 'Verleend ✓';

  @override
  String get onboardingNext => 'Doorgaan';

  @override
  String get onboardingFinish => 'Klaar — app openen';

  @override
  String get onboardingMandatory => 'Vereist om monitoring te activeren';

  @override
  String get onboardingSkip => 'Overslaan';

  @override
  String get fullScreenIntentTitle => 'Alarm op vergrendeld scherm';

  @override
  String get fullScreenIntentBody =>
      'Hiermee kan het alarm boven het vergrendelscherm verschijnen. Zonder dit klinkt het alarm maar wordt het scherm niet gewekt. Op Android 14+: Instellingen → Apps → Oksigenia SOS → Volledig scherm meldingen.';

  @override
  String get btnEnableFullScreenIntent => 'Inschakelen';

  @override
  String get pauseMonitoringSheet =>
      'Alle bewaking pauzeren voor… (hervat vanzelf)';

  @override
  String get pauseTitle => 'Bewaking gepauzeerd';

  @override
  String get pauseResumeNow => 'Nu hervatten';

  @override
  String get pauseResumedMsg => 'Bewaking hervat';

  @override
  String get pauseHoldHint => 'Houd ingedrukt om te pauzeren';

  @override
  String get pauseSec5 => '5 seconden';

  @override
  String get liveTrackingTitle => 'Live Tracking';

  @override
  String get liveTrackingSubtitle =>
      'Verzendt uw GPS-positie per SMS met regelmatige tussenpozen.';

  @override
  String get liveTrackingInterval => 'Verzendinterval';

  @override
  String get liveTrackingShutdownReminder => 'Uitschakelherinnering';

  @override
  String get liveTrackingNoReminder => '❌ Geen herinnering';

  @override
  String get liveTrackingReminder2h => '⏰ Na 2 uur';

  @override
  String get liveTrackingReminder3h => '⏰ Na 3 uur';

  @override
  String get liveTrackingReminder4h => '⏰ Na 4 uur';

  @override
  String get liveTrackingReminder5h => '⏰ Na 5 uur';

  @override
  String get liveTrackingLegalTitle => '⚠️ SMS-kosten';

  @override
  String get liveTrackingLegalBody =>
      'Live Tracking stuurt één SMS per interval naar uw hoofdcontact. De tarieven van uw provider zijn van toepassing. U bent als enige verantwoordelijk voor alle berichtenkosten.';

  @override
  String get liveTrackingActivate => 'Tracking activeren';

  @override
  String get liveTrackingDeactivate => 'Deactiveren';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Volgende update in $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live Tracking Actief';

  @override
  String get liveTrackingPausedSOS => 'Gepauzeerd — SOS actief';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Testmodus: Live Tracking verzendt elke $time.';
  }

  @override
  String get selectLanguage => 'Taal selecteren';

  @override
  String get whyPermsTitle => 'Waarom deze machtigingen?';

  @override
  String get whyPermsSms =>
      'Stuurt nood-SMS naar uw contacten. Werkt zonder internet.';

  @override
  String get whyPermsLocation =>
      'Voegt GPS-coördinaten toe aan het alarm zodat hulpverleners precies weten waar u bent.';

  @override
  String get whyPermsNotifications =>
      'Toont de bewakingsstatus en laat u een vals alarm annuleren vanaf het vergrendelingsscherm.';

  @override
  String get whyPermsActivity =>
      'Detecteert bewegingspatronen om valse alarmen te voorkomen bij lopen of rennen.';

  @override
  String get whyPermsSensors =>
      'Leest de versnellingsmeter om de G-kracht van een val te detecteren.';

  @override
  String get whyPermsBattery =>
      'Voorkomt dat Android de app stopt tijdens achtergrondmonitoring.';

  @override
  String get whyPermsFullScreen =>
      'Toont het alarm over het vergrendelingsscherm zodat u kunt reageren zonder te ontgrendelen.';

  @override
  String get sentinelGreen => 'Systeem actief';

  @override
  String get sentinelYellow => 'Impact gedetecteerd. Analyseren…';

  @override
  String get sentinelOrange => 'Alarm nadert!';

  @override
  String get sentinelRed => 'Alarm actief';

  @override
  String get activityProfileTitle => 'Activiteitsprofiel';

  @override
  String get activityProfileSubtitle =>
      'Kies de activiteit die het meest op de jouwe lijkt: die bepaalt welke stoot als val telt en hoe lang er voor het alarm wordt gewacht.';

  @override
  String get profileTrekking => 'Trekken / Wandelen';

  @override
  String get profileTrekkingDesc =>
      'Standaard. Buiten wandelen met de telefoon in een zak of rugzak. Evenwichtige gevoeligheid.';

  @override
  String get profileRunning => 'Hardlopen (weg)';

  @override
  String get profileRunningDesc =>
      'Hardlopen op asfalt of harde ondergrond. Hogere impactdrempel (10G) en adaptieve cadansdetector — verwerkt het aanhoudende horizontale G-regime van hardlopen dat de standaard cadansdetector breekt.';

  @override
  String get profileTrailMtb => 'Trail / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Hogere impactdrempel en meer toegeeflijke cadans — constante trillingen op oneffen terrein zouden anders valse alarmen veroorzaken.';

  @override
  String get profileMountaineering => 'Bergbeklimmen';

  @override
  String get profileMountaineeringDesc =>
      'Zelfde basis als trekken met een verlengd observatievenster van 90 seconden voor langzame herstellingen in technisch terrein.';

  @override
  String get profileParagliding => 'Paragliden';

  @override
  String get profileParaglidingDesc =>
      'Automatische valdetectie is uitgeschakeld — de versnellingsmeter kan vluchtmanoeuvres niet betrouwbaar onderscheiden van een val. Handmatige SOS en inactiviteitsmonitor blijven actief.';

  @override
  String get profileKayak => 'Kajak / Watersport';

  @override
  String get profileKayakDesc =>
      'Automatische valdetectie is uitgeschakeld — water dempt impact en drijvende beweging is niet informatief. Gebruik de inactiviteitsmonitor en handmatige SOS.';

  @override
  String get profileEquitation => 'Paardrijden';

  @override
  String get profileEquitationDesc =>
      'Automatische valdetectie is uitgeschakeld — de cadans van het paard (draf, galop) verstoort de detector voor menselijke loopbeweging. De inactiviteitsmonitor en handmatige SOS beschermen je tijdens de rit.';

  @override
  String get profileProfessional => 'Professioneel / Reddingsdienst';

  @override
  String get profileProfessionalDesc =>
      'Verlengd observatievenster van 120 seconden voor geavanceerd operationeel gebruik waarbij herstel na een val de standaard time-outs kan overschrijden.';

  @override
  String get homeAlertSensorPermDenied => 'Sensortoegang geweigerd';

  @override
  String get homeConfirmTitleImpact => 'Impactdetectie';

  @override
  String get homeConfirmTitleObservation => 'Observatie';

  @override
  String get homeConfirmTitleGps => 'GPS-interval';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Aan, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Uit';

  @override
  String get homeProfileNoFallWarning =>
      'Dit profiel detecteert geen vallen. Zet de Inactiviteitsmonitor aan; de SOS-knop werkt altijd.';

  @override
  String get homeActionApply => 'Toepassen';

  @override
  String get smsBeaconDistance => 'vanaf het SOS-punt.';

  @override
  String get homeBeaconBanner =>
      'Locatie-updates naar je contact na de SOS — tik om te stoppen';

  @override
  String get beaconStopped => 'Bewegingsmeldingen gestopt';

  @override
  String get smsLimitBanner =>
      'Sms-limiet te laag: je SOS komt mogelijk niet aan';

  @override
  String get smsLimitTitle => 'De sms-limiet van Android is te laag';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Deze telefoon vraagt om bevestiging zodra een app meer dan $limit sms\'jes in korte tijd verstuurt. Je SOS heeft er $needed nodig ($parts per contact): als niemand bevestigt, wordt een deel niet verzonden.\n\nVerhoog de limiet naar minstens $needed (in LineageOS: Trust → Limiet sms-berichten) en herstart de telefoon voor de zekerheid: op sommige telefoons werkt de wijziging pas na een herstart. Of gebruik minder contacten of een korter aangepast bericht.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Deze telefoon vraagt om bevestiging voordat een app een sms verstuurt (\'Altijd bevestigen\'): als niemand bevestigt, wordt je SOS niet verzonden.\n\nKies een limiet van minstens $needed (in LineageOS: Trust → Limiet sms-berichten) en herstart de telefoon voor de zekerheid: op sommige telefoons werkt de wijziging pas na een herstart.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Niet beschermd — dit profiel detecteert geen vallen. Zet de Inactiviteitsmonitor aan.';

  @override
  String get homeFallUnavailable => 'Niet beschikbaar in dit profiel';

  @override
  String homeAlertPaused(String time) {
    return 'Gepauzeerd tot $time';
  }

  @override
  String get a11ySosHint =>
      'Houd 3 seconden ingedrukt om je contacten te waarschuwen';

  @override
  String get a11ySosLongPress => 'SOS sturen';

  @override
  String get a11ySosCountdown =>
      'SOS over 3 seconden. Dubbeltik om te annuleren.';

  @override
  String get a11yStopLabel => 'Oksigenia SOS stoppen';

  @override
  String get a11yStopHint =>
      'Houd 2 seconden ingedrukt. Stopt alle bewaking en sluit de app.';

  @override
  String get a11yStopLongPress => 'bewaking stoppen en app sluiten';

  @override
  String get a11yStopCountdown =>
      'Stopt over 2 seconden. Dubbeltik om te annuleren.';

  @override
  String get a11yAlarmCancelHint =>
      'Houd 2 seconden ingedrukt om het alarm te annuleren';

  @override
  String get a11yAlarmCancelLongPress => 'alarm annuleren';

  @override
  String get a11yAlarmCancelCountdown =>
      'Het alarm wordt over 2 seconden geannuleerd. Dubbeltik om het te behouden.';

  @override
  String get a11yMotionOk => 'Bewegingssensor actief';

  @override
  String get a11yMotionOff => 'Bewegingssensor niet toegestaan';

  @override
  String a11yBattery(int level) {
    return 'Batterij $level%';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Batterij $level%, beperkt door Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS-nauwkeurigheid $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: nog geen positie';

  @override
  String get a11yAddContact => 'Contact toevoegen';

  @override
  String a11yDeleteContact(String number) {
    return '$number verwijderen';
  }

  @override
  String get a11yStopTracking => 'Live tracking stoppen';

  @override
  String get contactCheckTitle => 'Klopt de landcode?';

  @override
  String contactCheckBody(String number) {
    return 'Je SOS wordt verstuurd naar $number. Is de landcode fout, typ het nummer dan met + en de landcode.';
  }

  @override
  String get contactCheckSave => 'Ja, opslaan';

  @override
  String get contactCheckEdit => 'Corrigeren';

  @override
  String get onboardingPermLocation => 'GPS / Locatie';

  @override
  String get onboardingPermNotifications => 'Meldingen';

  @override
  String get onboardingPermActivity => 'Fysieke activiteit';

  @override
  String get onboardingPermSensors => 'Bewegingssensoren';

  @override
  String get onboardingSettingsLocation => 'Locatie';

  @override
  String get onboardingSettingsSensors => 'Sensoren';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Instellingen → Apps → Oksigenia SOS → Rechten → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Stap 1 klaar: Android heeft zijn beveiligingsmelding getoond.';

  @override
  String get onboardingSmsStep2 => '2. Open Instellingen (knop hieronder).';

  @override
  String get onboardingSmsStep3 =>
      '3. Tik op ⋮ (rechtsboven) → \'Beperkte instellingen toestaan\' → pincode.';

  @override
  String get onboardingSmsStep4 => '4. Rechten → SMS → Toestaan.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: ik vertrek om $start en ben om $back terug. Als je om $deadline niets van me hebt gehoord, bel $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Route: $note';
  }

  @override
  String get smsPlanStartPoint => 'Ik vertrek hier:';

  @override
  String get smsPlanNoFix => 'Geen GPS-positie bij vertrek.';

  @override
  String get smsPlanBack => 'OKSIGENIA: ik ben terug, alles goed.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: het wordt later, ik ben nu om $back terug. Als je om $deadline niets van me hebt gehoord, bel $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Niet terug: ik zou om $time terug zijn.';
  }

  @override
  String get alertOverdueBody => 'Je bent niet terug van je vertrekplan.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Je zou om $time terug zijn';
  }

  @override
  String get planReminderTitle => 'Ben je terug?';

  @override
  String planReminderBody(String time) {
    return 'Antwoord vóór $time of ik waarschuw je contacten.';
  }

  @override
  String planCardBack(String time) {
    return 'Terug om $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Zo niet, dan waarschuw ik je contacten om $time';
  }

  @override
  String get planBack => 'Ik ben terug';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Vertrekplan';

  @override
  String get planRowSub => 'Je contacten weten wanneer je terug bent';

  @override
  String get planRowAction => 'Voorbereiden';

  @override
  String planOverdueTitle(String time) {
    return 'Ben je terug? Je zou om $time terug zijn';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Ik waarschuw je contacten om $time, over $left';
  }

  @override
  String get planSnoozedTitle => 'Het gaat goed, maar je bent nog niet terug';

  @override
  String planSnoozedAsk(String time) {
    return 'Ik vraag het je om $time opnieuw';
  }

  @override
  String get planSentOne => 'Verstuurd naar je contact';

  @override
  String planSentAll(String count) {
    return 'Verstuurd naar je $count contacten';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Verstuurd naar $sent van $total. Bij de anderen blijf ik het proberen';
  }

  @override
  String get planSentNone =>
      'Je contacten hebben het nog niet: ik blijf het proberen';

  @override
  String get planLate => 'Het wordt later';

  @override
  String get planLateTitle => 'Hoeveel later?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, terug om $time';
  }

  @override
  String get planDetailCalm =>
      'Het plan telt al op je telefoon: als je niet terugkomt, gaat het alarm toch af.';

  @override
  String get planEnded =>
      'Plan beëindigd. Ik heb ze laten weten dat het goed met je gaat';

  @override
  String get planEndedNoSignal =>
      'Plan beëindigd. Ik laat het ze weten zodra er bereik is';

  @override
  String get planEndedNotSent =>
      'Plan beëindigd. Je contacten hebben het nooit gekregen.';

  @override
  String get planStopTitle => 'Je hebt een vertrekplan lopen';

  @override
  String get planStopBody =>
      'Als je nu stopt, weten je contacten niet dat je terug bent.';

  @override
  String get planStopBack => 'Ik ben terug: laten weten en stoppen';

  @override
  String get planScreenTitle => 'Vertrekplan';

  @override
  String get planBackAtLabel => 'Terug om';

  @override
  String planIn(String time) {
    return 'over $time';
  }

  @override
  String get planDeadlineLabel => 'Als ik niet terug ben, alarm om';

  @override
  String get planRouteLabel => 'Route (optioneel)';

  @override
  String get planRouteHint => 'Pieterpad, etappe Groningen–Zuidlaren';

  @override
  String get planWhoLabel => 'Aan wie';

  @override
  String get planNoContacts => 'Voeg eerst een noodcontact toe.';

  @override
  String get planNoneChosen => 'Kies minstens één contact';

  @override
  String get planWhatTheyGet => 'Wat ze krijgen';

  @override
  String planSmsCount(int count) {
    return '$count sms';
  }

  @override
  String get planSend => 'Plan versturen';

  @override
  String get planSending => 'Versturen…';

  @override
  String get afterOkTitle => 'Oké, ik blijf opletten';

  @override
  String get afterOkNobody => 'Je contacten hebben niets ontvangen.';

  @override
  String get afterOkHeading =>
      'Zodat het alarm bij deze stop niet opnieuw afgaat';

  @override
  String afterOkPause(String time) {
    return '$time pauzeren';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Hervat om $time vanzelf';
  }

  @override
  String afterOkLonger(String time) {
    return 'Naar $time';
  }

  @override
  String get afterOkLongerDetail => 'Vanaf nu, tot je het wijzigt';

  @override
  String get afterOkKeep => 'Zo laten';

  @override
  String afterOkKeepDetail(String time) {
    return 'Blijft op $time';
  }

  @override
  String get afterOkAutoClose => 'Kies je niets, dan blijft het zo.';
}
