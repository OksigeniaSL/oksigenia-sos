// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Protégé';

  @override
  String get statusConnecting => 'Connexion satellites...';

  @override
  String get statusLocationFixed => 'Position fixée';

  @override
  String get statusSent => 'Alerte envoyée avec succès.';

  @override
  String get alarmSendingNow => 'Envoi de l\'alerte…';

  @override
  String get alarmSendFailed => 'SOS non envoyé';

  @override
  String get btnRetry => 'Réessayer';

  @override
  String get statusSendFailed => '⚠️ SOS non envoyé';

  @override
  String get statusSendFailedBody =>
      'Aucun SMS n\'a pu être envoyé. Vérifiez la couverture et les contacts, puis réessayez.';

  @override
  String get statusSendRetrying =>
      'Tous les contacts ne l\'ont pas encore reçu (pas de réseau ?). Nouvel essai automatique.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Reprise dans $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 SUIVI EN DIRECT — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ TOUT VA BIEN — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alerte envoyée à $sent contact(s) sur $total';
  }

  @override
  String get sentBeaconInfo =>
      'Si vous vous déplacez de plus de 300 m, votre nouvelle position est envoyée à vos contacts.';

  @override
  String get sentStopExplain =>
      'Le bouton ci-dessous arrête les envois de position et les nouveaux essais en attente. N\'appuyez que lorsque vous êtes en sécurité.';

  @override
  String get btnSafeStop => 'Je suis en sécurité : prévenir et arrêter';

  @override
  String statusError(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get menuWeb => 'Site Officiel';

  @override
  String get menuSupport => 'Support Technique';

  @override
  String get menuLanguages => 'Langue';

  @override
  String get menuSettings => 'Paramètres';

  @override
  String get menuPrivacy => 'Confidentialité et Légal';

  @override
  String get menuDonate => 'Faire un don';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *ALERTE OKSIGENIA* 🆘\n\nBesoin d\'aide urgente.\n📍 Position : $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'Configuration SOS';

  @override
  String get settingsLabel => 'Téléphone d\'Urgence';

  @override
  String get settingsHint => 'Ex : +33 6 12 34 56 78';

  @override
  String get settingsSave => 'Enregistrer';

  @override
  String get settingsSavedMsg => 'Contact enregistré correctement';

  @override
  String get errorNoContact => '⚠️ Configurez d\'abord un contact !';

  @override
  String get autoModeLabel => 'Détection de Chute';

  @override
  String get autoModeDescription => 'Surveille les impacts sévères.';

  @override
  String get inactivityModeLabel => 'Moniteur d\'Inactivité';

  @override
  String get inactivityModeDescription =>
      'Alerte si aucun mouvement n\'est détecté.';

  @override
  String get alertFallDetected => 'Impact détecté !';

  @override
  String get alertFallBody => 'Chute sévère détectée. Ça va ?';

  @override
  String get alertInactivityDetected => 'Inactivité détectée !';

  @override
  String get alertInactivityBody => 'Aucun mouvement détecté. Ça va ?';

  @override
  String get btnImOkay => 'Je vais bien';

  @override
  String get disclaimerTitle => '⚠️ Avis juridique et confidentialité';

  @override
  String get disclaimerText =>
      'Oksigenia SOS est un outil de soutien et non un substitut aux services d\'urgence professionnels. Son fonctionnement dépend de facteurs externes : batterie, signal GPS et couverture mobile.\n\nEn activant cette application, vous acceptez que le logiciel soit fourni \'en l\'état\' et dégagez les développeurs de toute responsabilité légale en cas de défaillances techniques. Vous êtes responsable de votre propre sécurité.\n\nFrais de service SMS : Tous les coûts de messagerie sont à la charge de l\'utilisateur selon les tarifs de son opérateur mobile. Oksigenia ne couvre ni ne facture ces messages.';

  @override
  String get btnAccept => 'J\'accepte le risque';

  @override
  String get btnDecline => 'Quitter';

  @override
  String get privacyTitle => 'Conditions et Confidentialité';

  @override
  String get privacyPolicyContent =>
      'Politique de confidentialité et conditions\n\n1. Aucune collecte de données\nOksigenia SOS fonctionne localement. Nous ne téléchargeons aucune donnée sur le cloud et ne vendons pas vos informations.\n\n2. Permissions\n- Localisation : Pour les coordonnées en cas d\'alerte.\n- SMS : Exclusivement pour envoyer le message de détresse.\n\n3. Limitation de responsabilité\nL\'application est fournie \'telle quelle\'. Nous ne sommes pas responsables des pannes de réseau ou de matériel.';

  @override
  String get advSettingsTitle => 'Fonctions Avancées';

  @override
  String get advSettingsSubtitle => 'Multi-contacts, Suivi GPS...';

  @override
  String get dialogCommunityTitle => '💎 Communauté Oksigenia';

  @override
  String get dialogCommunityBody => 'Version Community (Gratuit).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Abonnez-vous à PRO pour le suivi en temps réel.';

  @override
  String get btnDonate => 'Offrez-moi un café ☕';

  @override
  String get btnSubscribe => 'S\'abonner';

  @override
  String get btnClose => 'Fermer';

  @override
  String get permSmsTitle => 'Danger ! Permission SMS bloquée';

  @override
  String get permSmsBody => 'L\'app ne peut pas envoyer d\'alertes.';

  @override
  String get permSmsButton => 'Activer SMS';

  @override
  String get restrictedSettingsTitle => 'Paramètres Restreints';

  @override
  String get restrictedSettingsBody =>
      'Android a restreint cette autorisation.';

  @override
  String get contactsTitle => 'Contacts d\'Urgence';

  @override
  String get contactsSubtitle => 'Le premier reçoit le suivi GPS.';

  @override
  String get contactsAddHint => 'Nouveau numéro';

  @override
  String get contactsEmpty => '⚠️ Aucun contact.';

  @override
  String get messageTitle => 'Message Personnalisé';

  @override
  String get messageSubtitle => 'Envoyé avant les coordonnées.';

  @override
  String get messageHint => 'Ex : Diabétique. Route Nord...';

  @override
  String get trackingTitle => 'Suivi GPS';

  @override
  String get trackingSubtitle => 'Envoie la position à intervalles.';

  @override
  String get trackOff => '❌ Désactivé';

  @override
  String get track30 => '⏱️ Toutes les 30 min';

  @override
  String get track60 => '⏱️ Toutes les 1 h';

  @override
  String get track120 => '⏱️ Toutes les 2 h';

  @override
  String get inactivityTimeTitle => 'Délai avant Alerte';

  @override
  String get inactivityTimeSubtitle => 'Temps sans mouvement ?';

  @override
  String get ina30s => '🧪 30 sec';

  @override
  String get ina1h => '⏱️ 1 heure';

  @override
  String get ina2h => '⏱️ 2 heures';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Avec un délai court, l\'alarme peut se déclencher pendant une pause ou si le téléphone reste immobile dans votre sac à dos. Elle sonne 30 s avant de prévenir vos contacts : vous pouvez l\'arrêter entre-temps.';

  @override
  String get testModeWarning => 'Mode test : l\'alarme se déclenche dans 30 s.';

  @override
  String get toastHoldToSOS => 'Maintenez pour SOS';

  @override
  String get donateDialogTitle => '💎 Soutenez-nous';

  @override
  String get donateDialogBody => 'Offrez-nous un café.';

  @override
  String get donateBtn => 'Faire un don PayPal';

  @override
  String get donateClose => 'Fermer';

  @override
  String get alertSendingIn => 'Je préviens vos contacts dans';

  @override
  String get alertCancel => 'Annuler';

  @override
  String get warningKeepAlive =>
      'Laissez l\'application ouverte en arrière-plan. Si vous la balayez hors des applications récentes, la protection peut s\'arrêter.';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get menuShareLog => 'Partager le journal';

  @override
  String get menuShareLogSubtitle =>
      'Pour signaler un problème. Numéros masqués, positions arrondies à environ 100 m.';

  @override
  String get shareLogEmpty => 'Il n\'y a pas encore de journal.';

  @override
  String get shadowModeTitle => 'Mode enregistrement (bêta)';

  @override
  String get shadowModeBody =>
      'Note les chocs de plus de 4 G et leur issue, avec les données du capteur, pour ajuster la détection de chute, y compris en Équitation, qui ne l\'a pas encore. Et toutes les 2 s, si le téléphone bouge et à quelle vitesse vous allez, pour ajuster l\'inactivité. En Parapente, il note le vol : décollage, atterrissage et s\'il aurait posé la question (activez le Moniteur d\'Inactivité). Ne sonne jamais et ne change pas l\'alarme. Utilise le GPS, un peu plus de batterie et jusqu\'à 25 Mo. S\'envoie avec « Partager le journal ».';

  @override
  String get homeAlertDndSilent =>
      '« Ne pas déranger » coupe tout : l\'alarme ne sonnera pas. Touchez pour corriger.';

  @override
  String get dndDialogTitle => 'L\'alarme ne peut pas sonner';

  @override
  String get dndDialogBody =>
      '« Ne pas déranger » est en silence total (ou dans un mode qui ne laisse pas passer les alarmes). Android coupe alors toute alarme, la vibration et l\'écran. Le SMS de SOS part quand même à la fin du compte à rebours, et la lampe torche clignote pendant l\'alarme. Laissez passer les alarmes dans les réglages de « Ne pas déranger ».';

  @override
  String get dndOpenSettings => 'Réglages « Ne pas déranger »';

  @override
  String get dndAllowAccess => 'Laisser passer l\'alarme';

  @override
  String get dndAccessExplain =>
      'Sur cette version d\'Android, l\'application peut passer outre « Ne pas déranger » pendant que son alarme sonne, si vous lui donnez l\'accès à « Ne pas déranger ».';

  @override
  String get backstopTitle => 'Oksigenia SOS a cessé de surveiller';

  @override
  String get backstopBody =>
      'Android a fermé l\'application. Ouvrez-la pour être de nouveau protégé.';

  @override
  String get keepAliveTitle => 'Empêcher Android de la fermer';

  @override
  String get keepAliveIntro =>
      'Certains téléphones ferment les applications en arrière-plan même avec la batterie sans restriction, et la protection s\'arrête sans prévenir.';

  @override
  String get keepAliveSamsung =>
      'Samsung : Paramètres › Batterie › Limites d\'utilisation en arrière-plan › « Applications jamais mises en veille », et ajoutez Oksigenia SOS. Dans la batterie de l\'application, « Sans restriction ».';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi et POCO : activez son « Démarrage automatique », mettez son économiseur de batterie sur « Sans restriction » et verrouillez-la avec le cadenas dans les applications récentes.';

  @override
  String get keepAliveHuawei =>
      'Huawei et Honor : dans « Lancement des applications », gérez-la manuellement avec les trois interrupteurs activés, et verrouillez-la avec le cadenas dans les applications récentes.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme et OnePlus : autorisez le démarrage automatique et l\'activité en arrière-plan, et n\'optimisez pas sa batterie. Vérifiez-le après chaque mise à jour.';

  @override
  String get keepAliveOther =>
      'Dans la batterie de l\'application, « Sans restriction ». Si vous utilisez l\'économiseur extrême, ajoutez-la aux applications essentielles.';

  @override
  String get keepAliveOpenSettings => 'Ouvrir les réglages';

  @override
  String get keepAliveUnusedOff =>
      'Android peut la mettre en pause et lui retirer ses autorisations si vous ne l\'ouvrez pas pendant des mois.';

  @override
  String get keepAliveUnusedOk =>
      'Android ne la mettra pas en pause même si vous ne l\'ouvrez pas.';

  @override
  String get keepAliveUnusedFix => 'L\'éviter';

  @override
  String get homeAlertUnusedPause =>
      'Android peut mettre Oksigenia en pause si vous ne l\'ouvrez pas pendant des mois. Touchez pour l\'éviter.';

  @override
  String get indicatorSensor => 'Capteur';

  @override
  String get indicatorNoSensor => 'Pas de capteur';

  @override
  String get gpsSearching => 'Recherche…';

  @override
  String get gpsNoPermission => 'Sans autorisation';

  @override
  String smsCauseFall(String time) {
    return 'Chute possible à $time, alarme non annulée.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Immobile depuis $time, alarme non annulée.';
  }

  @override
  String smsCauseManual(String time) {
    return 'J\'ai appuyé sur SOS à $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Position de $time, pas actuelle :';
  }

  @override
  String get smsNoFix =>
      'Pas encore de position GPS : elle suivra dès que je l\'aurai.';

  @override
  String get smsWhatToDo =>
      'Appelle-moi. Si je ne réponds pas, appelle les secours et donne ces coordonnées.';

  @override
  String get smsWhatToDoNoFix =>
      'Appelle-moi. Si je ne réponds pas, appelle les secours.';

  @override
  String get smsTestHeader =>
      'TEST d\'Oksigenia SOS, PAS une urgence : n\'appelle personne. Une vraie alerte ressemble à ceci :';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA : batterie à $pct%, mon téléphone va bientôt s\'éteindre et ne me surveillera plus. Ce n\'est pas un SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Dernière position $time :';
  }

  @override
  String get smsNoPosition => 'Pas de position GPS.';

  @override
  String get sentYourPosition => 'Votre position';

  @override
  String sentPositionFrom(String time) {
    return 'Votre position à $time';
  }

  @override
  String get sentCoordinatesCopied => 'Coordonnées copiées';

  @override
  String sentCallNumber(String number) {
    return 'Appeler le $number';
  }

  @override
  String get welcomeDialogTitle => 'Prévenir votre contact';

  @override
  String welcomeDialogBody(String number) {
    return 'Envoyer à $number un SMS qui explique ce qu\'il recevra si une alarme se déclenche, et quoi faire ?';
  }

  @override
  String get welcomeSend => 'Envoyer';

  @override
  String get welcomeLater => 'Pas maintenant';

  @override
  String get welcomeSent => 'Message envoyé';

  @override
  String get welcomeFailed => 'Le message n\'a pas pu être envoyé';

  @override
  String get smsWelcome =>
      'Oksigenia SOS : je t\'ai ajouté comme contact d\'urgence. Si je tombe et ne bouge plus, ou si j\'appuie sur SOS, tu recevras un SMS qui commence par SOS OKSIGENIA avec ma position. Appelle-moi alors ; si je ne réponds pas, appelle les secours et donne les coordonnées. Pas besoin de répondre.';

  @override
  String get bandProtected => 'Protégé';

  @override
  String get bandPaused => 'En pause';

  @override
  String get bandUnprotected => 'Non protégé';

  @override
  String bandResumesAt(String time) {
    return 'Reprend seule à $time';
  }

  @override
  String get bandTurnOn => 'Activez Chutes ou Inactivité';

  @override
  String get modeFalls => 'Chutes';

  @override
  String modeInactivity(String time) {
    return 'Inactivité de $time';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Chutes et inactivité de $time';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, choc de $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Sans bouger $time';
  }

  @override
  String get warnNoContactTitle => 'Personne ne recevra le SOS';

  @override
  String get warnNoContactWhy => 'Aucun contact';

  @override
  String get warnDndTitle => 'L\'alarme ne sonnera pas';

  @override
  String get warnDndWhy => '« Ne pas déranger » coupe tout';

  @override
  String warnBatteryTitle(String pct) {
    return 'Batterie à $pct %';
  }

  @override
  String get warnBatteryWhy => 'Vos contacts reçoivent un message à 8 %';

  @override
  String get verbAdd => 'Ajouter';

  @override
  String get verbFix => 'Corriger';

  @override
  String get verbStop => 'Arrêter';

  @override
  String get sosHoldHint => 'Maintenez 3 s pour demander de l\'aide';

  @override
  String get holdHint => 'Maintenez appuyé';

  @override
  String get sentTitle => 'SOS envoyé';

  @override
  String sentReachedOf(String sent, String total) {
    return 'À $sent contacts sur $total.';
  }

  @override
  String get sentRetryingRest => 'Je continue d\'essayer les autres.';

  @override
  String get sentStatusSent => 'Envoyé';

  @override
  String sentStatusRetrying(String time) {
    return 'Sans réseau, nouvel essai dans $time';
  }

  @override
  String get sentStatusNotSent => 'Non envoyé';

  @override
  String get sentCopy => 'Copier';

  @override
  String get sentAltitude => 'altitude';

  @override
  String get sentAccuracy => 'précision';

  @override
  String get tileBattery => 'Batterie';

  @override
  String get alarmQuestion => 'Tout va bien ?';

  @override
  String get alarmWhatFall => 'Un choc violent, puis plus de mouvement.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Vous n\'avez pas bougé depuis $time.';
  }

  @override
  String get alarmWhatManual => 'Vous avez demandé de l\'aide.';

  @override
  String get alarmIfNoAnswer => 'Sans réponse, je préviens vos contacts dans';

  @override
  String get alarmHelpNow => 'Demander de l\'aide';

  @override
  String get alarmImOk => 'Tout va bien';

  @override
  String get alarmSoundsUntil => 'Sonne et vibre jusqu\'à votre réponse';

  @override
  String get sentToYourContact => 'À votre contact.';

  @override
  String sentToAllContacts(String total) {
    return 'À vos $total contacts.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA : je vais bien. Le SOS de $time est terminé, pas besoin d\'aide. Plus aucun avis ne suivra.';
  }

  @override
  String get verbImSafe => 'En sécurité';

  @override
  String get safeDialogTitle => 'Êtes-vous en sécurité ?';

  @override
  String get safeDialogBody =>
      'Je préviens vos contacts que vous allez bien et j\'arrête les avis de position.';

  @override
  String get safeDialogConfirm => 'Prévenir et arrêter';

  @override
  String get landingQuestion => 'Avez-vous bien atterri ?';

  @override
  String get landingWhat => 'Vous avez atterri et n\'êtes pas reparti à pied.';

  @override
  String get landingWalkHint =>
      'Si vous repartez à pied, je considère que tout va bien.';

  @override
  String get alertLandingBody => 'Pas de réponse après l\'atterrissage.';

  @override
  String smsCauseLanding(String time) {
    return 'Pas de réponse après l\'atterrissage à $time.';
  }

  @override
  String get settingsLandingTitle => 'Demander après l\'atterrissage (en test)';

  @override
  String get settingsLandingBody =>
      'Après un vol, si vous restez immobile ou ne repartez pas à pied, il demande si tout va bien. Sans réponse, il prévient vos contacts. Nécessite le moniteur d\'inactivité.';

  @override
  String get settingsLandingWindow => 'Délai pour répondre';

  @override
  String notifAnswerWithin(String time) {
    return 'Répondez sous $time ou je préviens vos contacts.';
  }

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDisclaimer => 'Mentions légales';

  @override
  String get aboutPrivacy => 'Politique de confidentialité';

  @override
  String get aboutSourceCode => 'Code source (GitHub)';

  @override
  String get aboutLicenses => 'Licences logicielles';

  @override
  String get aboutDevelopedBy => 'Développé avec ❤️ par Oksigenia';

  @override
  String get dialogClose => 'Fermer';

  @override
  String get permSmsText =>
      'Permissions SMS manquantes. Impossible d\'envoyer des alertes.';

  @override
  String get phoneLabel => 'Téléphone (ex: +33...)';

  @override
  String get btnAdd => 'Ajouter';

  @override
  String get noContacts => 'Aucun contact configuré.';

  @override
  String get inactivityTitle => 'Temps d\'inactivité';

  @override
  String get invalidNumberWarning => 'Numéro invalide ou trop court';

  @override
  String get contactMain =>
      'Contact principal — reçoit aussi le Suivi en Direct';

  @override
  String get inactivitySubtitle =>
      'Temps sans mouvement avant l\'appel à l\'aide.';

  @override
  String get dialogPermissionTitle => 'Comment activer les permissions';

  @override
  String get dialogPermissionStep1 =>
      '1. Touchez \'Aller aux paramètres\' ci-dessous.';

  @override
  String get dialogPermissionStep2 =>
      '2. Sur le nouvel écran, touchez les 3 points (⠇) en haut à droite.';

  @override
  String get dialogPermissionStep3 =>
      '3. Sélectionnez \'Autoriser les paramètres restreints\' (si visible).';

  @override
  String get dialogPermissionStep4 => '4. Revenez à cette application.';

  @override
  String get btnGoToSettings => 'Aller aux paramètres';

  @override
  String get timerLabel => 'Minuteur';

  @override
  String get timerSeconds => 's';

  @override
  String get permSmsOk => 'Permission SMS active';

  @override
  String get permSensorsOk => 'Capteurs actifs';

  @override
  String get permNotifOk => 'Notifications actives';

  @override
  String get permSmsMissing => 'Permission SMS manquante';

  @override
  String get permSensorsMissing => 'Capteurs manquants';

  @override
  String get permNotifMissing => 'Notifications manquantes';

  @override
  String get permOverlayMissing => 'Superposition manquante';

  @override
  String get permDialogTitle => 'Permission Requise';

  @override
  String get permSmsHelpTitle => 'Aide SMS';

  @override
  String get permGoSettings => 'Aller aux Paramètres';

  @override
  String get gpsHelpTitle => 'À propos du GPS';

  @override
  String get gpsHelpBody =>
      'La précision dépend de la puce physique de votre téléphone et d\'une vue directe sur le ciel.\n\nÀ l\'intérieur, dans les garages ou les tunnels, le signal satellite ne passe pas et la localisation peut être approximative ou nulle.\n\nOksigenia essaiera toujours de trianguler la meilleure position possible.';

  @override
  String get holdToCancel => 'Maintenir pour annuler';

  @override
  String get statusMonitorStopped => 'Surveillance arrêtée.';

  @override
  String get statusScreenSleep => 'Extinction de l\'écran...';

  @override
  String get btnRestartSystem => 'Redémarrer système';

  @override
  String get smsDyingGasp => 'BATTERIE <5%. Extinction. Loc:';

  @override
  String get smsHelpMessage => 'À L\'AIDE ! J\'ai besoin d\'assistance.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - suivi (PAS une nouvelle alarme):';

  @override
  String get batteryDialogTitle => 'Restriction Batterie';

  @override
  String get btnDisableBatterySaver => 'Désactiver éco';

  @override
  String get batteryDialogBody =>
      'Le système restreint la batterie de cette application. Pour que le SOS fonctionne en arrière-plan, vous devez sélectionner « Non restreint » ou « Ne pas optimiser ».';

  @override
  String get permBgLocationTitle => 'GPS en arrière-plan';

  @override
  String get bgLocationDialogBody =>
      'Quand l\'alarme se déclenche, le téléphone est généralement dans la poche, écran éteint. Pour que le SOS parte avec votre position exacte à cet instant, Android exige le niveau de localisation « Toujours autoriser ».\n\nVotre position ne quitte jamais le téléphone : pas d\'internet, pas de cloud, pas de traceurs — elle ne voyage que dans le SMS de SOS envoyé à vos propres contacts.\n\nSur l\'écran suivant, choisissez « Toujours autoriser ».';

  @override
  String get whyPermsBgLocation =>
      'Obtient votre position GPS quand l\'écran est éteint ou l\'application en arrière-plan — précisément quand un SOS se déclenche. La position n\'est envoyée que dans le SMS de SOS à vos contacts ; elle ne quitte jamais votre téléphone autrement.';

  @override
  String get btnEnableBgLocation => 'Toujours autoriser';

  @override
  String get permLocMissing => 'Permission localisation manquante';

  @override
  String get slideStopSystem => 'Maintenez appuyé pour tout arrêter';

  @override
  String get onboardingTitle => 'Configurer votre système de sécurité';

  @override
  String get onboardingSubtitle =>
      'Ces permissions sont essentielles pour qu\'Oksigenia SOS puisse vous protéger sur le terrain.';

  @override
  String get onboardingGrant => 'Accorder';

  @override
  String get onboardingGranted => 'Accordé ✓';

  @override
  String get onboardingNext => 'Continuer';

  @override
  String get onboardingFinish => 'Prêt — ouvrir l\'application';

  @override
  String get onboardingMandatory => 'Requis pour activer la surveillance';

  @override
  String get onboardingSkip => 'Ignorer';

  @override
  String get fullScreenIntentTitle => 'Alarme sur écran verrouillé';

  @override
  String get fullScreenIntentBody =>
      'Permet à l\'alarme d\'apparaître sur l\'écran verrouillé. Sans cela, l\'alarme sonne mais l\'écran ne s\'allume pas. Sur Android 14+ : Paramètres → Applications → Oksigenia SOS → Notifications en plein écran.';

  @override
  String get btnEnableFullScreenIntent => 'Activer';

  @override
  String get pauseMonitoringSheet =>
      'Mettre toute la surveillance en pause pendant… (reprend toute seule)';

  @override
  String get pauseTitle => 'Surveillance en pause';

  @override
  String get pauseResumeNow => 'Reprendre maintenant';

  @override
  String get pauseResumedMsg => 'Surveillance reprise';

  @override
  String get pauseHoldHint => 'Maintenir pour mettre en pause';

  @override
  String get pauseSec5 => '5 secondes';

  @override
  String get liveTrackingTitle => 'Suivi en Direct';

  @override
  String get liveTrackingSubtitle =>
      'Envoie votre position GPS par SMS à intervalles réguliers.';

  @override
  String get liveTrackingInterval => 'Intervalle d\'envoi';

  @override
  String get liveTrackingShutdownReminder => 'Rappel d\'extinction';

  @override
  String get liveTrackingNoReminder => '❌ Pas de rappel';

  @override
  String get liveTrackingReminder2h => '⏰ Après 2 heures';

  @override
  String get liveTrackingReminder3h => '⏰ Après 3 heures';

  @override
  String get liveTrackingReminder4h => '⏰ Après 4 heures';

  @override
  String get liveTrackingReminder5h => '⏰ Après 5 heures';

  @override
  String get liveTrackingLegalTitle => '⚠️ Coûts SMS';

  @override
  String get liveTrackingLegalBody =>
      'Le Suivi en Direct envoie un SMS par intervalle à votre contact principal. Les tarifs de votre opérateur s\'appliquent. Vous êtes seul responsable des coûts de messagerie.';

  @override
  String get liveTrackingActivate => 'Activer le suivi';

  @override
  String get liveTrackingDeactivate => 'Désactiver';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Prochain envoi dans $time';
  }

  @override
  String get liveTrackingCardTitle => 'Suivi en Direct Actif';

  @override
  String get liveTrackingPausedSOS => 'En pause — SOS actif';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Mode test : Suivi enverra toutes les $time.';
  }

  @override
  String get selectLanguage => 'Sélectionner la langue';

  @override
  String get whyPermsTitle => 'Pourquoi ces permissions ?';

  @override
  String get whyPermsSms =>
      'Envoie des alertes d\'urgence par SMS à vos contacts. Fonctionne sans internet.';

  @override
  String get whyPermsLocation =>
      'Inclut les coordonnées GPS dans l\'alerte pour que les secours sachent exactement où vous êtes.';

  @override
  String get whyPermsNotifications =>
      'Affiche le statut de surveillance et permet d\'annuler une fausse alarme depuis l\'écran verrouillé.';

  @override
  String get whyPermsActivity =>
      'Détecte les schémas de mouvement pour éviter les fausses alarmes lors de la marche ou de la course.';

  @override
  String get whyPermsSensors =>
      'Lit l\'accéléromètre pour détecter la force G d\'une chute.';

  @override
  String get whyPermsBattery =>
      'Empêche Android de tuer l\'application pendant la surveillance en arrière-plan.';

  @override
  String get whyPermsFullScreen =>
      'Affiche l\'alarme sur l\'écran verrouillé pour répondre sans déverrouiller.';

  @override
  String get sentinelGreen => 'Système actif';

  @override
  String get sentinelYellow => 'Impact détecté. Analyse en cours…';

  @override
  String get sentinelOrange => 'Alerte imminente !';

  @override
  String get sentinelRed => 'Alarme active';

  @override
  String get activityProfileTitle => 'Profil d\'activité';

  @override
  String get activityProfileSubtitle =>
      'Choisissez l\'activité la plus proche de la vôtre : elle décide quel choc compte comme une chute et combien de temps attendre avant l\'alarme.';

  @override
  String get profileTrekking => 'Randonnée';

  @override
  String get profileTrekkingDesc =>
      'Par défaut. Marcher en plein air avec le téléphone en poche ou dans un sac à dos. Sensibilité équilibrée.';

  @override
  String get profileRunning => 'Running (route)';

  @override
  String get profileRunningDesc =>
      'Course sur asphalte ou revêtement dur. Seuil d\'impact plus élevé (10G) et détecteur de cadence adaptatif — gère le régime soutenu de la force horizontale du running qui casse le détecteur de cadence standard.';

  @override
  String get profileTrailMtb => 'Trail / VTT';

  @override
  String get profileTrailMtbDesc =>
      'Seuil d\'impact plus élevé et cadence plus permissive — la vibration constante sur terrain accidenté provoquerait des fausses alarmes avec la configuration standard.';

  @override
  String get profileMountaineering => 'Alpinisme';

  @override
  String get profileMountaineeringDesc =>
      'Même base que la randonnée avec une fenêtre d\'observation étendue à 90 secondes, pour des récupérations lentes en terrain technique.';

  @override
  String get profileParagliding => 'Parapente';

  @override
  String get profileParaglidingDesc =>
      'La détection automatique de chute est désactivée — l\'accéléromètre ne peut pas distinguer les manœuvres de vol d\'une vraie chute. Le SOS manuel et le moniteur d\'inactivité restent actifs.';

  @override
  String get profileKayak => 'Kayak / Sports nautiques';

  @override
  String get profileKayakDesc =>
      'La détection automatique de chute est désactivée — l\'eau amortit les impacts et le mouvement de flottaison n\'est pas informatif. Utilisez le moniteur d\'inactivité et le SOS manuel.';

  @override
  String get profileEquitation => 'Équitation';

  @override
  String get profileEquitationDesc =>
      'La détection automatique de chute est désactivée — la cadence du cheval (trot, galop) interfère avec le détecteur de marche humaine. Le moniteur d\'inactivité et le SOS manuel vous protègent pendant la randonnée.';

  @override
  String get profileProfessional => 'Professionnel / Sauvetage';

  @override
  String get profileProfessionalDesc =>
      'Fenêtre d\'observation étendue à 120 secondes pour un usage opérationnel avancé où la récupération après une chute peut dépasser les délais standards.';

  @override
  String get homeAlertSensorPermDenied => 'Permission capteurs refusée';

  @override
  String get homeConfirmTitleImpact => 'Détection d\'impacts';

  @override
  String get homeConfirmTitleObservation => 'Observation';

  @override
  String get homeConfirmTitleGps => 'Intervalle GPS';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Activé, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Désactivé';

  @override
  String get homeProfileNoFallWarning =>
      'Ce profil ne détecte pas les chutes. Activez le Moniteur d\'Inactivité ; le bouton SOS fonctionne toujours.';

  @override
  String get homeActionApply => 'Appliquer';

  @override
  String get smsBeaconDistance => 'du point du SOS.';

  @override
  String get homeBeaconBanner =>
      'Envoi de votre position au contact après le SOS — touchez pour arrêter';

  @override
  String get beaconStopped => 'Alertes de mouvement arrêtées';

  @override
  String get smsLimitBanner =>
      'Limite de SMS trop basse : votre SOS risque de ne pas partir';

  @override
  String get smsLimitTitle => 'La limite de SMS d\'Android est trop basse';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Ce téléphone demande une confirmation dès qu\'une app envoie plus de $limit SMS en peu de temps. Votre SOS nécessite $needed SMS ($parts par contact) : si personne ne confirme, une partie ne sera pas envoyée.\n\nRelevez la limite à au moins $needed (sous LineageOS : Trust → Limiter l\'émission de SMS) puis redémarrez le téléphone par précaution : sur certains téléphones, le changement ne s\'applique qu\'après un redémarrage. Ou utilisez moins de contacts ou un message personnalisé plus court.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Ce téléphone demande une confirmation avant tout envoi de SMS par une app (« Toujours confirmer ») : si personne ne confirme, votre SOS ne sera pas envoyé.\n\nChoisissez une limite d\'au moins $needed (sous LineageOS : Trust → Limiter l\'émission de SMS) puis redémarrez le téléphone par précaution : sur certains téléphones, le changement ne s\'applique qu\'après un redémarrage.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Non protégé — ce profil ne détecte pas les chutes. Activez le Moniteur d\'Inactivité.';

  @override
  String get homeFallUnavailable => 'Non disponible avec ce profil';

  @override
  String homeAlertPaused(String time) {
    return 'En pause jusqu\'à $time';
  }

  @override
  String get a11ySosHint => 'Maintenez 3 secondes pour alerter vos contacts';

  @override
  String get a11ySosLongPress => 'envoyer un SOS';

  @override
  String get a11ySosCountdown =>
      'SOS dans 3 secondes. Touchez deux fois pour annuler.';

  @override
  String get a11yStopLabel => 'Arrêter Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Maintenez 2 secondes. Arrête toute la surveillance et ferme l\'application.';

  @override
  String get a11yStopLongPress =>
      'arrêter la surveillance et fermer l\'application';

  @override
  String get a11yStopCountdown =>
      'Arrêt dans 2 secondes. Touchez deux fois pour annuler.';

  @override
  String get a11yAlarmCancelHint =>
      'Maintenez 2 secondes pour annuler l\'alerte';

  @override
  String get a11yAlarmCancelLongPress => 'annuler l\'alerte';

  @override
  String get a11yAlarmCancelCountdown =>
      'Annulation de l\'alerte dans 2 secondes. Touchez deux fois pour la maintenir.';

  @override
  String get a11yMotionOk => 'Capteur de mouvement actif';

  @override
  String get a11yMotionOff => 'Capteur de mouvement non autorisé';

  @override
  String a11yBattery(int level) {
    return 'Batterie $level %';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Batterie $level %, restreinte par Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS précis à $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS : pas encore de position';

  @override
  String get a11yAddContact => 'Ajouter le contact';

  @override
  String a11yDeleteContact(String number) {
    return 'Supprimer $number';
  }

  @override
  String get a11yStopTracking => 'Arrêter le suivi en direct';

  @override
  String get contactCheckTitle => 'L\'indicatif du pays est-il correct ?';

  @override
  String contactCheckBody(String number) {
    return 'Votre SOS sera envoyé au $number. Si l\'indicatif n\'est pas le bon, écrivez le numéro avec + et son indicatif.';
  }

  @override
  String get contactCheckSave => 'Oui, enregistrer';

  @override
  String get contactCheckEdit => 'Corriger';

  @override
  String get onboardingPermLocation => 'GPS / Position';

  @override
  String get onboardingPermNotifications => 'Notifications';

  @override
  String get onboardingPermActivity => 'Activité physique';

  @override
  String get onboardingPermSensors => 'Capteurs de mouvement';

  @override
  String get onboardingSettingsLocation => 'Position';

  @override
  String get onboardingSettingsSensors => 'Capteurs';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Paramètres → Applications → Oksigenia SOS → Autorisations → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Étape 1 terminée : Android a affiché son avertissement de sécurité.';

  @override
  String get onboardingSmsStep2 =>
      '2. Ouvrez les Paramètres (bouton ci-dessous).';

  @override
  String get onboardingSmsStep3 =>
      '3. Appuyez sur ⋮ (en haut à droite) → « Autoriser les paramètres restreints » → code PIN.';

  @override
  String get onboardingSmsStep4 => '4. Autorisations → SMS → Autoriser.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA : je pars à $start et je rentre à $back. Si à $deadline vous n\'avez pas de nouvelles, appelez le $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Itinéraire : $note';
  }

  @override
  String get smsPlanStartPoint => 'Je pars d\'ici :';

  @override
  String get smsPlanNoFix => 'Pas de position GPS au départ.';

  @override
  String get smsPlanBack => 'OKSIGENIA : je suis de retour, tout va bien.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA : j\'ai du retard, je rentre maintenant à $back. Si à $deadline vous n\'avez pas de nouvelles, appelez le $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Pas de retour : je devais rentrer à $time.';
  }

  @override
  String get alertOverdueBody => 'Pas de retour de votre plan de sortie.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Retour prévu à $time';
  }

  @override
  String get planReminderTitle => 'Êtes-vous de retour ?';

  @override
  String planReminderBody(String time) {
    return 'Répondez avant $time ou je préviens vos contacts.';
  }

  @override
  String planCardBack(String time) {
    return 'Retour à $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Sinon, je préviens vos contacts à $time';
  }

  @override
  String get planBack => 'Je suis de retour';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Plan de sortie';

  @override
  String get planRowSub => 'Vos contacts sauront quand vous rentrez';

  @override
  String get planRowAction => 'Préparer';

  @override
  String planOverdueTitle(String time) {
    return 'Êtes-vous de retour ? Retour prévu à $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Je préviens vos contacts à $time, dans $left';
  }

  @override
  String get planSnoozedTitle =>
      'Tout va bien, mais vous n\'êtes pas encore de retour';

  @override
  String planSnoozedAsk(String time) {
    return 'Je vous redemande à $time';
  }

  @override
  String get planSentOne => 'Envoyé à votre contact';

  @override
  String planSentAll(String count) {
    return 'Envoyé à vos $count contacts';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Envoyé à $sent sur $total. Je continue d\'essayer pour les autres';
  }

  @override
  String get planSentNone =>
      'Vos contacts ne l\'ont pas encore : je continue d\'essayer';

  @override
  String get planLate => 'J\'ai du retard';

  @override
  String get planLateTitle => 'Combien de retard ?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, retour à $time';
  }

  @override
  String get planDetailCalm =>
      'Le plan compte déjà sur votre téléphone : si vous ne rentrez pas, l\'alarme se déclenche quand même.';

  @override
  String get planEnded => 'Plan terminé. Je leur ai dit que tout va bien';

  @override
  String get planEndedNoSignal =>
      'Plan terminé. Je leur dirai dès qu\'il y aura du réseau';

  @override
  String get planEndedNotSent =>
      'Plan terminé. Vos contacts ne l\'ont jamais reçu.';

  @override
  String get planStopTitle => 'Vous avez un plan de sortie en cours';

  @override
  String get planStopBody =>
      'Si vous arrêtez maintenant, vos contacts ne sauront pas que vous êtes de retour.';

  @override
  String get planStopBack => 'De retour : prévenir et arrêter';

  @override
  String get planScreenTitle => 'Plan de sortie';

  @override
  String get planBackAtLabel => 'Retour à';

  @override
  String planIn(String time) {
    return 'dans $time';
  }

  @override
  String get planDeadlineLabel => 'Sans nouvelles de moi, alerte à';

  @override
  String get planRouteLabel => 'Itinéraire (facultatif)';

  @override
  String get planRouteHint => 'Mont Blanc par le Goûter';

  @override
  String get planWhoLabel => 'À qui';

  @override
  String get planNoContacts => 'Ajoutez d\'abord un contact d\'urgence.';

  @override
  String get planNoneChosen => 'Choisissez au moins un contact';

  @override
  String get planWhatTheyGet => 'Ce qu\'ils reçoivent';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Envoyer le plan';

  @override
  String get planSending => 'Envoi…';

  @override
  String get afterOkTitle => 'D\'accord, je continue à veiller';

  @override
  String get afterOkNobody => 'Vos contacts n\'ont rien reçu.';

  @override
  String get afterOkHeading =>
      'Pour que l\'alarme ne sonne plus pendant cet arrêt';

  @override
  String afterOkPause(String time) {
    return 'Pause de $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Reprise automatique à $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Passer à $time';
  }

  @override
  String get afterOkLongerDetail =>
      'Dès maintenant, jusqu\'à ce que vous le changiez';

  @override
  String get afterOkKeep => 'Laisser tel quel';

  @override
  String afterOkKeepDetail(String time) {
    return 'Reste à $time';
  }

  @override
  String get afterOkAutoClose => 'Sans choix de votre part, rien ne change.';
}
