// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Protected';

  @override
  String get statusConnecting => 'Connecting satellites...';

  @override
  String get statusLocationFixed => 'Location fixed';

  @override
  String get statusSent => 'Alert sent successfully.';

  @override
  String get alarmSendingNow => 'Sending alert…';

  @override
  String get alarmSendFailed => 'SOS not sent';

  @override
  String get btnRetry => 'Retry';

  @override
  String get statusSendFailed => '⚠️ SOS not sent';

  @override
  String get statusSendFailedBody =>
      'No SMS could be sent. Check signal and contacts, then retry.';

  @override
  String get statusSendRetrying =>
      'Not every contact has it yet (no signal?). Retrying automatically.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Resumes in $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVE TRACKING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ I\'M OK — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alert sent to $sent of $total contacts';
  }

  @override
  String get sentBeaconInfo =>
      'If you move more than 300 m, your new location is sent to your contacts.';

  @override
  String get sentStopExplain =>
      'The button below stops the location updates and the pending retries. Press it only when you are safe.';

  @override
  String get btnSafeStop => 'I\'m safe: tell them and stop';

  @override
  String statusError(Object error) {
    return 'Error: $error';
  }

  @override
  String get menuWeb => 'Official Website';

  @override
  String get menuSupport => 'Tech Support';

  @override
  String get menuLanguages => 'Language';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuPrivacy => 'Privacy & Legal';

  @override
  String get menuDonate => 'Donate';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *OKSIGENIA ALERT* 🆘\n\nI need urgent help.\n📍 Location: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'SOS Settings';

  @override
  String get settingsLabel => 'Emergency Phone';

  @override
  String get settingsHint => 'Ex: +1 555 123 456';

  @override
  String get settingsSave => 'Save';

  @override
  String get settingsSavedMsg => 'Contact saved successfully';

  @override
  String get errorNoContact => '⚠️ Configure a contact first!';

  @override
  String get autoModeLabel => 'Fall Detection';

  @override
  String get autoModeDescription => 'Monitors severe impacts.';

  @override
  String get inactivityModeLabel => 'Inactivity Monitor';

  @override
  String get inactivityModeDescription => 'Alerts if no movement is detected.';

  @override
  String get alertFallDetected => 'Impact detected!';

  @override
  String get alertFallBody => 'Severe fall detected. Are you okay?';

  @override
  String get alertInactivityDetected => 'Inactivity detected!';

  @override
  String get alertInactivityBody => 'No movement detected. Are you okay?';

  @override
  String get btnImOkay => 'I\'m okay';

  @override
  String get disclaimerTitle => '⚠️ Legal notice & privacy';

  @override
  String get disclaimerText =>
      'Oksigenia SOS is a support tool, not a substitute for professional emergency services. Its operation depends on external factors: battery, GPS signal, and mobile coverage.\n\nBy activating this app, you accept that the software is provided \'as is\' and release the developers from legal liability for technical failures. You are responsible for your own safety.\n\nSMS Service Costs: All messaging costs are the responsibility of the user according to their mobile carrier\'s rates. Oksigenia does not cover or charge for these messages.';

  @override
  String get btnAccept => 'I accept the risk';

  @override
  String get btnDecline => 'Exit';

  @override
  String get privacyTitle => 'Terms & Privacy';

  @override
  String get privacyPolicyContent =>
      'Privacy policy & terms\n\n1. No data collection\nOksigenia SOS operates locally. We do not upload data to the cloud nor sell your information.\n\n2. Permissions\n- Location: For coordinates in case of alert.\n- SMS: Exclusively to send the distress message.\n\n3. Limitation of liability\nApp provided \'as is\'. We are not responsible for coverage or hardware failures.';

  @override
  String get advSettingsTitle => 'Advanced Features';

  @override
  String get advSettingsSubtitle => 'Multi-contact, GPS Tracking...';

  @override
  String get dialogCommunityTitle => '💎 Oksigenia Community';

  @override
  String get dialogCommunityBody => 'This is the Community version (Free).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Subscribe to PRO to unlock multiple contacts and real-time tracking.';

  @override
  String get btnDonate => 'Buy me a coffee ☕';

  @override
  String get btnSubscribe => 'Subscribe';

  @override
  String get btnClose => 'Close';

  @override
  String get permSmsTitle => 'Danger! SMS permission blocked';

  @override
  String get permSmsBody => 'App cannot send alerts even with saved contacts.';

  @override
  String get permSmsButton => 'Enable SMS in Settings';

  @override
  String get restrictedSettingsTitle => 'Restricted Settings';

  @override
  String get restrictedSettingsBody =>
      'Android has restricted this permission because the app was installed manually (side-loaded).';

  @override
  String get contactsTitle => 'Emergency Contacts';

  @override
  String get contactsSubtitle =>
      'The first one (Main) will receive GPS tracking.';

  @override
  String get contactsAddHint => 'Add number';

  @override
  String get contactsEmpty => '⚠️ No contacts. Alert will not be sent.';

  @override
  String get messageTitle => 'Custom Message';

  @override
  String get messageSubtitle => 'Sent before the coordinates.';

  @override
  String get messageHint => 'Ex: Diabetic. North Route...';

  @override
  String get trackingTitle => 'GPS Tracking';

  @override
  String get trackingSubtitle => 'Sends position to Main contact every X time.';

  @override
  String get trackOff => '❌ Disabled';

  @override
  String get track30 => '⏱️ Every 30 min';

  @override
  String get track60 => '⏱️ Every 1 hour';

  @override
  String get track120 => '⏱️ Every 2 hours';

  @override
  String get inactivityTimeTitle => 'Time before Alert';

  @override
  String get inactivityTimeSubtitle =>
      'How long without movement before alerting?';

  @override
  String get ina30s => '🧪 30 sec (test mode)';

  @override
  String get ina1h => '⏱️ 1 hour (Recommended)';

  @override
  String get ina2h => '⏱️ 2 hours (Long break)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'With a short time, the alarm can go off during a break or with the phone lying still in your backpack. It sounds for 30 s before alerting your contacts, so you can stop it.';

  @override
  String get testModeWarning => 'Test mode: the alarm goes off in 30 s.';

  @override
  String get toastHoldToSOS => 'Hold button to SOS';

  @override
  String get donateDialogTitle => '💎 Support the Project';

  @override
  String get donateDialogBody =>
      'This app is Free & Open Source Software. If it keeps you safe, buy us a coffee.';

  @override
  String get donateBtn => 'Donate via PayPal';

  @override
  String get donateClose => 'Close';

  @override
  String get alertSendingIn => 'Alerting your contacts in';

  @override
  String get alertCancel => 'Cancel';

  @override
  String get warningKeepAlive =>
      'Keep the app open in the background. If you swipe it away from recent apps, protection may stop.';

  @override
  String get aboutTitle => 'About';

  @override
  String get menuShareLog => 'Share log';

  @override
  String get menuShareLogSubtitle =>
      'To report a problem. Phone numbers hidden, positions rounded to about 100 m.';

  @override
  String get shareLogEmpty => 'There is no log yet.';

  @override
  String get shadowModeTitle => 'Record mode (beta)';

  @override
  String get shadowModeBody =>
      'Notes knocks over 4 G and how they end, with the sensor data, to tune fall detection, also in Horse riding, which does not have it yet. And every 2 s, whether the phone moves and how fast you go, to tune inactivity. In Paragliding it notes the flight: take-off, landing and whether it would have asked (turn on the Inactivity Monitor). It never sounds and does not change the alarm. Uses the GPS, a little more battery and up to 25 MB. Sent with “Share log”.';

  @override
  String get homeAlertDndSilent =>
      'Do Not Disturb is silencing everything: the alarm will not sound. Tap to fix.';

  @override
  String get dndDialogTitle => 'The alarm cannot sound';

  @override
  String get dndDialogBody =>
      'Do Not Disturb is in total silence (or in a mode that does not let alarms through). Android then mutes every alarm, the vibration and the screen. The SOS SMS still goes out when the countdown ends, and the torch flashes during the alarm. Let alarms through in the Do Not Disturb settings.';

  @override
  String get dndOpenSettings => 'Do Not Disturb settings';

  @override
  String get dndAllowAccess => 'Let the alarm through';

  @override
  String get dndAccessExplain =>
      'On this Android version the app can get past Do Not Disturb while its alarm sounds, if you give it Do Not Disturb access.';

  @override
  String get backstopTitle => 'Oksigenia SOS stopped watching';

  @override
  String get backstopBody =>
      'Android closed the app. Open it to be protected again.';

  @override
  String get keepAliveTitle => 'Keep Android from closing it';

  @override
  String get keepAliveIntro =>
      'Some phones close background apps even with unrestricted battery, and protection stops without warning.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Settings › Battery › Background usage limits › “Never sleeping apps”, and add Oksigenia SOS. In the app\'s battery, “Unrestricted”.';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi and POCO: turn on its “Autostart”, set its battery saver to “No restrictions” and lock it with the padlock in Recents.';

  @override
  String get keepAliveHuawei =>
      'Huawei and Honor: in “App launch”, manage it manually with the three switches on, and lock it with the padlock in Recents.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme and OnePlus: allow auto-start and background activity, and don\'t optimise its battery. Check again after every update.';

  @override
  String get keepAliveOther =>
      'In the app\'s battery, “Unrestricted”. If you use extreme battery saver, add it to the essential apps.';

  @override
  String get keepAliveOpenSettings => 'Open the settings';

  @override
  String get keepAliveUnusedOff =>
      'Android may pause it and remove its permissions if you don\'t open it for months.';

  @override
  String get keepAliveUnusedOk =>
      'Android will not pause it, even if you don\'t open it.';

  @override
  String get keepAliveUnusedFix => 'Prevent it';

  @override
  String get homeAlertUnusedPause =>
      'Android may pause Oksigenia if you don\'t open it for months. Tap to prevent it.';

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'No sensor';

  @override
  String get gpsSearching => 'Searching…';

  @override
  String get gpsNoPermission => 'No permission';

  @override
  String smsCauseFall(String time) {
    return 'Possible fall at $time, alarm not cancelled.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'No movement since $time, alarm not cancelled.';
  }

  @override
  String smsCauseManual(String time) {
    return 'I pressed SOS at $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Position from $time, not current:';
  }

  @override
  String get smsNoFix =>
      'No GPS position yet: it will follow as soon as I have one.';

  @override
  String get smsWhatToDo =>
      'Call me. If I don\'t answer, call emergency services and give these coordinates.';

  @override
  String get smsWhatToDoNoFix =>
      'Call me. If I don\'t answer, call emergency services.';

  @override
  String get smsTestHeader =>
      'TEST of Oksigenia SOS, NOT an emergency: do not call anyone. A real alert looks like this:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: battery at $pct%, my phone will switch off soon and stop watching over me. Not an SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Last position $time:';
  }

  @override
  String get smsNoPosition => 'No GPS position.';

  @override
  String get sentYourPosition => 'Your position';

  @override
  String sentPositionFrom(String time) {
    return 'Your position at $time';
  }

  @override
  String get sentCoordinatesCopied => 'Coordinates copied';

  @override
  String sentCallNumber(String number) {
    return 'Call $number';
  }

  @override
  String get welcomeDialogTitle => 'Tell your contact';

  @override
  String welcomeDialogBody(String number) {
    return 'Send $number an SMS explaining what they\'ll get if an alarm goes off, and what to do?';
  }

  @override
  String get welcomeSend => 'Send';

  @override
  String get welcomeLater => 'Not now';

  @override
  String get welcomeSent => 'Message sent';

  @override
  String get welcomeFailed => 'The message could not be sent';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: I\'ve added you as my emergency contact. If I fall and don\'t move, or press SOS, you\'ll get an SMS starting with SOS OKSIGENIA with my position. Then call me; if I don\'t answer, call emergency services and give the coordinates. No need to reply.';

  @override
  String get bandProtected => 'Protected';

  @override
  String get bandPaused => 'Paused';

  @override
  String get bandUnprotected => 'Not protected';

  @override
  String bandResumesAt(String time) {
    return 'Resumes by itself at $time';
  }

  @override
  String get bandTurnOn => 'Turn on Falls or Inactivity';

  @override
  String get modeFalls => 'Falls';

  @override
  String modeInactivity(String time) {
    return '$time of inactivity';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Falls and $time of inactivity';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, impact of $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'No movement for $time';
  }

  @override
  String get warnNoContactTitle => 'Nobody will get the SOS';

  @override
  String get warnNoContactWhy => 'There are no contacts';

  @override
  String get warnDndTitle => 'The alarm won\'t sound';

  @override
  String get warnDndWhy => 'Do Not Disturb silences everything';

  @override
  String warnBatteryTitle(String pct) {
    return 'Battery at $pct%';
  }

  @override
  String get warnBatteryWhy => 'Your contacts get a message at 8%';

  @override
  String get verbAdd => 'Add';

  @override
  String get verbFix => 'Fix';

  @override
  String get verbStop => 'Stop';

  @override
  String get sosHoldHint => 'Hold for 3 s to call for help';

  @override
  String get holdHint => 'Hold';

  @override
  String get sentTitle => 'SOS sent';

  @override
  String sentReachedOf(String sent, String total) {
    return 'To $sent of $total contacts.';
  }

  @override
  String get sentRetryingRest => 'I keep trying the rest.';

  @override
  String get sentStatusSent => 'Sent';

  @override
  String sentStatusRetrying(String time) {
    return 'No signal, retrying in $time';
  }

  @override
  String get sentStatusNotSent => 'Not sent';

  @override
  String get sentCopy => 'Copy';

  @override
  String get sentAltitude => 'altitude';

  @override
  String get sentAccuracy => 'accuracy';

  @override
  String get tileBattery => 'Battery';

  @override
  String get alarmQuestion => 'Are you OK?';

  @override
  String get alarmWhatFall => 'A hard knock, then no movement.';

  @override
  String alarmWhatInactivity(String time) {
    return 'You haven\'t moved for $time.';
  }

  @override
  String get alarmWhatManual => 'You asked for help.';

  @override
  String get alarmIfNoAnswer =>
      'If you don\'t answer, I\'ll alert your contacts in';

  @override
  String get alarmHelpNow => 'Get help now';

  @override
  String get alarmImOk => 'I\'m OK';

  @override
  String get alarmSoundsUntil => 'It rings and vibrates until you answer';

  @override
  String get sentToYourContact => 'To your contact.';

  @override
  String sentToAllContacts(String total) {
    return 'To your $total contacts.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: I\'m OK. The SOS of $time is over, no help needed. No more updates will follow.';
  }

  @override
  String get verbImSafe => 'I\'m safe';

  @override
  String get safeDialogTitle => 'Are you safe?';

  @override
  String get safeDialogBody =>
      'I\'ll tell your contacts you\'re OK and stop the position updates.';

  @override
  String get safeDialogConfirm => 'Tell them and stop';

  @override
  String get landingQuestion => 'Did you land safely?';

  @override
  String get landingWhat => 'You landed and haven\'t walked off.';

  @override
  String get landingWalkHint => 'If you walk off, I\'ll take it you\'re fine.';

  @override
  String get alertLandingBody => 'No answer after landing.';

  @override
  String smsCauseLanding(String time) {
    return 'No answer after landing at $time.';
  }

  @override
  String get settingsLandingTitle => 'Ask after landing (testing)';

  @override
  String get settingsLandingBody =>
      'After a flight, if you stay still or don\'t walk off, it asks whether you\'re OK. If you don\'t answer, it alerts your contacts. Needs the inactivity monitor on.';

  @override
  String get settingsLandingWindow => 'Time to answer';

  @override
  String notifAnswerWithin(String time) {
    return 'Answer within $time or I\'ll alert your contacts.';
  }

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDisclaimer => 'Legal Disclaimer';

  @override
  String get aboutPrivacy => 'Privacy Policy';

  @override
  String get aboutSourceCode => 'Source Code (GitHub)';

  @override
  String get aboutLicenses => 'Software Licenses';

  @override
  String get aboutDevelopedBy => 'Developed with ❤️ by Oksigenia';

  @override
  String get dialogClose => 'Close';

  @override
  String get permSmsText =>
      'Missing SMS permissions. The app cannot send alerts.';

  @override
  String get phoneLabel => 'Phone (e.g. +1...)';

  @override
  String get btnAdd => 'Add';

  @override
  String get noContacts => 'No contacts configured.';

  @override
  String get inactivityTitle => 'Inactivity Time';

  @override
  String get invalidNumberWarning => 'Invalid or too short number';

  @override
  String get contactMain => 'Main contact — also gets live tracking';

  @override
  String get inactivitySubtitle =>
      'Time without movement before calling for help.';

  @override
  String get dialogPermissionTitle => 'How to enable permissions';

  @override
  String get dialogPermissionStep1 => '1. Tap \'Go to settings\' below.';

  @override
  String get dialogPermissionStep2 =>
      '2. On the new screen, tap the 3 dots (⠇) top right.';

  @override
  String get dialogPermissionStep3 =>
      '3. Select \'Allow restricted settings\' (if visible).';

  @override
  String get dialogPermissionStep4 => '4. Return to this app.';

  @override
  String get btnGoToSettings => 'Go to settings';

  @override
  String get timerLabel => 'Timer';

  @override
  String get timerSeconds => 'sec';

  @override
  String get permSmsOk => 'SMS Permission Active';

  @override
  String get permSensorsOk => 'Sensors Active';

  @override
  String get permNotifOk => 'Notifications Active';

  @override
  String get permSmsMissing => 'Missing SMS Permission';

  @override
  String get permSensorsMissing => 'Missing Sensors';

  @override
  String get permNotifMissing => 'Missing Notifications';

  @override
  String get permOverlayMissing => 'Missing Overlay Permission';

  @override
  String get permDialogTitle => 'Permission Required';

  @override
  String get permSmsHelpTitle => 'SMS Help';

  @override
  String get permGoSettings => 'Go to Settings';

  @override
  String get gpsHelpTitle => 'About GPS';

  @override
  String get gpsHelpBody =>
      'Accuracy depends on your phone\'s physical chip and direct sky visibility.\n\nIndoors, in garages, or tunnels, satellite signal is blocked, and location may be approximate or null.\n\nOksigenia will always try to triangulate the best possible position.';

  @override
  String get holdToCancel => 'Hold to cancel';

  @override
  String get statusMonitorStopped => 'Monitor stopped.';

  @override
  String get statusScreenSleep => 'Screen sleeping soon.';

  @override
  String get btnRestartSystem => 'Restart system';

  @override
  String get smsDyingGasp => 'BATTERY <5%. System shutting down. Loc:';

  @override
  String get smsHelpMessage => 'HELP! I need assistance.';

  @override
  String get smsBeaconHeader => 'OKSIGENIA SOS - follow-up (NOT a new alarm):';

  @override
  String get batteryDialogTitle => 'Battery Restriction';

  @override
  String get btnDisableBatterySaver => 'Disable saver';

  @override
  String get batteryDialogBody =>
      'The system is restricting this app\'s battery. For SOS to work in the background, you must select \'Unrestricted\' or \'Don\'t Optimize\'.';

  @override
  String get permBgLocationTitle => 'GPS in background';

  @override
  String get bgLocationDialogBody =>
      'When the alarm fires, your phone is usually in your pocket with the screen off. For the SOS to leave with your exact position at that moment, Android needs location set to \'Allow all the time\'.\n\nYour location never leaves the phone: no internet, no cloud, no trackers — it only travels inside the SOS SMS to your own contacts.\n\nOn the next screen, choose \'Allow all the time\'.';

  @override
  String get whyPermsBgLocation =>
      'Gets your GPS position while the screen is off or the app is in the background — exactly when an SOS fires. The location is only ever sent inside the SOS SMS to your contacts; it never leaves your phone otherwise.';

  @override
  String get btnEnableBgLocation => 'Allow all the time';

  @override
  String get permLocMissing => 'Missing Location Permission';

  @override
  String get slideStopSystem => 'Hold to stop everything';

  @override
  String get onboardingTitle => 'Configure your safety system';

  @override
  String get onboardingSubtitle =>
      'These permissions are essential for Oksigenia SOS to protect you in the field.';

  @override
  String get onboardingGrant => 'Grant';

  @override
  String get onboardingGranted => 'Granted ✓';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingFinish => 'All set — open the app';

  @override
  String get onboardingMandatory => 'Required to activate monitoring';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get fullScreenIntentTitle => 'Lock Screen Alarm';

  @override
  String get fullScreenIntentBody =>
      'Allows the alarm to appear on top of the lock screen. Without this, the alarm sounds but the screen does not wake. On Android 14+: Settings → Apps → Oksigenia SOS → Full-screen notifications.';

  @override
  String get btnEnableFullScreenIntent => 'Enable';

  @override
  String get pauseMonitoringSheet =>
      'Pause all monitoring for… (resumes by itself)';

  @override
  String get pauseTitle => 'Monitoring paused';

  @override
  String get pauseResumeNow => 'Resume now';

  @override
  String get pauseResumedMsg => 'Monitoring resumed';

  @override
  String get pauseHoldHint => 'Hold to pause';

  @override
  String get pauseSec5 => '5 seconds';

  @override
  String get liveTrackingTitle => 'Live Tracking';

  @override
  String get liveTrackingSubtitle =>
      'Sends your GPS position by SMS at regular intervals.';

  @override
  String get liveTrackingInterval => 'Send interval';

  @override
  String get liveTrackingShutdownReminder => 'Shutdown reminder';

  @override
  String get liveTrackingNoReminder => '❌ No reminder';

  @override
  String get liveTrackingReminder2h => '⏰ After 2 hours';

  @override
  String get liveTrackingReminder3h => '⏰ After 3 hours';

  @override
  String get liveTrackingReminder4h => '⏰ After 4 hours';

  @override
  String get liveTrackingReminder5h => '⏰ After 5 hours';

  @override
  String get liveTrackingLegalTitle => '⚠️ SMS Costs';

  @override
  String get liveTrackingLegalBody =>
      'Live Tracking sends one SMS per interval to your primary contact. Your carrier\'s rates apply. You are solely responsible for all messaging costs.';

  @override
  String get liveTrackingActivate => 'Activate tracking';

  @override
  String get liveTrackingDeactivate => 'Deactivate';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Next update in $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live Tracking Active';

  @override
  String get liveTrackingPausedSOS => 'Paused — SOS active';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Test mode: Live Tracking will send every $time.';
  }

  @override
  String get selectLanguage => 'Select language';

  @override
  String get whyPermsTitle => 'Why these permissions?';

  @override
  String get whyPermsSms =>
      'Sends emergency alerts by SMS to your contacts. Works without internet.';

  @override
  String get whyPermsLocation =>
      'Includes GPS coordinates in the alert so rescuers know exactly where you are.';

  @override
  String get whyPermsNotifications =>
      'Shows monitoring status and lets you cancel a false alarm from the lock screen.';

  @override
  String get whyPermsActivity =>
      'Detects movement patterns to avoid false alarms when walking or running.';

  @override
  String get whyPermsSensors =>
      'Reads the accelerometer to detect the G-force of a fall.';

  @override
  String get whyPermsBattery =>
      'Prevents Android from killing the app while it monitors in the background.';

  @override
  String get whyPermsFullScreen =>
      'Shows the alarm over the lock screen so you can respond without unlocking.';

  @override
  String get sentinelGreen => 'System active';

  @override
  String get sentinelYellow => 'Impact detected. Analysing…';

  @override
  String get sentinelOrange => 'Alert imminent!';

  @override
  String get sentinelRed => 'Alarm active';

  @override
  String get activityProfileTitle => 'Activity profile';

  @override
  String get activityProfileSubtitle =>
      'Pick the activity closest to yours. It sets how hard a knock must be to count as a fall and how long it waits before the alarm.';

  @override
  String get profileTrekking => 'Trekking / Hiking';

  @override
  String get profileTrekkingDesc =>
      'Default. Walking outdoors with the phone in a pocket or backpack. Balanced sensitivity.';

  @override
  String get profileRunning => 'Running (road)';

  @override
  String get profileRunningDesc =>
      'Road running on asphalt or hard pavement. Higher impact threshold (10G) and adaptive cadence detector — handles the persistent horizontal-G of running gait that breaks the walk-baseline cadence check.';

  @override
  String get profileTrailMtb => 'Trail running / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Higher impact threshold and more permissive cadence — constant vibration on uneven ground would otherwise trigger false alarms.';

  @override
  String get profileMountaineering => 'Mountaineering';

  @override
  String get profileMountaineeringDesc =>
      'Same baseline as trekking with a longer 90-second observation window after impact, accounting for slow recoveries on technical terrain.';

  @override
  String get profileParagliding => 'Paragliding';

  @override
  String get profileParaglidingDesc =>
      'Automatic fall detection is disabled — accelerometer cannot reliably distinguish flight manoeuvres from a fall. Manual SOS and inactivity monitor remain active.';

  @override
  String get profileKayak => 'Kayak / Watersports';

  @override
  String get profileKayakDesc =>
      'Automatic fall detection is disabled — water absorbs impact and floating motion is not informative. Use the inactivity monitor and manual SOS.';

  @override
  String get profileEquitation => 'Horse riding';

  @override
  String get profileEquitationDesc =>
      'Automatic fall detection is disabled — horse cadence (trot, canter) interferes with the human-walk detector. The inactivity monitor and manual SOS protect during the ride.';

  @override
  String get profileProfessional => 'Professional / Rescue';

  @override
  String get profileProfessionalDesc =>
      'Extended 120-second observation window for advanced operational use where recovery time after a fall may exceed standard timeouts.';

  @override
  String get homeAlertSensorPermDenied => 'Sensor permission denied';

  @override
  String get homeConfirmTitleImpact => 'Impact detection';

  @override
  String get homeConfirmTitleObservation => 'Observation';

  @override
  String get homeConfirmTitleGps => 'GPS interval';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'On, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Off';

  @override
  String get homeProfileNoFallWarning =>
      'This profile does not detect falls. Turn on the Inactivity Monitor; the SOS button always works.';

  @override
  String get homeActionApply => 'Apply';

  @override
  String get smsBeaconDistance => 'from the SOS point.';

  @override
  String get homeBeaconBanner =>
      'Sending location updates to your contact after the SOS — tap to stop';

  @override
  String get beaconStopped => 'Movement alerts stopped';

  @override
  String get smsLimitBanner => 'SMS limit too low — your SOS may not get out';

  @override
  String get smsLimitTitle => 'Android\'s SMS limit is too low';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'This phone asks for confirmation once an app sends more than $limit SMS in a short time. Your SOS needs $needed ($parts per contact): if nobody confirms, part of it will not be sent.\n\nRaise the limit to at least $needed (on LineageOS: Trust → SMS message limit) and restart the phone to be sure: on some phones the change only takes effect after a restart. Or use fewer contacts or a shorter custom message.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'This phone asks for confirmation before any app sends an SMS (\"Always confirm\"): if nobody confirms, your SOS will not be sent.\n\nChoose a limit of at least $needed (on LineageOS: Trust → SMS message limit) and restart the phone to be sure: on some phones the change only takes effect after a restart.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Not protected — this profile has no fall detection. Turn on the Inactivity Monitor.';

  @override
  String get homeFallUnavailable => 'Not available in this profile';

  @override
  String homeAlertPaused(String time) {
    return 'Paused until $time';
  }

  @override
  String get a11ySosHint =>
      'Hold for 3 seconds to send an alert to your contacts';

  @override
  String get a11ySosLongPress => 'send an SOS';

  @override
  String get a11ySosCountdown => 'SOS in 3 seconds. Double-tap to cancel.';

  @override
  String get a11yStopLabel => 'Stop Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Hold for 2 seconds. Stops all monitoring and closes the app.';

  @override
  String get a11yStopLongPress => 'stop monitoring and close the app';

  @override
  String get a11yStopCountdown => 'Closing in 2 seconds. Double-tap to cancel.';

  @override
  String get a11yAlarmCancelHint => 'Hold for 2 seconds to cancel the alert';

  @override
  String get a11yAlarmCancelLongPress => 'cancel the alert';

  @override
  String get a11yAlarmCancelCountdown =>
      'Cancelling the alert in 2 seconds. Double-tap to keep it.';

  @override
  String get a11yMotionOk => 'Motion sensor working';

  @override
  String get a11yMotionOff => 'Motion sensor not allowed';

  @override
  String a11yBattery(int level) {
    return 'Battery $level%';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Battery $level%, restricted by Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS accurate to $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: no position yet';

  @override
  String get a11yAddContact => 'Add contact';

  @override
  String a11yDeleteContact(String number) {
    return 'Delete $number';
  }

  @override
  String get a11yStopTracking => 'Stop live tracking';

  @override
  String get contactCheckTitle => 'Is the country code right?';

  @override
  String contactCheckBody(String number) {
    return 'Your SOS will be texted to $number. If the country code is wrong, write the number with + and its country code.';
  }

  @override
  String get contactCheckSave => 'Yes, save';

  @override
  String get contactCheckEdit => 'Correct it';

  @override
  String get onboardingPermLocation => 'GPS / Location';

  @override
  String get onboardingPermNotifications => 'Notifications';

  @override
  String get onboardingPermActivity => 'Physical activity';

  @override
  String get onboardingPermSensors => 'Motion sensors';

  @override
  String get onboardingSettingsLocation => 'Location';

  @override
  String get onboardingSettingsSensors => 'Sensors';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Settings → Apps → Oksigenia SOS → Permissions → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Step 1 done: Android has shown its security notice.';

  @override
  String get onboardingSmsStep2 => '2. Open Settings (button below).';

  @override
  String get onboardingSmsStep3 =>
      '3. Tap ⋮ (top right) → \"Allow restricted settings\" → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Permissions → SMS → Allow.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: I\'m heading out at $start and will be back by $back. If you haven\'t heard from me by $deadline, call $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Route: $note';
  }

  @override
  String get smsPlanStartPoint => 'Starting from here:';

  @override
  String get smsPlanNoFix => 'No GPS position at the start.';

  @override
  String get smsPlanBack => 'OKSIGENIA: I\'m back and I\'m OK.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: running late, now back by $back. If you haven\'t heard from me by $deadline, call $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Not back: I planned to be back by $time.';
  }

  @override
  String get alertOverdueBody => 'You haven\'t come back from your exit plan.';

  @override
  String alarmWhatOverdue(String time) {
    return 'You were due back at $time';
  }

  @override
  String get planReminderTitle => 'Are you back?';

  @override
  String planReminderBody(String time) {
    return 'Answer before $time or I\'ll alert your contacts.';
  }

  @override
  String planCardBack(String time) {
    return 'Back at $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'If not, I\'ll alert your contacts at $time';
  }

  @override
  String get planBack => 'I\'m back';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Exit plan';

  @override
  String get planRowSub => 'Your contacts will know when you\'ll be back';

  @override
  String get planRowAction => 'Prepare';

  @override
  String planOverdueTitle(String time) {
    return 'Are you back? You were due at $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'I\'ll alert your contacts at $time, in $left';
  }

  @override
  String get planSnoozedTitle => 'You\'re OK, but you\'re not back yet';

  @override
  String planSnoozedAsk(String time) {
    return 'I\'ll ask you again at $time';
  }

  @override
  String get planSentOne => 'Sent to your contact';

  @override
  String planSentAll(String count) {
    return 'Sent to your $count contacts';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Sent to $sent of $total. I keep trying the rest';
  }

  @override
  String get planSentNone => 'Your contacts don\'t have it yet: I keep trying';

  @override
  String get planLate => 'I\'ll be late';

  @override
  String get planLateTitle => 'How much later?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, back at $time';
  }

  @override
  String get planDetailCalm =>
      'The plan already counts on your phone: if you don\'t come back, the alarm goes off anyway.';

  @override
  String get planEnded => 'Plan over. I\'ve told them you\'re OK';

  @override
  String get planEndedNoSignal =>
      'Plan over. I\'ll tell them as soon as there\'s signal';

  @override
  String get planEndedNotSent => 'Plan over. Your contacts never got it.';

  @override
  String get planStopTitle => 'You have an exit plan running';

  @override
  String get planStopBody =>
      'If you stop now, your contacts won\'t know you\'re back.';

  @override
  String get planStopBack => 'I\'m back: tell them and stop';

  @override
  String get planScreenTitle => 'Exit plan';

  @override
  String get planBackAtLabel => 'Back at';

  @override
  String planIn(String time) {
    return 'in $time';
  }

  @override
  String get planDeadlineLabel => 'If I\'m not back, alert at';

  @override
  String get planRouteLabel => 'Route (optional)';

  @override
  String get planRouteHint => 'Teide by Montaña Blanca';

  @override
  String get planWhoLabel => 'Who';

  @override
  String get planNoContacts => 'Add an emergency contact first.';

  @override
  String get planNoneChosen => 'Choose at least one contact';

  @override
  String get planWhatTheyGet => 'What they get';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Send the plan';

  @override
  String get planSending => 'Sending…';

  @override
  String get afterOkTitle => 'OK, I\'m still watching';

  @override
  String get afterOkNobody => 'Your contacts haven\'t received anything.';

  @override
  String get afterOkHeading => 'So it doesn\'t go off again at this stop';

  @override
  String afterOkPause(String time) {
    return 'Pause $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Back on by itself at $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Switch to $time';
  }

  @override
  String get afterOkLongerDetail => 'From now on, until you change it';

  @override
  String get afterOkKeep => 'Leave it as it is';

  @override
  String afterOkKeepDetail(String time) {
    return 'Stays at $time';
  }

  @override
  String get afterOkAutoClose => 'If you don\'t choose, it stays as it is.';
}
