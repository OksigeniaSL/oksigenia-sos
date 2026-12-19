// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Protetto';

  @override
  String get statusConnecting => 'Connessione satelliti...';

  @override
  String get statusLocationFixed => 'Posizione aggiornata';

  @override
  String get statusSent => 'Allerta inviata con successo.';

  @override
  String get alarmSendingNow => 'Invio dell\'allerta…';

  @override
  String get alarmSendFailed => 'SOS non inviato';

  @override
  String get btnRetry => 'Riprova';

  @override
  String get statusSendFailed => '⚠️ SOS non inviato';

  @override
  String get statusSendFailedBody =>
      'Non è stato possibile inviare alcun SMS. Controlla copertura e contatti, poi riprova.';

  @override
  String get statusSendRetrying =>
      'Non è ancora arrivato a tutti i contatti (niente rete?). Nuovo tentativo automatico.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Riprende tra $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 TRACCIAMENTO LIVE — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ STO BENE — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Allerta inviata a $sent contatti su $total';
  }

  @override
  String get sentBeaconInfo =>
      'Se ti sposti di oltre 300 m, la tua nuova posizione viene inviata ai tuoi contatti.';

  @override
  String get sentStopExplain =>
      'Il pulsante qui sotto ferma gli invii della posizione e i nuovi tentativi in sospeso. Premilo solo quando sei al sicuro.';

  @override
  String get btnSafeStop => 'Sono al sicuro: avvisa e ferma';

  @override
  String statusError(Object error) {
    return 'Errore: $error';
  }

  @override
  String get menuWeb => 'Sito Ufficiale';

  @override
  String get menuSupport => 'Supporto Tecnico';

  @override
  String get menuLanguages => 'Lingua';

  @override
  String get menuSettings => 'Impostazioni';

  @override
  String get menuPrivacy => 'Privacy e Note Legali';

  @override
  String get menuDonate => 'Dona';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Cresci;';

  @override
  String panicMessage(Object link) {
    return '🆘 *ALLERTA OKSIGENIA* 🆘\n\nHo bisogno di aiuto urgente.\n📍 Posizione: $link\n\nRespira > Inspira > Cresci;';
  }

  @override
  String get settingsTitle => 'Impostazioni SOS';

  @override
  String get settingsLabel => 'Telefono di Emergenza';

  @override
  String get settingsHint => 'Es: +39 333 123 4567';

  @override
  String get settingsSave => 'Salva';

  @override
  String get settingsSavedMsg => 'Contatto salvato con successo';

  @override
  String get errorNoContact => '⚠️ Configura prima un contatto!';

  @override
  String get autoModeLabel => 'Rilevamento Cadute';

  @override
  String get autoModeDescription => 'Monitora impatti violenti.';

  @override
  String get inactivityModeLabel => 'Monitor Inattività';

  @override
  String get inactivityModeDescription =>
      'Avvisa se non viene rilevato alcun movimento.';

  @override
  String get alertFallDetected => 'Impatto rilevato!';

  @override
  String get alertFallBody => 'Rilevata caduta grave. Tutto bene?';

  @override
  String get alertInactivityDetected => 'Inattività rilevata!';

  @override
  String get alertInactivityBody => 'Nessun movimento rilevato. Tutto bene?';

  @override
  String get btnImOkay => 'Sto bene';

  @override
  String get disclaimerTitle => '⚠️ Note legali e privacy';

  @override
  String get disclaimerText =>
      'Oksigenia SOS è uno strumento di supporto, non sostituisce i servizi di emergenza professionali. Il suo funzionamento dipende da fattori esterni: batteria, segnale GPS e copertura mobile.\n\nAttivando questa app, accetti che il software venga fornito \'così com\'è\' e sollevi gli sviluppatori da responsabilità legali per guasti tecnici. Sei responsabile della tua sicurezza.\n\nCosti Servizio SMS: Tutti i costi dei messaggi sono a carico dell\'utente secondo le tariffe del proprio operatore. Oksigenia non copre né addebita questi messaggi.';

  @override
  String get btnAccept => 'Accetto il rischio';

  @override
  String get btnDecline => 'Esci';

  @override
  String get privacyTitle => 'Termini e Privacy';

  @override
  String get privacyPolicyContent =>
      'Informativa sulla privacy e termini\n\n1. Nessuna raccolta dati\nOksigenia SOS opera localmente. Non carichiamo dati sul cloud né vendiamo le tue informazioni.\n\n2. Permessi\n- Posizione: Per le coordinate in caso di allerta.\n- SMS: Esclusivamente per inviare il messaggio di soccorso.\n\n3. Limitazione di responsabilità\nApp fornita \'così com\'è\'. Non siamo responsabili per mancanze di copertura o guasti hardware.';

  @override
  String get advSettingsTitle => 'Funzioni Avanzate';

  @override
  String get advSettingsSubtitle => 'Multi-contatto, Tracking GPS...';

  @override
  String get dialogCommunityTitle => '💎 Comunità Oksigenia';

  @override
  String get dialogCommunityBody =>
      'Questa è la versione Community (Gratuita).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Abbonati a PRO per sbloccare contatti multipli e monitoraggio in tempo reale.';

  @override
  String get btnDonate => 'Offrimi un caffè ☕';

  @override
  String get btnSubscribe => 'Abbonati';

  @override
  String get btnClose => 'Chiudi';

  @override
  String get permSmsTitle => 'Pericolo! Permesso SMS bloccato';

  @override
  String get permSmsBody =>
      'L\'app non può inviare avvisi anche con contatti salvati.';

  @override
  String get permSmsButton => 'Attiva SMS nelle Impostazioni';

  @override
  String get restrictedSettingsTitle => 'Impostazioni Limitate';

  @override
  String get restrictedSettingsBody =>
      'Android ha limitato questo permesso perché l\'app è stata installata manualmente (side-loaded).';

  @override
  String get contactsTitle => 'Contatti di Emergenza';

  @override
  String get contactsSubtitle =>
      'Il primo (Principale) riceverà il tracking GPS.';

  @override
  String get contactsAddHint => 'Aggiungi numero';

  @override
  String get contactsEmpty =>
      '⚠️ Nessun contatto. L\'allerta non verrà inviata.';

  @override
  String get messageTitle => 'Messaggio Personalizzato';

  @override
  String get messageSubtitle => 'Inviato prima delle coordinate.';

  @override
  String get messageHint => 'Es: Diabetico. Percorso Nord...';

  @override
  String get trackingTitle => 'Monitoraggio GPS';

  @override
  String get trackingSubtitle =>
      'Invia la posizione al contatto Principale ogni X tempo.';

  @override
  String get trackOff => '❌ Disattivato';

  @override
  String get track30 => '⏱️ Ogni 30 min';

  @override
  String get track60 => '⏱️ Ogni ora';

  @override
  String get track120 => '⏱️ Ogni 2 ore';

  @override
  String get inactivityTimeTitle => 'Tempo prima dell\'Allerta';

  @override
  String get inactivityTimeSubtitle =>
      'Quanto tempo senza movimenti prima dell\'allarme?';

  @override
  String get ina30s => '🧪 30 sec (modalità test)';

  @override
  String get ina1h => '⏱️ 1 ora (Consigliato)';

  @override
  String get ina2h => '⏱️ 2 ore (Pausa lunga)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Con un tempo breve, l\'allarme può scattare durante una pausa o con il telefono fermo nello zaino. Suona per 30 s prima di avvisare i tuoi contatti, così puoi fermarlo.';

  @override
  String get testModeWarning =>
      'Modalità di prova: l\'allarme scatta tra 30 s.';

  @override
  String get toastHoldToSOS => 'Tieni premuto per SOS';

  @override
  String get donateDialogTitle => '💎 Sostieni il Progetto';

  @override
  String get donateDialogBody =>
      'Questa app è un software Libero e Open Source. Se ti aiuta a restare al sicuro, offrici un caffè.';

  @override
  String get donateBtn => 'Dona con PayPal';

  @override
  String get donateClose => 'Chiudi';

  @override
  String get alertSendingIn => 'Avviso i tuoi contatti tra';

  @override
  String get alertCancel => 'Annulla';

  @override
  String get warningKeepAlive =>
      'Lascia l\'app aperta in background. Se la chiudi scorrendola via dalle app recenti, la protezione potrebbe fermarsi.';

  @override
  String get aboutTitle => 'Informazioni';

  @override
  String get menuShareLog => 'Condividi il registro';

  @override
  String get menuShareLogSubtitle =>
      'Per segnalare un problema. Numeri nascosti, posizioni arrotondate a circa 100 m.';

  @override
  String get shareLogEmpty => 'Non c\'è ancora un registro.';

  @override
  String get shadowModeTitle => 'Modalità registrazione (beta)';

  @override
  String get shadowModeBody =>
      'Annota gli urti oltre 4 G e come finiscono, con i dati del sensore, per regolare il rilevamento delle cadute, anche nell\'Equitazione, che ancora non ce l\'ha. E ogni 2 s, se il telefono si muove e a che velocità vai, per regolare l\'inattività. Nel Parapendio annota il volo: decollo, atterraggio e se avrebbe chiesto (attiva il Monitor Inattività). Non suona mai e non cambia l\'allarme. Usa il GPS, un po\' più di batteria e fino a 25 MB. Si invia con «Condividi il registro».';

  @override
  String get homeAlertDndSilent =>
      '«Non disturbare» silenzia tutto: l\'allarme non suonerà. Tocca per sistemare.';

  @override
  String get dndDialogTitle => 'L\'allarme non può suonare';

  @override
  String get dndDialogBody =>
      '«Non disturbare» è in silenzio totale (o in una modalità che non lascia passare le sveglie). Così Android zittisce qualsiasi allarme, la vibrazione e lo schermo. L\'SMS di SOS parte comunque alla fine del conto alla rovescia, e la torcia lampeggia durante l\'allarme. Lascia passare le sveglie nelle impostazioni di «Non disturbare».';

  @override
  String get dndOpenSettings => 'Impostazioni di «Non disturbare»';

  @override
  String get dndAllowAccess => 'Lascia passare l\'allarme';

  @override
  String get dndAccessExplain =>
      'Su questa versione di Android l\'app può ignorare «Non disturbare» mentre suona il suo allarme, se le dai l\'accesso a «Non disturbare».';

  @override
  String get backstopTitle => 'Oksigenia SOS ha smesso di sorvegliare';

  @override
  String get backstopBody =>
      'Android ha chiuso l\'app. Aprila per essere di nuovo protetto.';

  @override
  String get keepAliveTitle => 'Evitare che Android la chiuda';

  @override
  String get keepAliveIntro =>
      'Alcuni telefoni chiudono le app in background anche con la batteria senza restrizioni, e la protezione si ferma senza avvisare.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Impostazioni › Batteria › Limiti di utilizzo in background › «App mai sospese» e aggiungi Oksigenia SOS. Nella batteria dell\'app, «Senza restrizioni».';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi e POCO: attiva il suo «Avvio automatico», metti il risparmio batteria su «Nessuna restrizione» e bloccala con il lucchetto nelle app recenti.';

  @override
  String get keepAliveHuawei =>
      'Huawei e Honor: in «Avvio app», gestiscila manualmente con i tre interruttori attivi, e bloccala con il lucchetto nelle app recenti.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme e OnePlus: consenti l\'avvio automatico e l\'attività in background, e non ottimizzare la sua batteria. Controlla dopo ogni aggiornamento.';

  @override
  String get keepAliveOther =>
      'Nella batteria dell\'app, «Senza restrizioni». Se usi il risparmio estremo, aggiungila alle app essenziali.';

  @override
  String get keepAliveOpenSettings => 'Apri le impostazioni';

  @override
  String get keepAliveUnusedOff =>
      'Android può metterla in pausa e toglierle i permessi se non la apri per mesi.';

  @override
  String get keepAliveUnusedOk =>
      'Android non la metterà in pausa anche se non la apri.';

  @override
  String get keepAliveUnusedFix => 'Evitalo';

  @override
  String get homeAlertUnusedPause =>
      'Android può mettere in pausa Oksigenia se non la apri per mesi. Tocca per evitarlo.';

  @override
  String get indicatorSensor => 'Sensore';

  @override
  String get indicatorNoSensor => 'Nessun sensore';

  @override
  String get gpsSearching => 'Ricerca…';

  @override
  String get gpsNoPermission => 'Senza permesso';

  @override
  String smsCauseFall(String time) {
    return 'Possibile caduta alle $time, allarme non annullato.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Fermo dalle $time, allarme non annullato.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Ho premuto SOS alle $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Posizione delle $time, non attuale:';
  }

  @override
  String get smsNoFix =>
      'Ancora nessuna posizione GPS: arriverà appena la avrò.';

  @override
  String get smsWhatToDo =>
      'Chiamami. Se non rispondo, chiama i soccorsi e dai queste coordinate.';

  @override
  String get smsWhatToDoNoFix =>
      'Chiamami. Se non rispondo, chiama i soccorsi.';

  @override
  String get smsTestHeader =>
      'PROVA di Oksigenia SOS, NON è un\'emergenza: non chiamare nessuno. Un vero allarme è così:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: batteria al $pct%, il mio telefono si spegnerà presto e smetterà di sorvegliarmi. Non è un SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Ultima posizione $time:';
  }

  @override
  String get smsNoPosition => 'Nessuna posizione GPS.';

  @override
  String get sentYourPosition => 'La tua posizione';

  @override
  String sentPositionFrom(String time) {
    return 'La tua posizione alle $time';
  }

  @override
  String get sentCoordinatesCopied => 'Coordinate copiate';

  @override
  String sentCallNumber(String number) {
    return 'Chiama il $number';
  }

  @override
  String get welcomeDialogTitle => 'Avvisare il tuo contatto';

  @override
  String welcomeDialogBody(String number) {
    return 'Mandare a $number un SMS che spiega cosa riceverà se scatta un allarme e cosa fare?';
  }

  @override
  String get welcomeSend => 'Invia';

  @override
  String get welcomeLater => 'Non ora';

  @override
  String get welcomeSent => 'Messaggio inviato';

  @override
  String get welcomeFailed => 'Impossibile inviare il messaggio';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: ti ho messo come contatto di emergenza. Se cado e non mi muovo, o premo SOS, riceverai un SMS che inizia con SOS OKSIGENIA con la mia posizione. Allora chiamami; se non rispondo, chiama i soccorsi e dai le coordinate. Non serve rispondere.';

  @override
  String get bandProtected => 'Protetto';

  @override
  String get bandPaused => 'In pausa';

  @override
  String get bandUnprotected => 'Non protetto';

  @override
  String bandResumesAt(String time) {
    return 'Riprende da sola alle $time';
  }

  @override
  String get bandTurnOn => 'Attiva Cadute o Inattività';

  @override
  String get modeFalls => 'Cadute';

  @override
  String modeInactivity(String time) {
    return 'Inattività di $time';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Cadute e inattività di $time';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, urto di $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Fermo per $time';
  }

  @override
  String get warnNoContactTitle => 'Nessuno riceverà l\'SOS';

  @override
  String get warnNoContactWhy => 'Nessun contatto';

  @override
  String get warnDndTitle => 'L\'allarme non suonerà';

  @override
  String get warnDndWhy => '«Non disturbare» silenzia tutto';

  @override
  String warnBatteryTitle(String pct) {
    return 'Batteria al $pct%';
  }

  @override
  String get warnBatteryWhy => 'Ai tuoi contatti arriva un avviso all\'8%';

  @override
  String get verbAdd => 'Aggiungi';

  @override
  String get verbFix => 'Sistema';

  @override
  String get verbStop => 'Ferma';

  @override
  String get sosHoldHint => 'Tieni premuto 3 s per chiedere aiuto';

  @override
  String get holdHint => 'Tieni premuto';

  @override
  String get sentTitle => 'SOS inviato';

  @override
  String sentReachedOf(String sent, String total) {
    return 'A $sent contatti su $total.';
  }

  @override
  String get sentRetryingRest => 'Con gli altri continuo a provare.';

  @override
  String get sentStatusSent => 'Inviato';

  @override
  String sentStatusRetrying(String time) {
    return 'Senza rete, nuovo tentativo tra $time';
  }

  @override
  String get sentStatusNotSent => 'Non inviato';

  @override
  String get sentCopy => 'Copia';

  @override
  String get sentAltitude => 'quota';

  @override
  String get sentAccuracy => 'precisione';

  @override
  String get tileBattery => 'Batteria';

  @override
  String get alarmQuestion => 'Stai bene?';

  @override
  String get alarmWhatFall => 'Un urto forte, poi fermo.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Non ti muovi da $time.';
  }

  @override
  String get alarmWhatManual => 'Hai chiesto aiuto.';

  @override
  String get alarmIfNoAnswer => 'Se non rispondi, avviso i tuoi contatti tra';

  @override
  String get alarmHelpNow => 'Chiedi aiuto ora';

  @override
  String get alarmImOk => 'Sto bene';

  @override
  String get alarmSoundsUntil => 'Suona e vibra finché non rispondi';

  @override
  String get sentToYourContact => 'Al tuo contatto.';

  @override
  String sentToAllContacts(String total) {
    return 'Ai tuoi $total contatti.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: sto bene. L\'SOS delle $time è finito, non serve aiuto. Non arriveranno altri avvisi.';
  }

  @override
  String get verbImSafe => 'Al sicuro';

  @override
  String get safeDialogTitle => 'Sei al sicuro?';

  @override
  String get safeDialogBody =>
      'Avviso i tuoi contatti che stai bene e fermo gli avvisi di posizione.';

  @override
  String get safeDialogConfirm => 'Avvisa e ferma';

  @override
  String get landingQuestion => 'Sei atterrato bene?';

  @override
  String get landingWhat => 'Sei atterrato e non ti sei incamminato.';

  @override
  String get landingWalkHint => 'Se ti incammini, capisco che stai bene.';

  @override
  String get alertLandingBody => 'Nessuna risposta dopo l\'atterraggio.';

  @override
  String smsCauseLanding(String time) {
    return 'Nessuna risposta dopo l\'atterraggio alle $time.';
  }

  @override
  String get settingsLandingTitle => 'Chiedere dopo l\'atterraggio (in prova)';

  @override
  String get settingsLandingBody =>
      'Dopo un volo, se resti fermo o non ti incammini, chiede se stai bene. Senza risposta avvisa i tuoi contatti. Serve il monitor di inattività acceso.';

  @override
  String get settingsLandingWindow => 'Tempo per rispondere';

  @override
  String notifAnswerWithin(String time) {
    return 'Rispondi entro $time o avviso i tuoi contatti.';
  }

  @override
  String get aboutVersion => 'Versione';

  @override
  String get aboutDisclaimer => 'Note Legali';

  @override
  String get aboutPrivacy => 'Informativa Privacy';

  @override
  String get aboutSourceCode => 'Codice Sorgente (GitHub)';

  @override
  String get aboutLicenses => 'Licenze Software';

  @override
  String get aboutDevelopedBy => 'Sviluppato con ❤️ da Oksigenia';

  @override
  String get dialogClose => 'Chiudi';

  @override
  String get permSmsText =>
      'Permessi SMS mancanti. L\'app non può inviare allerta.';

  @override
  String get phoneLabel => 'Telefono (es. +39...)';

  @override
  String get btnAdd => 'Aggiungi';

  @override
  String get noContacts => 'Nessun contatto configurato.';

  @override
  String get inactivityTitle => 'Tempo di Inattività';

  @override
  String get invalidNumberWarning => 'Numero non valido o troppo corto';

  @override
  String get contactMain =>
      'Contatto principale — riceve anche il Tracciamento Live';

  @override
  String get inactivitySubtitle =>
      'Tempo senza movimento prima di chiedere aiuto.';

  @override
  String get dialogPermissionTitle => 'Come attivare i permessi';

  @override
  String get dialogPermissionStep1 =>
      '1. Tocca \'Vai alle impostazioni\' qui sotto.';

  @override
  String get dialogPermissionStep2 =>
      '2. Nella nuova schermata, tocca i 3 puntini (⠇) in alto a destra.';

  @override
  String get dialogPermissionStep3 =>
      '3. Seleziona \'Consenti impostazioni limitate\' (se visibile).';

  @override
  String get dialogPermissionStep4 => '4. Torna a questa app.';

  @override
  String get btnGoToSettings => 'Vai alle impostazioni';

  @override
  String get timerLabel => 'Timer';

  @override
  String get timerSeconds => 'sec';

  @override
  String get permSmsOk => 'Permesso SMS Attivo';

  @override
  String get permSensorsOk => 'Sensori Attivi';

  @override
  String get permNotifOk => 'Notifiche Attive';

  @override
  String get permSmsMissing => 'Permesso SMS Mancante';

  @override
  String get permSensorsMissing => 'Sensori Mancanti';

  @override
  String get permNotifMissing => 'Notifiche Mancanti';

  @override
  String get permOverlayMissing => 'Permesso Overlay Mancante';

  @override
  String get permDialogTitle => 'Permesso Richiesto';

  @override
  String get permSmsHelpTitle => 'Aiuto SMS';

  @override
  String get permGoSettings => 'Vai alle Impostaciones';

  @override
  String get gpsHelpTitle => 'Info sul GPS';

  @override
  String get gpsHelpBody =>
      'La precisione dipende dal chip fisico del telefono e dalla visuale diretta del cielo.\n\nAl chiuso, in garage o in galleria, il segnale satellitare non arriva e la posizione può essere approssimativa o nulla.\n\nOksigenia cercherà sempre di triangolare la migliore posizione possibile.';

  @override
  String get holdToCancel => 'Tieni premuto per annullare';

  @override
  String get statusMonitorStopped => 'Monitoraggio fermato.';

  @override
  String get statusScreenSleep => 'Spegnimento schermo...';

  @override
  String get btnRestartSystem => 'Riavvia sistema';

  @override
  String get smsDyingGasp => 'BATTERIA <5%. Sistema in arresto. Pos:';

  @override
  String get smsHelpMessage => 'AIUTO! Ho bisogno di assistenza urgente.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - aggiornamento (NON è un nuovo allarme):';

  @override
  String get batteryDialogTitle => 'Restrizione Batteria';

  @override
  String get btnDisableBatterySaver => 'Disattiva risparmio';

  @override
  String get batteryDialogBody =>
      'Il sistema sta limitando la batteria. Affinché SOS funzioni in background, seleziona \'Nessuna restrizione\' o \'Non ottimizzare\'.';

  @override
  String get permBgLocationTitle => 'GPS in background';

  @override
  String get bgLocationDialogBody =>
      'Quando scatta l\'allarme, il telefono è di solito in tasca con lo schermo spento. Perché l\'SOS parta con la tua posizione esatta in quel momento, Android richiede la localizzazione su «Consenti sempre».\n\nLa tua posizione non lascia mai il telefono: niente internet, niente cloud, niente tracker — viaggia solo dentro l\'SMS di SOS ai tuoi contatti.\n\nNella schermata successiva scegli «Consenti sempre».';

  @override
  String get whyPermsBgLocation =>
      'Rileva la tua posizione GPS a schermo spento o con l\'app in background — esattamente quando scatta un SOS. La posizione viene inviata solo dentro l\'SMS di SOS ai tuoi contatti; non lascia mai il telefono in altro modo.';

  @override
  String get btnEnableBgLocation => 'Consenti sempre';

  @override
  String get permLocMissing => 'Permesso posizione mancante';

  @override
  String get slideStopSystem => 'Tieni premuto per fermare tutto';

  @override
  String get onboardingTitle => 'Configura il tuo sistema di sicurezza';

  @override
  String get onboardingSubtitle =>
      'Questi permessi sono essenziali affinché Oksigenia SOS possa proteggerti sul campo.';

  @override
  String get onboardingGrant => 'Concedi';

  @override
  String get onboardingGranted => 'Concesso ✓';

  @override
  String get onboardingNext => 'Continua';

  @override
  String get onboardingFinish => 'Pronto — apri l\'app';

  @override
  String get onboardingMandatory => 'Necessario per attivare il monitoraggio';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get fullScreenIntentTitle => 'Allarme su Schermo Bloccato';

  @override
  String get fullScreenIntentBody =>
      'Permette all\'allarme di apparire sopra lo schermo bloccato. Senza questo, l\'allarme suona ma lo schermo non si accende. Su Android 14+: Impostazioni → App → Oksigenia SOS → Notifiche a schermo intero.';

  @override
  String get btnEnableFullScreenIntent => 'Attiva';

  @override
  String get pauseMonitoringSheet =>
      'Metti in pausa tutto il monitoraggio per… (riprende da solo)';

  @override
  String get pauseTitle => 'Monitoraggio in pausa';

  @override
  String get pauseResumeNow => 'Riprendi ora';

  @override
  String get pauseResumedMsg => 'Monitoraggio ripreso';

  @override
  String get pauseHoldHint => 'Tieni premuto per mettere in pausa';

  @override
  String get pauseSec5 => '5 secondi';

  @override
  String get liveTrackingTitle => 'Tracciamento Live';

  @override
  String get liveTrackingSubtitle =>
      'Invia la tua posizione GPS via SMS a intervalli regolari.';

  @override
  String get liveTrackingInterval => 'Intervallo di invio';

  @override
  String get liveTrackingShutdownReminder => 'Promemoria spegnimento';

  @override
  String get liveTrackingNoReminder => '❌ Nessun promemoria';

  @override
  String get liveTrackingReminder2h => '⏰ Dopo 2 ore';

  @override
  String get liveTrackingReminder3h => '⏰ Dopo 3 ore';

  @override
  String get liveTrackingReminder4h => '⏰ Dopo 4 ore';

  @override
  String get liveTrackingReminder5h => '⏰ Dopo 5 ore';

  @override
  String get liveTrackingLegalTitle => '⚠️ Costi SMS';

  @override
  String get liveTrackingLegalBody =>
      'Il Tracciamento Live invia un SMS per intervallo al tuo contatto principale. Si applicano le tariffe del tuo operatore. Sei l\'unico responsabile di tutti i costi di messaggistica.';

  @override
  String get liveTrackingActivate => 'Attiva tracciamento';

  @override
  String get liveTrackingDeactivate => 'Disattiva';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Prossimo aggiornamento in $time';
  }

  @override
  String get liveTrackingCardTitle => 'Tracciamento Live Attivo';

  @override
  String get liveTrackingPausedSOS => 'In pausa — SOS attivo';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Modalità test: Tracciamento invierà ogni $time.';
  }

  @override
  String get selectLanguage => 'Seleziona lingua';

  @override
  String get whyPermsTitle => 'Perché queste autorizzazioni?';

  @override
  String get whyPermsSms =>
      'Invia avvisi di emergenza via SMS ai tuoi contatti. Funziona senza internet.';

  @override
  String get whyPermsLocation =>
      'Include le coordinate GPS nell\'avviso in modo che i soccorritori sappiano esattamente dove sei.';

  @override
  String get whyPermsNotifications =>
      'Mostra lo stato di monitoraggio e consente di annullare un falso allarme dalla schermata di blocco.';

  @override
  String get whyPermsActivity =>
      'Rileva i pattern di movimento per evitare falsi allarmi durante la camminata o la corsa.';

  @override
  String get whyPermsSensors =>
      'Legge l\'accelerometro per rilevare la forza G di una caduta.';

  @override
  String get whyPermsBattery =>
      'Impedisce ad Android di chiudere l\'app durante il monitoraggio in background.';

  @override
  String get whyPermsFullScreen =>
      'Mostra l\'allarme sopra la schermata di blocco per rispondere senza sbloccare.';

  @override
  String get sentinelGreen => 'Sistema attivo';

  @override
  String get sentinelYellow => 'Impatto rilevato. Analisi in corso…';

  @override
  String get sentinelOrange => 'Allarme imminente!';

  @override
  String get sentinelRed => 'Allarme attivo';

  @override
  String get activityProfileTitle => 'Profilo attività';

  @override
  String get activityProfileSubtitle =>
      'Scegli l\'attività più simile alla tua: decide quale urto conta come caduta e quanto si aspetta prima dell\'allarme.';

  @override
  String get profileTrekking => 'Trekking / Escursionismo';

  @override
  String get profileTrekkingDesc =>
      'Predefinito. Camminate all\'aperto con il telefono in tasca o nello zaino. Sensibilità bilanciata.';

  @override
  String get profileRunning => 'Running (strada)';

  @override
  String get profileRunningDesc =>
      'Corsa su asfalto o pavimentazione dura. Soglia di impatto più alta (10G) e rilevatore di cadenza adattivo — gestisce il regime sostenuto della forza orizzontale della corsa che rompe il rilevatore di cadenza standard.';

  @override
  String get profileTrailMtb => 'Trail / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Soglia di impatto più alta e cadenza più permissiva — la vibrazione costante su terreno irregolare causerebbe falsi allarmi con le impostazioni standard.';

  @override
  String get profileMountaineering => 'Alpinismo';

  @override
  String get profileMountaineeringDesc =>
      'Stessa base del trekking con finestra di osservazione estesa a 90 secondi, per recuperi lenti su terreno tecnico.';

  @override
  String get profileParagliding => 'Parapendio';

  @override
  String get profileParaglidingDesc =>
      'Il rilevamento automatico delle cadute è disattivato — l\'accelerometro non può distinguere manovre di volo da una caduta reale. SOS manuale e monitor di inattività restano attivi.';

  @override
  String get profileKayak => 'Kayak / Sport acquatici';

  @override
  String get profileKayakDesc =>
      'Il rilevamento automatico delle cadute è disattivato — l\'acqua attutisce gli impatti e il movimento di galleggiamento non è informativo. Usa il monitor di inattività e l\'SOS manuale.';

  @override
  String get profileEquitation => 'Equitazione';

  @override
  String get profileEquitationDesc =>
      'Il rilevamento automatico delle cadute è disattivato — la cadenza del cavallo (trotto, galoppo) interferisce con il rilevatore del passo umano. Il monitor di inattività e l\'SOS manuale ti proteggono durante la cavalcata.';

  @override
  String get profileProfessional => 'Professionale / Soccorso';

  @override
  String get profileProfessionalDesc =>
      'Finestra di osservazione estesa a 120 secondi per uso operativo avanzato dove il recupero dopo una caduta può superare i tempi standard.';

  @override
  String get homeAlertSensorPermDenied => 'Permesso sensori negato';

  @override
  String get homeConfirmTitleImpact => 'Rilevamento impatti';

  @override
  String get homeConfirmTitleObservation => 'Osservazione';

  @override
  String get homeConfirmTitleGps => 'Intervallo GPS';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Attivo, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Disattivo';

  @override
  String get homeProfileNoFallWarning =>
      'Questo profilo non rileva cadute. Attiva il Monitor Inattività; il pulsante SOS funziona sempre.';

  @override
  String get homeActionApply => 'Applica';

  @override
  String get smsBeaconDistance => 'dal punto del SOS.';

  @override
  String get homeBeaconBanner =>
      'Invio della posizione al contatto dopo l\'SOS — tocca per fermare';

  @override
  String get beaconStopped => 'Avvisi di movimento interrotti';

  @override
  String get smsLimitBanner =>
      'Limite SMS troppo basso: il tuo SOS potrebbe non partire';

  @override
  String get smsLimitTitle => 'Il limite SMS di Android è troppo basso';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Questo telefono chiede conferma quando un\'app invia più di $limit SMS in poco tempo. Il tuo SOS ne richiede $needed ($parts per contatto): se nessuno conferma, una parte non verrà inviata.\n\nAlza il limite ad almeno $needed (su LineageOS: Trust → Limite invio SMS) e riavvia il telefono per sicurezza: su alcuni telefoni la modifica si applica solo dopo il riavvio. Oppure usa meno contatti o un messaggio personalizzato più breve.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Questo telefono chiede conferma prima che un\'app invii qualsiasi SMS («Conferma sempre»): se nessuno conferma, il tuo SOS non verrà inviato.\n\nScegli un limite di almeno $needed (su LineageOS: Trust → Limite invio SMS) e riavvia il telefono per sicurezza: su alcuni telefoni la modifica si applica solo dopo il riavvio.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Non protetto — questo profilo non rileva le cadute. Attiva il Monitor Inattività.';

  @override
  String get homeFallUnavailable => 'Non disponibile con questo profilo';

  @override
  String homeAlertPaused(String time) {
    return 'In pausa fino alle $time';
  }

  @override
  String get a11ySosHint =>
      'Tieni premuto 3 secondi per avvisare i tuoi contatti';

  @override
  String get a11ySosLongPress => 'inviare un SOS';

  @override
  String get a11ySosCountdown =>
      'SOS tra 3 secondi. Tocca due volte per annullare.';

  @override
  String get a11yStopLabel => 'Arresta Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Tieni premuto 2 secondi. Ferma tutto il monitoraggio e chiude l\'app.';

  @override
  String get a11yStopLongPress => 'fermare il monitoraggio e chiudere l\'app';

  @override
  String get a11yStopCountdown =>
      'Si arresta tra 2 secondi. Tocca due volte per annullare.';

  @override
  String get a11yAlarmCancelHint =>
      'Tieni premuto 2 secondi per annullare l\'allarme';

  @override
  String get a11yAlarmCancelLongPress => 'annullare l\'allarme';

  @override
  String get a11yAlarmCancelCountdown =>
      'L\'allarme si annulla tra 2 secondi. Tocca due volte per mantenerlo.';

  @override
  String get a11yMotionOk => 'Sensore di movimento attivo';

  @override
  String get a11yMotionOff => 'Sensore di movimento non autorizzato';

  @override
  String a11yBattery(int level) {
    return 'Batteria $level%';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Batteria $level%, limitata da Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS preciso a $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: ancora nessuna posizione';

  @override
  String get a11yAddContact => 'Aggiungi contatto';

  @override
  String a11yDeleteContact(String number) {
    return 'Elimina $number';
  }

  @override
  String get a11yStopTracking => 'Ferma il tracciamento live';

  @override
  String get contactCheckTitle => 'Il prefisso del paese è corretto?';

  @override
  String contactCheckBody(String number) {
    return 'Il tuo SOS sarà inviato al $number. Se il prefisso è sbagliato, scrivi il numero con + e il prefisso del paese.';
  }

  @override
  String get contactCheckSave => 'Sì, salva';

  @override
  String get contactCheckEdit => 'Correggi';

  @override
  String get onboardingPermLocation => 'GPS / Posizione';

  @override
  String get onboardingPermNotifications => 'Notifiche';

  @override
  String get onboardingPermActivity => 'Attività fisica';

  @override
  String get onboardingPermSensors => 'Sensori di movimento';

  @override
  String get onboardingSettingsLocation => 'Posizione';

  @override
  String get onboardingSettingsSensors => 'Sensori';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Impostazioni → App → Oksigenia SOS → Autorizzazioni → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Passo 1 fatto: Android ha mostrato il suo avviso di sicurezza.';

  @override
  String get onboardingSmsStep2 => '2. Apri Impostazioni (pulsante qui sotto).';

  @override
  String get onboardingSmsStep3 =>
      '3. Tocca ⋮ (in alto a destra) → «Consenti impostazioni limitate» → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Autorizzazioni → SMS → Consenti.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: parto alle $start e torno alle $back. Se alle $deadline non hai mie notizie, chiama il $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Percorso: $note';
  }

  @override
  String get smsPlanStartPoint => 'Parto da qui:';

  @override
  String get smsPlanNoFix => 'Nessuna posizione GPS alla partenza.';

  @override
  String get smsPlanBack => 'OKSIGENIA: giro finito, sto bene.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: faccio tardi, ora torno alle $back. Se alle $deadline non hai mie notizie, chiama il $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Mancato rientro: dovevo tornare alle $time.';
  }

  @override
  String get alertOverdueBody => 'Mancato rientro dal tuo piano di uscita.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Mancato rientro: dovevi tornare alle $time';
  }

  @override
  String get planReminderTitle => 'Sei di ritorno?';

  @override
  String planReminderBody(String time) {
    return 'Rispondi entro le $time o avviso i tuoi contatti.';
  }

  @override
  String planCardBack(String time) {
    return 'Torno alle $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Altrimenti avviso i tuoi contatti alle $time';
  }

  @override
  String get planBack => 'Sono di ritorno';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Piano di uscita';

  @override
  String get planRowSub => 'I tuoi contatti sapranno quando torni';

  @override
  String get planRowAction => 'Prepara';

  @override
  String planOverdueTitle(String time) {
    return 'Sei di ritorno? Dovevi tornare alle $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Avviso i tuoi contatti alle $time, tra $left';
  }

  @override
  String get planSnoozedTitle => 'Stai bene, ma non sei ancora di ritorno';

  @override
  String planSnoozedAsk(String time) {
    return 'Te lo richiedo alle $time';
  }

  @override
  String get planSentOne => 'Inviato al tuo contatto';

  @override
  String planSentAll(String count) {
    return 'Inviato ai tuoi $count contatti';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Inviato a $sent su $total. Con gli altri continuo a provare';
  }

  @override
  String get planSentNone =>
      'I tuoi contatti non l\'hanno ancora: continuo a provare';

  @override
  String get planLate => 'Faccio tardi';

  @override
  String get planLateTitle => 'Quanto più tardi?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, torno alle $time';
  }

  @override
  String get planDetailCalm =>
      'Il piano vale già sul tuo telefono: se non torni, l\'allarme scatta comunque.';

  @override
  String get planEnded => 'Piano concluso. Ho detto loro che stai bene';

  @override
  String get planEndedNoSignal =>
      'Piano concluso. Glielo dico appena c\'è campo';

  @override
  String get planEndedNotSent =>
      'Piano concluso. I tuoi contatti non l\'hanno mai ricevuto.';

  @override
  String get planStopTitle => 'Hai un piano di uscita in corso';

  @override
  String get planStopBody =>
      'Se fermi ora, i tuoi contatti non sapranno del tuo rientro.';

  @override
  String get planStopBack => 'Sono di ritorno: avvisa e ferma';

  @override
  String get planScreenTitle => 'Piano di uscita';

  @override
  String get planBackAtLabel => 'Torno alle';

  @override
  String planIn(String time) {
    return 'tra $time';
  }

  @override
  String get planDeadlineLabel => 'Se non torno, avviso alle';

  @override
  String get planRouteLabel => 'Percorso (facoltativo)';

  @override
  String get planRouteHint => 'Gran Paradiso dal Vittorio Emanuele';

  @override
  String get planWhoLabel => 'A chi';

  @override
  String get planNoContacts => 'Aggiungi prima un contatto di emergenza.';

  @override
  String get planNoneChosen => 'Scegli almeno un contatto';

  @override
  String get planWhatTheyGet => 'Cosa ricevono';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Invia il piano';

  @override
  String get planSending => 'Invio…';

  @override
  String get afterOkTitle => 'Ok, continuo a sorvegliare';

  @override
  String get afterOkNobody => 'I tuoi contatti non hanno ricevuto niente.';

  @override
  String get afterOkHeading => 'Perché non suoni di nuovo durante questa sosta';

  @override
  String afterOkPause(String time) {
    return 'Pausa di $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Riprende da sola alle $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Passa a $time';
  }

  @override
  String get afterOkLongerDetail => 'Da ora, finché non lo cambi';

  @override
  String get afterOkKeep => 'Lascia così';

  @override
  String afterOkKeepDetail(String time) {
    return 'Resta a $time';
  }

  @override
  String get afterOkAutoClose => 'Se non scegli niente, resta così.';
}
