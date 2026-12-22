// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Beskyttet';

  @override
  String get statusConnecting => 'Kobler til satellitter...';

  @override
  String get statusLocationFixed => 'Posisjon fastsatt';

  @override
  String get statusSent => 'Varsel sendt.';

  @override
  String get alarmSendingNow => 'Sender alarm…';

  @override
  String get alarmSendFailed => 'SOS ikke sendt';

  @override
  String get btnRetry => 'Prøv igjen';

  @override
  String get statusSendFailed => '⚠️ SOS ikke sendt';

  @override
  String get statusSendFailedBody =>
      'Ingen SMS kunne sendes. Sjekk dekning og kontakter, og prøv igjen.';

  @override
  String get statusSendRetrying =>
      'Ikke alle kontaktene har fått den ennå (ingen dekning?). Prøver igjen automatisk.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Fortsetter om $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVE TRACKING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ ALT ER BRA — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Varsel sendt til $sent av $total kontakter';
  }

  @override
  String get sentBeaconInfo =>
      'Hvis du flytter deg mer enn 300 m, sendes den nye posisjonen din til kontaktene dine.';

  @override
  String get sentStopExplain =>
      'Knappen nedenfor stopper posisjonsoppdateringene og de ventende nye forsøkene. Trykk først når du er i sikkerhet.';

  @override
  String get btnSafeStop => 'Jeg er trygg: gi beskjed og stopp';

  @override
  String statusError(Object error) {
    return 'Feil: $error';
  }

  @override
  String get menuWeb => 'Offisielt nettsted';

  @override
  String get menuSupport => 'Teknisk støtte';

  @override
  String get menuLanguages => 'Språk';

  @override
  String get menuSettings => 'Innstillinger';

  @override
  String get menuPrivacy => 'Personvern og juridisk';

  @override
  String get menuDonate => 'Doner';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *OKSIGENIA-VARSEL* 🆘\n\nJeg trenger akutt hjelp.\n📍 Posisjon: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'SOS-innstillinger';

  @override
  String get settingsLabel => 'Nødtelefon';

  @override
  String get settingsHint => 'F.eks.: +47 900 12 345';

  @override
  String get settingsSave => 'Lagre';

  @override
  String get settingsSavedMsg => 'Kontakt lagret';

  @override
  String get errorNoContact => '⚠️ Konfigurer en kontakt først!';

  @override
  String get autoModeLabel => 'Falldeteksjon';

  @override
  String get autoModeDescription => 'Overvåker kraftige støt.';

  @override
  String get inactivityModeLabel => 'Inaktivitetsmonitor';

  @override
  String get inactivityModeDescription =>
      'Varsler hvis ingen bevegelse oppdages.';

  @override
  String get alertFallDetected => 'Støt oppdaget!';

  @override
  String get alertFallBody => 'Alvorlig fall oppdaget. Er du i orden?';

  @override
  String get alertInactivityDetected => 'Inaktivitet oppdaget!';

  @override
  String get alertInactivityBody => 'Ingen bevegelse oppdaget. Er du i orden?';

  @override
  String get btnImOkay => 'Jeg er OK';

  @override
  String get disclaimerTitle => '⚠️ Juridisk merknad og personvern';

  @override
  String get disclaimerText =>
      'Oksigenia SOS er et støtteverktøy, ikke en erstatning for profesjonelle nødetater. Driften avhenger av eksterne faktorer: batteri, GPS-signal og mobildekning.\n\nVed å aktivere denne appen aksepterer du at programvaren leveres «som den er», og fritar utviklerne for juridisk ansvar for tekniske feil. Du er selv ansvarlig for din sikkerhet.\n\nSMS-kostnader: alle meldingskostnader er brukerens ansvar i henhold til mobiloperatørens takster. Oksigenia dekker eller belaster ikke disse meldingene.';

  @override
  String get btnAccept => 'Jeg godtar risikoen';

  @override
  String get btnDecline => 'Avslutt';

  @override
  String get privacyTitle => 'Vilkår og personvern';

  @override
  String get privacyPolicyContent =>
      'Personvernspolicy og vilkår\n\n1. Ingen datainnsamling\nOksigenia SOS fungerer lokalt. Vi laster ikke opp data til skyen og selger ikke informasjonen din.\n\n2. Tillatelser\n- Posisjon: for koordinater ved varsel.\n- SMS: utelukkende for å sende nødmeldingen.\n\n3. Ansvarsbegrensning\nApp levert «som den er». Vi er ikke ansvarlige for dekning eller maskinvarefeil.';

  @override
  String get advSettingsTitle => 'Avanserte funksjoner';

  @override
  String get advSettingsSubtitle => 'Flerkontakter, GPS-sporing...';

  @override
  String get dialogCommunityTitle => '💎 Oksigenia-fellesskap';

  @override
  String get dialogCommunityBody => 'Dette er Community-versjonen (gratis).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Abonner på PRO for å låse opp flere kontakter og sanntidssporing.';

  @override
  String get btnDonate => 'Spander en kaffe ☕';

  @override
  String get btnSubscribe => 'Abonner';

  @override
  String get btnClose => 'Lukk';

  @override
  String get permSmsTitle => 'Fare! SMS-tillatelse blokkert';

  @override
  String get permSmsBody =>
      'Appen kan ikke sende varsler selv med lagrede kontakter.';

  @override
  String get permSmsButton => 'Aktiver SMS i innstillinger';

  @override
  String get restrictedSettingsTitle => 'Begrensede innstillinger';

  @override
  String get restrictedSettingsBody =>
      'Android har begrenset denne tillatelsen fordi appen ble installert manuelt (sideload).';

  @override
  String get contactsTitle => 'Nødkontakter';

  @override
  String get contactsSubtitle => 'Den første (hoved) får GPS-sporing.';

  @override
  String get contactsAddHint => 'Legg til nummer';

  @override
  String get contactsEmpty => '⚠️ Ingen kontakter. Varsel sendes ikke.';

  @override
  String get messageTitle => 'Tilpasset melding';

  @override
  String get messageSubtitle => 'Sendes før koordinatene.';

  @override
  String get messageHint => 'F.eks.: Diabetiker. Nordrute...';

  @override
  String get trackingTitle => 'GPS-sporing';

  @override
  String get trackingSubtitle => 'Sender posisjon til hovedkontakt hver X.';

  @override
  String get trackOff => '❌ Deaktivert';

  @override
  String get track30 => '⏱️ Hvert 30. min';

  @override
  String get track60 => '⏱️ Hver time';

  @override
  String get track120 => '⏱️ Hver 2. time';

  @override
  String get inactivityTimeTitle => 'Tid før varsel';

  @override
  String get inactivityTimeSubtitle => 'Hvor lenge uten bevegelse før varsel?';

  @override
  String get ina30s => '🧪 30 sek (testmodus)';

  @override
  String get ina1h => '⏱️ 1 time (anbefalt)';

  @override
  String get ina2h => '⏱️ 2 timer (lang pause)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Med kort tid kan alarmen gå under en pause eller når telefonen ligger stille i sekken. Den ringer i 30 s før den varsler kontaktene dine, så du rekker å stoppe den.';

  @override
  String get testModeWarning => 'Testmodus: alarmen går om 30 s.';

  @override
  String get toastHoldToSOS => 'Hold knappen for SOS';

  @override
  String get donateDialogTitle => '💎 Støtt prosjektet';

  @override
  String get donateDialogBody =>
      'Denne appen er fri og åpen kildekode. Hvis den holder deg trygg, kjøp oss en kaffe.';

  @override
  String get donateBtn => 'Doner via PayPal';

  @override
  String get donateClose => 'Lukk';

  @override
  String get alertSendingIn => 'Jeg varsler kontaktene dine om';

  @override
  String get alertCancel => 'Avbryt';

  @override
  String get warningKeepAlive =>
      'La appen være åpen i bakgrunnen. Hvis du sveiper den bort fra nylige apper, kan beskyttelsen stoppe.';

  @override
  String get aboutTitle => 'Om';

  @override
  String get menuShareLog => 'Del loggen';

  @override
  String get menuShareLogSubtitle =>
      'For å melde en feil. Telefonnumre skjult, posisjoner avrundet til omtrent 100 m.';

  @override
  String get shareLogEmpty => 'Det finnes ingen logg ennå.';

  @override
  String get shadowModeTitle => 'Opptaksmodus (beta)';

  @override
  String get shadowModeBody =>
      'Noterer støt over 4 G og hvordan de ender, med sensordata, for å justere falloppdagelsen, også ved Ridning, som ennå ikke har den. Og hvert andre sekund om telefonen beveger seg og hvor fort du beveger deg, for å justere inaktiviteten. Ved Paragliding noterer den flyturen: start, landing og om den ville ha spurt (slå på Inaktivitetsmonitor). Lyder aldri og endrer ikke alarmen. Bruker GPS-en, litt mer batteri og opptil 25 MB. Sendes med «Del loggen».';

  @override
  String get homeAlertDndSilent =>
      '«Ikke forstyrr» demper alt: alarmen vil ikke lyde. Trykk for å endre.';

  @override
  String get dndDialogTitle => 'Alarmen kan ikke lyde';

  @override
  String get dndDialogBody =>
      '«Ikke forstyrr» står på total stillhet (eller en modus som ikke slipper gjennom alarmer). Da demper Android alle alarmer, vibrasjonen og skjermen. SOS-SMS-en sendes likevel når nedtellingen er ferdig, og lommelykten blinker under alarmen. Slipp gjennom alarmer i innstillingene for «Ikke forstyrr».';

  @override
  String get dndOpenSettings => 'Innstillinger for «Ikke forstyrr»';

  @override
  String get dndAllowAccess => 'Slipp gjennom alarmen';

  @override
  String get dndAccessExplain =>
      'På denne Android-versjonen kan appen gå forbi «Ikke forstyrr» mens alarmen lyder, hvis du gir den tilgang til «Ikke forstyrr».';

  @override
  String get backstopTitle => 'Oksigenia SOS har sluttet å passe på';

  @override
  String get backstopBody =>
      'Android lukket appen. Åpne den for å være beskyttet igjen.';

  @override
  String get keepAliveTitle => 'Hindre Android i å lukke den';

  @override
  String get keepAliveIntro =>
      'Noen telefoner lukker apper i bakgrunnen selv med ubegrenset batteri, og beskyttelsen stopper uten varsel.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Innstillinger › Batteri › Grenser for bakgrunnsbruk › «Apper som aldri settes i hvilemodus», og legg til Oksigenia SOS. I appens batteri: «Ubegrenset».';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi og POCO: slå på «Autostart», sett appens batterisparing til «Ingen begrensninger» og lås den med hengelåsen i Nylige.';

  @override
  String get keepAliveHuawei =>
      'Huawei og Honor: under «Appstart», administrer den manuelt med de tre bryterne på, og lås den med hengelåsen i Nylige.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme og OnePlus: tillat autostart og bakgrunnsaktivitet, og ikke optimaliser batteriet. Sjekk etter hver oppdatering.';

  @override
  String get keepAliveOther =>
      'I appens batteri: «Ubegrenset». Hvis du bruker ekstrem batterisparing, legg den til blant de viktige appene.';

  @override
  String get keepAliveOpenSettings => 'Åpne innstillingene';

  @override
  String get keepAliveUnusedOff =>
      'Android kan sette den på pause og fjerne tillatelsene hvis du ikke åpner den på flere måneder.';

  @override
  String get keepAliveUnusedOk =>
      'Android setter den ikke på pause selv om du ikke åpner den.';

  @override
  String get keepAliveUnusedFix => 'Hindre det';

  @override
  String get homeAlertUnusedPause =>
      'Android kan sette Oksigenia på pause hvis du ikke åpner den på flere måneder. Trykk for å hindre det.';

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'Ingen sensor';

  @override
  String get gpsSearching => 'Søker…';

  @override
  String get gpsNoPermission => 'Ingen tillatelse';

  @override
  String smsCauseFall(String time) {
    return 'Mulig fall kl. $time, alarmen ble ikke avbrutt.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Ingen bevegelse siden kl. $time, alarmen ble ikke avbrutt.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Jeg trykket på SOS kl. $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Posisjon fra kl. $time, ikke aktuell:';
  }

  @override
  String get smsNoFix =>
      'Ingen GPS-posisjon ennå: den kommer så snart jeg har en.';

  @override
  String get smsWhatToDo =>
      'Ring meg. Svarer jeg ikke, ring nødnummeret og oppgi disse koordinatene.';

  @override
  String get smsWhatToDoNoFix => 'Ring meg. Svarer jeg ikke, ring nødnummeret.';

  @override
  String get smsTestHeader =>
      'TEST av Oksigenia SOS, IKKE en nødsituasjon: ikke ring noen. Et ekte varsel ser slik ut:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: batteriet på $pct%, telefonen min slår seg snart av og slutter å passe på meg. Ikke et SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Siste posisjon $time:';
  }

  @override
  String get smsNoPosition => 'Ingen GPS-posisjon.';

  @override
  String get sentYourPosition => 'Din posisjon';

  @override
  String sentPositionFrom(String time) {
    return 'Din posisjon kl. $time';
  }

  @override
  String get sentCoordinatesCopied => 'Koordinater kopiert';

  @override
  String sentCallNumber(String number) {
    return 'Ring $number';
  }

  @override
  String get welcomeDialogTitle => 'Gi beskjed til kontakten din';

  @override
  String welcomeDialogBody(String number) {
    return 'Sende $number en SMS som forklarer hva som kommer hvis en alarm går, og hva de skal gjøre?';
  }

  @override
  String get welcomeSend => 'Send';

  @override
  String get welcomeLater => 'Ikke nå';

  @override
  String get welcomeSent => 'Meldingen er sendt';

  @override
  String get welcomeFailed => 'Meldingen kunne ikke sendes';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: jeg har lagt deg til som nødkontakt. Hvis jeg faller og ikke beveger meg, eller trykker på SOS, får du en SMS som begynner med SOS OKSIGENIA med posisjonen min. Ring meg da; svarer jeg ikke, ring nødnummeret og oppgi koordinatene. Du trenger ikke svare.';

  @override
  String get bandProtected => 'Beskyttet';

  @override
  String get bandPaused => 'På pause';

  @override
  String get bandUnprotected => 'Ikke beskyttet';

  @override
  String bandResumesAt(String time) {
    return 'Starter igjen av seg selv kl. $time';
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
    return 'Fall og $time inaktivitet';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, støt på $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Stille i $time';
  }

  @override
  String get warnNoContactTitle => 'Ingen får SOS-en';

  @override
  String get warnNoContactWhy => 'Det finnes ingen kontakt';

  @override
  String get warnDndTitle => 'Alarmen høres ikke';

  @override
  String get warnDndWhy => '«Ikke forstyrr» demper alt';

  @override
  String warnBatteryTitle(String pct) {
    return 'Batteri $pct %';
  }

  @override
  String get warnBatteryWhy => 'Ved 8 % får kontaktene dine en melding';

  @override
  String get verbAdd => 'Legg til';

  @override
  String get verbFix => 'Fiks';

  @override
  String get verbStop => 'Stopp';

  @override
  String get sosHoldHint => 'Hold inne 3 s for å be om hjelp';

  @override
  String get holdHint => 'Hold inne';

  @override
  String get sentTitle => 'SOS sendt';

  @override
  String sentReachedOf(String sent, String total) {
    return 'Til $sent av $total kontakter.';
  }

  @override
  String get sentRetryingRest => 'Resten prøver jeg videre.';

  @override
  String get sentStatusSent => 'Sendt';

  @override
  String sentStatusRetrying(String time) {
    return 'Ingen dekning, nytt forsøk om $time';
  }

  @override
  String get sentStatusNotSent => 'Ikke sendt';

  @override
  String get sentCopy => 'Kopier';

  @override
  String get sentAltitude => 'høyde';

  @override
  String get sentAccuracy => 'nøyaktighet';

  @override
  String get tileBattery => 'Batteri';

  @override
  String get alarmQuestion => 'Går det bra?';

  @override
  String get alarmWhatFall => 'Et hardt støt, så stille.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Du har ikke beveget deg på $time.';
  }

  @override
  String get alarmWhatManual => 'Du har bedt om hjelp.';

  @override
  String get alarmIfNoAnswer =>
      'Hvis du ikke svarer, varsler jeg kontaktene dine om';

  @override
  String get alarmHelpNow => 'Be om hjelp nå';

  @override
  String get alarmImOk => 'Jeg har det bra';

  @override
  String get alarmSoundsUntil => 'Ringer og vibrerer til du svarer';

  @override
  String get sentToYourContact => 'Til kontakten din.';

  @override
  String sentToAllContacts(String total) {
    return 'Til de $total kontaktene dine.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: jeg har det bra. SOS-en kl. $time er over, ingen hjelp trengs. Det kommer ikke flere meldinger.';
  }

  @override
  String get verbImSafe => 'Trygg';

  @override
  String get safeDialogTitle => 'Er du trygg?';

  @override
  String get safeDialogBody =>
      'Jeg sier fra til kontaktene dine at du har det bra, og stopper posisjonsmeldingene.';

  @override
  String get safeDialogConfirm => 'Gi beskjed og stopp';

  @override
  String get landingQuestion => 'Landet du trygt?';

  @override
  String get landingWhat => 'Du har landet og ikke gått videre.';

  @override
  String get landingWalkHint =>
      'Går du videre, tar jeg det som at du har det bra.';

  @override
  String get alertLandingBody => 'Ikke noe svar etter landingen.';

  @override
  String smsCauseLanding(String time) {
    return 'Ikke noe svar etter landingen kl. $time.';
  }

  @override
  String get settingsLandingTitle => 'Spør etter landing (testes)';

  @override
  String get settingsLandingBody =>
      'Etter en flytur spør den om du har det bra hvis du er stille eller ikke går videre. Uten svar varsles kontaktene dine. Krever inaktivitetsovervåkingen.';

  @override
  String get settingsLandingWindow => 'Tid til å svare';

  @override
  String notifAnswerWithin(String time) {
    return 'Svar innen $time, ellers varsler jeg kontaktene dine.';
  }

  @override
  String get aboutVersion => 'Versjon';

  @override
  String get aboutDisclaimer => 'Juridisk merknad';

  @override
  String get aboutPrivacy => 'Personvernpolicy';

  @override
  String get aboutSourceCode => 'Kildekode (GitHub)';

  @override
  String get aboutLicenses => 'Programvarelisenser';

  @override
  String get aboutDevelopedBy => 'Utviklet med ❤️ av Oksigenia';

  @override
  String get dialogClose => 'Lukk';

  @override
  String get permSmsText =>
      'Mangler SMS-tillatelser. Appen kan ikke sende varsler.';

  @override
  String get phoneLabel => 'Telefon (f.eks. +47...)';

  @override
  String get btnAdd => 'Legg til';

  @override
  String get noContacts => 'Ingen kontakter konfigurert.';

  @override
  String get inactivityTitle => 'Inaktivitetstid';

  @override
  String get invalidNumberWarning => 'Ugyldig eller for kort nummer';

  @override
  String get contactMain => 'Hovedkontakt — får også Live Tracking';

  @override
  String get inactivitySubtitle => 'Tid uten bevegelse før hjelp tilkalles.';

  @override
  String get dialogPermissionTitle => 'Slik aktiverer du tillatelser';

  @override
  String get dialogPermissionStep1 =>
      '1. Trykk «Gå til innstillinger» nedenfor.';

  @override
  String get dialogPermissionStep2 =>
      '2. På den nye skjermen, trykk de 3 prikkene (⠇) øverst til høyre.';

  @override
  String get dialogPermissionStep3 =>
      '3. Velg «Tillat begrensede innstillinger» (hvis synlig).';

  @override
  String get dialogPermissionStep4 => '4. Gå tilbake til denne appen.';

  @override
  String get btnGoToSettings => 'Gå til innstillinger';

  @override
  String get timerLabel => 'Tidtaker';

  @override
  String get timerSeconds => 'sek';

  @override
  String get permSmsOk => 'SMS-tillatelse aktiv';

  @override
  String get permSensorsOk => 'Sensorer aktive';

  @override
  String get permNotifOk => 'Varsler aktive';

  @override
  String get permSmsMissing => 'Mangler SMS-tillatelse';

  @override
  String get permSensorsMissing => 'Mangler sensorer';

  @override
  String get permNotifMissing => 'Mangler varsler';

  @override
  String get permOverlayMissing => 'Mangler overlegg';

  @override
  String get permDialogTitle => 'Tillatelse kreves';

  @override
  String get permSmsHelpTitle => 'SMS-hjelp';

  @override
  String get permGoSettings => 'Gå til innstillinger';

  @override
  String get gpsHelpTitle => 'Om GPS';

  @override
  String get gpsHelpBody =>
      'Nøyaktigheten avhenger av telefonens fysiske brikke og direkte sikt mot himmelen.\n\nInnendørs, i garasjer eller tunneler blokkeres satellittsignalet, og posisjonen kan være omtrentlig eller mangle.\n\nOksigenia vil alltid prøve å triangulere best mulig posisjon.';

  @override
  String get holdToCancel => 'Hold for å avbryte';

  @override
  String get statusMonitorStopped => 'Monitor stoppet.';

  @override
  String get statusScreenSleep => 'Skjermen slukker snart.';

  @override
  String get btnRestartSystem => 'Start system på nytt';

  @override
  String get smsDyingGasp => 'BATTERI <5%. Systemet slår seg av. Pos:';

  @override
  String get smsHelpMessage => 'HJELP! Jeg trenger assistanse.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - oppfølging (IKKE en ny alarm):';

  @override
  String get batteryDialogTitle => 'Batteribegrensning';

  @override
  String get btnDisableBatterySaver => 'Deaktiver sparing';

  @override
  String get batteryDialogBody =>
      'Systemet begrenser appens batteri. For at SOS skal fungere i bakgrunnen, velg «Ubegrenset» eller «Ikke optimaliser».';

  @override
  String get permBgLocationTitle => 'GPS i bakgrunnen';

  @override
  String get bgLocationDialogBody =>
      'Når alarmen utløses, ligger telefonen som regel i lomma med skjermen av. For at SOS-en skal sendes med din nøyaktige posisjon i det øyeblikket, krever Android posisjonsnivået «Tillat alltid».\n\nPosisjonen din forlater aldri telefonen: ingen internett, ingen sky, ingen sporere — den reiser bare i SOS-SMS-en til dine egne kontakter.\n\nVelg «Tillat alltid» på neste skjerm.';

  @override
  String get whyPermsBgLocation =>
      'Henter GPS-posisjonen din når skjermen er av eller appen er i bakgrunnen — akkurat når en SOS utløses. Posisjonen sendes kun i SOS-SMS-en til kontaktene dine; den forlater aldri telefonen på annen måte.';

  @override
  String get btnEnableBgLocation => 'Tillat alltid';

  @override
  String get permLocMissing => 'Mangler posisjonstillatelse';

  @override
  String get slideStopSystem => 'Hold inne for å stoppe alt';

  @override
  String get onboardingTitle => 'Konfigurer sikkerhetssystemet';

  @override
  String get onboardingSubtitle =>
      'Disse tillatelsene er nødvendige for at Oksigenia SOS skal beskytte deg ute.';

  @override
  String get onboardingGrant => 'Gi tilgang';

  @override
  String get onboardingGranted => 'Gitt ✓';

  @override
  String get onboardingNext => 'Fortsett';

  @override
  String get onboardingFinish => 'Klart — åpne appen';

  @override
  String get onboardingMandatory => 'Kreves for å aktivere overvåking';

  @override
  String get onboardingSkip => 'Hopp over';

  @override
  String get fullScreenIntentTitle => 'Alarm på låseskjerm';

  @override
  String get fullScreenIntentBody =>
      'Lar alarmen vises over låseskjermen. Uten dette lyder alarmen, men skjermen våkner ikke. På Android 14+: Innstillinger → Apper → Oksigenia SOS → Fullskjermvarsler.';

  @override
  String get btnEnableFullScreenIntent => 'Aktiver';

  @override
  String get pauseMonitoringSheet =>
      'Sett all overvåking på pause i… (fortsetter av seg selv)';

  @override
  String get pauseTitle => 'Overvåking på pause';

  @override
  String get pauseResumeNow => 'Gjenoppta nå';

  @override
  String get pauseResumedMsg => 'Overvåking gjenopptatt';

  @override
  String get pauseHoldHint => 'Hold for å pause';

  @override
  String get pauseSec5 => '5 sekunder';

  @override
  String get liveTrackingTitle => 'Live Tracking';

  @override
  String get liveTrackingSubtitle =>
      'Sender GPS-posisjon via SMS med jevne mellomrom.';

  @override
  String get liveTrackingInterval => 'Sendeintervall';

  @override
  String get liveTrackingShutdownReminder => 'Påminnelse om å skru av';

  @override
  String get liveTrackingNoReminder => '❌ Ingen påminnelse';

  @override
  String get liveTrackingReminder2h => '⏰ Etter 2 timer';

  @override
  String get liveTrackingReminder3h => '⏰ Etter 3 timer';

  @override
  String get liveTrackingReminder4h => '⏰ Etter 4 timer';

  @override
  String get liveTrackingReminder5h => '⏰ Etter 5 timer';

  @override
  String get liveTrackingLegalTitle => '⚠️ SMS-kostnader';

  @override
  String get liveTrackingLegalBody =>
      'Live Tracking sender én SMS per intervall til hovedkontakten din. Operatørens takster gjelder. Du er alene ansvarlig for alle meldingskostnader.';

  @override
  String get liveTrackingActivate => 'Aktiver sporing';

  @override
  String get liveTrackingDeactivate => 'Deaktiver';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Neste oppdatering om $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live Tracking aktiv';

  @override
  String get liveTrackingPausedSOS => 'Pause — SOS aktiv';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Testmodus: Live Tracking sender hvert $time.';
  }

  @override
  String get selectLanguage => 'Velg språk';

  @override
  String get whyPermsTitle => 'Hvorfor disse tillatelsene?';

  @override
  String get whyPermsSms =>
      'Sender nødvarsler via SMS til kontaktene dine. Fungerer uten internett.';

  @override
  String get whyPermsLocation =>
      'Inkluderer GPS-koordinater i varselet så redningsmannskap vet hvor du er.';

  @override
  String get whyPermsNotifications =>
      'Viser overvåkingsstatus og lar deg avbryte falsk alarm fra låseskjermen.';

  @override
  String get whyPermsActivity =>
      'Oppdager bevegelsesmønstre for å unngå falske alarmer ved gange eller løping.';

  @override
  String get whyPermsSensors =>
      'Leser akselerometeret for å oppdage G-kraften av et fall.';

  @override
  String get whyPermsBattery =>
      'Hindrer at Android dreper appen mens den overvåker i bakgrunnen.';

  @override
  String get whyPermsFullScreen =>
      'Viser alarmen over låseskjermen så du kan reagere uten å låse opp.';

  @override
  String get sentinelGreen => 'System aktivt';

  @override
  String get sentinelYellow => 'Støt oppdaget. Analyserer…';

  @override
  String get sentinelOrange => 'Alarm om få sekunder!';

  @override
  String get sentinelRed => 'Alarm aktiv';

  @override
  String get activityProfileTitle => 'Aktivitetsprofil';

  @override
  String get activityProfileSubtitle =>
      'Velg aktiviteten som ligner mest på din: den avgjør hvilket støt som regnes som et fall og hvor lenge det ventes før alarmen.';

  @override
  String get profileTrekking => 'Tursti / Fjelltur';

  @override
  String get profileTrekkingDesc =>
      'Standard. Gange ute med telefonen i lomme eller sekk. Balansert følsomhet.';

  @override
  String get profileRunning => 'Løping (asfalt)';

  @override
  String get profileRunningDesc =>
      'Løping på asfalt eller hardt underlag. Høyere støtterskel (10G) og adaptiv kadensdetektor — håndterer det vedvarende horisontale G-regimet i løping som bryter standardkadensdetektoren.';

  @override
  String get profileTrailMtb => 'Stiløping / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Høyere støtterskel og mer tolerant kadens — konstant vibrasjon på ujevnt underlag ville ellers utløse falske alarmer.';

  @override
  String get profileMountaineering => 'Tindebestigning';

  @override
  String get profileMountaineeringDesc =>
      'Samme grunnlag som tursti, men med lengre observasjonsvindu på 90 sekunder etter støt, for sakte gjenoppretting i teknisk terreng.';

  @override
  String get profileParagliding => 'Paragliding';

  @override
  String get profileParaglidingDesc =>
      'Automatisk falldeteksjon er deaktivert — akselerometeret kan ikke pålitelig skille flymanøvre fra fall. Manuell SOS og inaktivitetsmonitor er fortsatt aktive.';

  @override
  String get profileKayak => 'Kajakk / Vannsport';

  @override
  String get profileKayakDesc =>
      'Automatisk falldeteksjon er deaktivert — vann demper støt og flytebevegelser er ikke informative. Bruk inaktivitetsmonitor og manuell SOS.';

  @override
  String get profileEquitation => 'Ridning';

  @override
  String get profileEquitationDesc =>
      'Automatisk falldeteksjon er deaktivert — hestens kadens (trav, galopp) forstyrrer detektoren for menneskelig gange. Inaktivitetsmonitor og manuell SOS beskytter under ridningen.';

  @override
  String get profileProfessional => 'Profesjonell / Redning';

  @override
  String get profileProfessionalDesc =>
      'Utvidet observasjonsvindu på 120 sekunder for avansert operativ bruk der gjenopprettingstid etter et fall kan overskride standard tidsgrenser.';

  @override
  String get homeAlertSensorPermDenied => 'Sensortillatelse avslått';

  @override
  String get homeConfirmTitleImpact => 'Støtdeteksjon';

  @override
  String get homeConfirmTitleObservation => 'Observasjon';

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
      'Denne profilen oppdager ikke fall. Slå på Inaktivitetsmonitoren; SOS-knappen fungerer alltid.';

  @override
  String get homeActionApply => 'Bruk';

  @override
  String get smsBeaconDistance => 'fra SOS-punktet.';

  @override
  String get homeBeaconBanner =>
      'Sender posisjonsoppdateringer til kontakten din etter SOS — trykk for å stoppe';

  @override
  String get beaconStopped => 'Bevegelsesvarsler stoppet';

  @override
  String get smsLimitBanner =>
      'For lav SMS-grense: SOS-en din blir kanskje ikke sendt';

  @override
  String get smsLimitTitle => 'Androids SMS-grense er for lav';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Denne telefonen ber om bekreftelse når en app sender mer enn $limit SMS på kort tid. SOS-en din trenger $needed ($parts per kontakt): hvis ingen bekrefter, blir en del ikke sendt.\n\nØk grensen til minst $needed (i LineageOS: Trust → «SMS message limit») og start telefonen på nytt for sikkerhets skyld: på noen telefoner trer endringen først i kraft etter omstart. Eller bruk færre kontakter eller en kortere tilpasset melding.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Denne telefonen ber om bekreftelse før en app sender en SMS («Always confirm»): hvis ingen bekrefter, blir SOS-en din ikke sendt.\n\nVelg en grense på minst $needed (i LineageOS: Trust → «SMS message limit») og start telefonen på nytt for sikkerhets skyld: på noen telefoner trer endringen først i kraft etter omstart.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Ikke beskyttet — denne profilen oppdager ikke fall. Slå på Inaktivitetsmonitoren.';

  @override
  String get homeFallUnavailable => 'Ikke tilgjengelig i denne profilen';

  @override
  String homeAlertPaused(String time) {
    return 'Pauset til $time';
  }

  @override
  String get a11ySosHint =>
      'Hold inne i 3 sekunder for å varsle kontaktene dine';

  @override
  String get a11ySosLongPress => 'sende en SOS';

  @override
  String get a11ySosCountdown =>
      'SOS om 3 sekunder. Dobbelttrykk for å avbryte.';

  @override
  String get a11yStopLabel => 'Slå av Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Hold inne i 2 sekunder. Stopper all overvåking og lukker appen.';

  @override
  String get a11yStopLongPress => 'stoppe overvåkingen og lukke appen';

  @override
  String get a11yStopCountdown =>
      'Slås av om 2 sekunder. Dobbelttrykk for å avbryte.';

  @override
  String get a11yAlarmCancelHint =>
      'Hold inne i 2 sekunder for å avbryte alarmen';

  @override
  String get a11yAlarmCancelLongPress => 'avbryte alarmen';

  @override
  String get a11yAlarmCancelCountdown =>
      'Alarmen avbrytes om 2 sekunder. Dobbelttrykk for å beholde den.';

  @override
  String get a11yMotionOk => 'Bevegelsessensor aktiv';

  @override
  String get a11yMotionOff => 'Bevegelsessensor ikke tillatt';

  @override
  String a11yBattery(int level) {
    return 'Batteri $level %';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Batteri $level %, begrenset av Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS-nøyaktighet $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: ingen posisjon ennå';

  @override
  String get a11yAddContact => 'Legg til kontakt';

  @override
  String a11yDeleteContact(String number) {
    return 'Slett $number';
  }

  @override
  String get a11yStopTracking => 'Stopp Live Tracking';

  @override
  String get contactCheckTitle => 'Er landskoden riktig?';

  @override
  String contactCheckBody(String number) {
    return 'SOS-en din sendes til $number. Hvis landskoden er feil, skriv nummeret med + og landskode.';
  }

  @override
  String get contactCheckSave => 'Ja, lagre';

  @override
  String get contactCheckEdit => 'Rett';

  @override
  String get onboardingPermLocation => 'GPS / Posisjon';

  @override
  String get onboardingPermNotifications => 'Varsler';

  @override
  String get onboardingPermActivity => 'Fysisk aktivitet';

  @override
  String get onboardingPermSensors => 'Bevegelsessensorer';

  @override
  String get onboardingSettingsLocation => 'Posisjon';

  @override
  String get onboardingSettingsSensors => 'Sensorer';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Innstillinger → Apper → Oksigenia SOS → Tillatelser → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Trinn 1 ferdig: Android har vist sikkerhetsvarselet sitt.';

  @override
  String get onboardingSmsStep2 => '2. Åpne Innstillinger (knappen nedenfor).';

  @override
  String get onboardingSmsStep3 =>
      '3. Trykk på ⋮ (øverst til høyre) → «Tillat begrensede innstillinger» → PIN-kode.';

  @override
  String get onboardingSmsStep4 => '4. Tillatelser → SMS → Tillat.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: jeg drar ut kl. $start og er tilbake kl. $back. Hvis du ikke har hørt fra meg kl. $deadline, ring $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Rute: $note';
  }

  @override
  String get smsPlanStartPoint => 'Jeg starter her:';

  @override
  String get smsPlanNoFix => 'Ingen GPS-posisjon ved start.';

  @override
  String get smsPlanBack => 'OKSIGENIA: jeg er tilbake og har det bra.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: jeg blir sen, nå tilbake kl. $back. Hvis du ikke har hørt fra meg kl. $deadline, ring $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Ikke tilbake: jeg skulle være tilbake kl. $time.';
  }

  @override
  String get alertOverdueBody =>
      'Du har ikke kommet tilbake fra turplanen din.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Du skulle være tilbake kl. $time';
  }

  @override
  String get planReminderTitle => 'Er du tilbake?';

  @override
  String planReminderBody(String time) {
    return 'Svar før kl. $time, ellers varsler jeg kontaktene dine.';
  }

  @override
  String planCardBack(String time) {
    return 'Tilbake kl. $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Ellers varsler jeg kontaktene dine kl. $time';
  }

  @override
  String get planBack => 'Jeg er tilbake';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Turplan';

  @override
  String get planRowSub => 'Kontaktene dine vet når du er tilbake';

  @override
  String get planRowAction => 'Forbered';

  @override
  String planOverdueTitle(String time) {
    return 'Er du tilbake? Du skulle komme kl. $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Jeg varsler kontaktene dine kl. $time, om $left';
  }

  @override
  String get planSnoozedTitle => 'Du har det bra, men du er ikke tilbake ennå';

  @override
  String planSnoozedAsk(String time) {
    return 'Jeg spør deg igjen kl. $time';
  }

  @override
  String get planSentOne => 'Sendt til kontakten din';

  @override
  String planSentAll(String count) {
    return 'Sendt til de $count kontaktene dine';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Sendt til $sent av $total. Jeg fortsetter å prøve de andre';
  }

  @override
  String get planSentNone =>
      'Kontaktene dine har den ikke ennå: jeg fortsetter å prøve';

  @override
  String get planLate => 'Jeg blir sen';

  @override
  String get planLateTitle => 'Hvor mye senere?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, tilbake kl. $time';
  }

  @override
  String get planDetailCalm =>
      'Planen gjelder allerede på telefonen din: kommer du ikke tilbake, går alarmen likevel.';

  @override
  String get planEnded => 'Planen er avsluttet. Jeg har sagt at du har det bra';

  @override
  String get planEndedNoSignal =>
      'Planen er avsluttet. Jeg sier fra så snart det er dekning';

  @override
  String get planEndedNotSent =>
      'Planen er avsluttet. Kontaktene dine fikk den aldri.';

  @override
  String get planStopTitle => 'Du har en turplan i gang';

  @override
  String get planStopBody =>
      'Stopper du nå, vet ikke kontaktene dine at du er tilbake.';

  @override
  String get planStopBack => 'Jeg er tilbake: si fra og stopp';

  @override
  String get planScreenTitle => 'Turplan';

  @override
  String get planBackAtLabel => 'Tilbake kl.';

  @override
  String planIn(String time) {
    return 'om $time';
  }

  @override
  String get planDeadlineLabel => 'Er jeg ikke tilbake, varsel kl.';

  @override
  String get planRouteLabel => 'Rute (valgfritt)';

  @override
  String get planRouteHint => 'Besseggen fra Memurubu';

  @override
  String get planWhoLabel => 'Til hvem';

  @override
  String get planNoContacts => 'Legg først til en nødkontakt.';

  @override
  String get planNoneChosen => 'Velg minst én kontakt';

  @override
  String get planWhatTheyGet => 'Dette får de';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Send planen';

  @override
  String get planSending => 'Sender…';

  @override
  String get afterOkTitle => 'Ok, jeg holder fortsatt vakt';

  @override
  String get afterOkNobody => 'Kontaktene dine har ikke fått noe.';

  @override
  String get afterOkHeading => 'Så alarmen ikke går igjen under dette stoppet';

  @override
  String afterOkPause(String time) {
    return 'Pause $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Fortsetter av seg selv kl. $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Bytt til $time';
  }

  @override
  String get afterOkLongerDetail => 'Fra nå av, til du endrer det';

  @override
  String get afterOkKeep => 'La det være';

  @override
  String afterOkKeepDetail(String time) {
    return 'Blir på $time';
  }

  @override
  String get afterOkAutoClose => 'Velger du ingenting, blir alt som det er.';
}
