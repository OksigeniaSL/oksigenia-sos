import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sv')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Oksigenia SOS'**
  String get appTitle;

  /// No description provided for @sosButton.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButton;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get statusReady;

  /// No description provided for @statusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting satellites...'**
  String get statusConnecting;

  /// No description provided for @statusLocationFixed.
  ///
  /// In en, this message translates to:
  /// **'Location fixed'**
  String get statusLocationFixed;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Alert sent successfully.'**
  String get statusSent;

  /// No description provided for @alarmSendingNow.
  ///
  /// In en, this message translates to:
  /// **'Sending alert…'**
  String get alarmSendingNow;

  /// No description provided for @alarmSendFailed.
  ///
  /// In en, this message translates to:
  /// **'SOS not sent'**
  String get alarmSendFailed;

  /// No description provided for @btnRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get btnRetry;

  /// No description provided for @statusSendFailed.
  ///
  /// In en, this message translates to:
  /// **'⚠️ SOS not sent'**
  String get statusSendFailed;

  /// No description provided for @statusSendFailedBody.
  ///
  /// In en, this message translates to:
  /// **'No SMS could be sent. Check signal and contacts, then retry.'**
  String get statusSendFailedBody;

  /// No description provided for @statusSendRetrying.
  ///
  /// In en, this message translates to:
  /// **'Not every contact has it yet (no signal?). Retrying automatically.'**
  String get statusSendRetrying;

  /// No description provided for @pauseNotifResumesIn.
  ///
  /// In en, this message translates to:
  /// **'Resumes in {time}'**
  String pauseNotifResumesIn(String time);

  /// No description provided for @smsLiveTrackingHeader.
  ///
  /// In en, this message translates to:
  /// **'📍 LIVE TRACKING — Oksigenia SOS'**
  String get smsLiveTrackingHeader;

  /// No description provided for @smsLiveCheckinHeader.
  ///
  /// In en, this message translates to:
  /// **'✅ I\'M OK — Oksigenia SOS'**
  String get smsLiveCheckinHeader;

  /// No description provided for @sentPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert sent to {sent} of {total} contacts'**
  String sentPartialTitle(String sent, String total);

  /// No description provided for @sentBeaconInfo.
  ///
  /// In en, this message translates to:
  /// **'If you move more than 300 m, your new location is sent to your contacts.'**
  String get sentBeaconInfo;

  /// No description provided for @sentStopExplain.
  ///
  /// In en, this message translates to:
  /// **'The button below stops the location updates and the pending retries. Press it only when you are safe.'**
  String get sentStopExplain;

  /// No description provided for @btnSafeStop.
  ///
  /// In en, this message translates to:
  /// **'I\'m safe: tell them and stop'**
  String get btnSafeStop;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String statusError(Object error);

  /// No description provided for @menuWeb.
  ///
  /// In en, this message translates to:
  /// **'Official Website'**
  String get menuWeb;

  /// No description provided for @menuSupport.
  ///
  /// In en, this message translates to:
  /// **'Tech Support'**
  String get menuSupport;

  /// No description provided for @menuLanguages.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguages;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Legal'**
  String get menuPrivacy;

  /// No description provided for @menuDonate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get menuDonate;

  /// No description provided for @menuX.
  ///
  /// In en, this message translates to:
  /// **'𝕏 (Twitter)'**
  String get menuX;

  /// No description provided for @menuInsta.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get menuInsta;

  /// No description provided for @motto.
  ///
  /// In en, this message translates to:
  /// **'Respira > Inspira > Crece;'**
  String get motto;

  /// No description provided for @panicMessage.
  ///
  /// In en, this message translates to:
  /// **'🆘 *OKSIGENIA ALERT* 🆘\n\nI need urgent help.\n📍 Location: {link}\n\nRespira > Inspira > Crece;'**
  String panicMessage(Object link);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency Phone'**
  String get settingsLabel;

  /// No description provided for @settingsHint.
  ///
  /// In en, this message translates to:
  /// **'Ex: +1 555 123 456'**
  String get settingsHint;

  /// No description provided for @settingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get settingsSave;

  /// No description provided for @settingsSavedMsg.
  ///
  /// In en, this message translates to:
  /// **'Contact saved successfully'**
  String get settingsSavedMsg;

  /// No description provided for @errorNoContact.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Configure a contact first!'**
  String get errorNoContact;

  /// No description provided for @autoModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fall Detection'**
  String get autoModeLabel;

  /// No description provided for @autoModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Monitors severe impacts.'**
  String get autoModeDescription;

  /// No description provided for @inactivityModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Inactivity Monitor'**
  String get inactivityModeLabel;

  /// No description provided for @inactivityModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Alerts if no movement is detected.'**
  String get inactivityModeDescription;

  /// No description provided for @alertFallDetected.
  ///
  /// In en, this message translates to:
  /// **'Impact detected!'**
  String get alertFallDetected;

  /// No description provided for @alertFallBody.
  ///
  /// In en, this message translates to:
  /// **'Severe fall detected. Are you okay?'**
  String get alertFallBody;

  /// No description provided for @alertInactivityDetected.
  ///
  /// In en, this message translates to:
  /// **'Inactivity detected!'**
  String get alertInactivityDetected;

  /// No description provided for @alertInactivityBody.
  ///
  /// In en, this message translates to:
  /// **'No movement detected. Are you okay?'**
  String get alertInactivityBody;

  /// No description provided for @btnImOkay.
  ///
  /// In en, this message translates to:
  /// **'I\'m okay'**
  String get btnImOkay;

  /// No description provided for @disclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Legal notice & privacy'**
  String get disclaimerTitle;

  /// No description provided for @disclaimerText.
  ///
  /// In en, this message translates to:
  /// **'Oksigenia SOS is a support tool, not a substitute for professional emergency services. Its operation depends on external factors: battery, GPS signal, and mobile coverage.\n\nBy activating this app, you accept that the software is provided \'as is\' and release the developers from legal liability for technical failures. You are responsible for your own safety.\n\nSMS Service Costs: All messaging costs are the responsibility of the user according to their mobile carrier\'s rates. Oksigenia does not cover or charge for these messages.'**
  String get disclaimerText;

  /// No description provided for @btnAccept.
  ///
  /// In en, this message translates to:
  /// **'I accept the risk'**
  String get btnAccept;

  /// No description provided for @btnDecline.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get btnDecline;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyPolicyContent.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy & terms\n\n1. No data collection\nOksigenia SOS operates locally. We do not upload data to the cloud nor sell your information.\n\n2. Permissions\n- Location: For coordinates in case of alert.\n- SMS: Exclusively to send the distress message.\n\n3. Limitation of liability\nApp provided \'as is\'. We are not responsible for coverage or hardware failures.'**
  String get privacyPolicyContent;

  /// No description provided for @advSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Features'**
  String get advSettingsTitle;

  /// No description provided for @advSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Multi-contact, GPS Tracking...'**
  String get advSettingsSubtitle;

  /// No description provided for @dialogCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'💎 Oksigenia Community'**
  String get dialogCommunityTitle;

  /// No description provided for @dialogCommunityBody.
  ///
  /// In en, this message translates to:
  /// **'This is the Community version (Free).'**
  String get dialogCommunityBody;

  /// No description provided for @dialogStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'🔒 Oksigenia Pro'**
  String get dialogStoreTitle;

  /// No description provided for @dialogStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to PRO to unlock multiple contacts and real-time tracking.'**
  String get dialogStoreBody;

  /// No description provided for @btnDonate.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee ☕'**
  String get btnDonate;

  /// No description provided for @btnSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get btnSubscribe;

  /// No description provided for @btnClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get btnClose;

  /// No description provided for @permSmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Danger! SMS permission blocked'**
  String get permSmsTitle;

  /// No description provided for @permSmsBody.
  ///
  /// In en, this message translates to:
  /// **'App cannot send alerts even with saved contacts.'**
  String get permSmsBody;

  /// No description provided for @permSmsButton.
  ///
  /// In en, this message translates to:
  /// **'Enable SMS in Settings'**
  String get permSmsButton;

  /// No description provided for @restrictedSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restricted Settings'**
  String get restrictedSettingsTitle;

  /// No description provided for @restrictedSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Android has restricted this permission because the app was installed manually (side-loaded).'**
  String get restrictedSettingsBody;

  /// No description provided for @contactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get contactsTitle;

  /// No description provided for @contactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The first one (Main) will receive GPS tracking.'**
  String get contactsSubtitle;

  /// No description provided for @contactsAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add number'**
  String get contactsAddHint;

  /// No description provided for @contactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'⚠️ No contacts. Alert will not be sent.'**
  String get contactsEmpty;

  /// No description provided for @messageTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Message'**
  String get messageTitle;

  /// No description provided for @messageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sent before the coordinates.'**
  String get messageSubtitle;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Ex: Diabetic. North Route...'**
  String get messageHint;

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'GPS Tracking'**
  String get trackingTitle;

  /// No description provided for @trackingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sends position to Main contact every X time.'**
  String get trackingSubtitle;

  /// No description provided for @trackOff.
  ///
  /// In en, this message translates to:
  /// **'❌ Disabled'**
  String get trackOff;

  /// No description provided for @track30.
  ///
  /// In en, this message translates to:
  /// **'⏱️ Every 30 min'**
  String get track30;

  /// No description provided for @track60.
  ///
  /// In en, this message translates to:
  /// **'⏱️ Every 1 hour'**
  String get track60;

  /// No description provided for @track120.
  ///
  /// In en, this message translates to:
  /// **'⏱️ Every 2 hours'**
  String get track120;

  /// No description provided for @inactivityTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Time before Alert'**
  String get inactivityTimeTitle;

  /// No description provided for @inactivityTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How long without movement before alerting?'**
  String get inactivityTimeSubtitle;

  /// No description provided for @ina30s.
  ///
  /// In en, this message translates to:
  /// **'🧪 30 sec (test mode)'**
  String get ina30s;

  /// No description provided for @ina1h.
  ///
  /// In en, this message translates to:
  /// **'⏱️ 1 hour (Recommended)'**
  String get ina1h;

  /// No description provided for @ina2h.
  ///
  /// In en, this message translates to:
  /// **'⏱️ 2 hours (Long break)'**
  String get ina2h;

  /// No description provided for @ina30m.
  ///
  /// In en, this message translates to:
  /// **'⏱️ 30 min'**
  String get ina30m;

  /// No description provided for @ina45m.
  ///
  /// In en, this message translates to:
  /// **'⏱️ 45 min'**
  String get ina45m;

  /// No description provided for @inactivityShortWarning.
  ///
  /// In en, this message translates to:
  /// **'With a short time, the alarm can go off during a break or with the phone lying still in your backpack. It sounds for 30 s before alerting your contacts, so you can stop it.'**
  String get inactivityShortWarning;

  /// No description provided for @testModeWarning.
  ///
  /// In en, this message translates to:
  /// **'Test mode: the alarm goes off in 30 s.'**
  String get testModeWarning;

  /// No description provided for @toastHoldToSOS.
  ///
  /// In en, this message translates to:
  /// **'Hold button to SOS'**
  String get toastHoldToSOS;

  /// No description provided for @donateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'💎 Support the Project'**
  String get donateDialogTitle;

  /// No description provided for @donateDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This app is Free & Open Source Software. If it keeps you safe, buy us a coffee.'**
  String get donateDialogBody;

  /// No description provided for @donateBtn.
  ///
  /// In en, this message translates to:
  /// **'Donate via PayPal'**
  String get donateBtn;

  /// No description provided for @donateClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get donateClose;

  /// No description provided for @alertSendingIn.
  ///
  /// In en, this message translates to:
  /// **'Alerting your contacts in'**
  String get alertSendingIn;

  /// No description provided for @alertCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get alertCancel;

  /// No description provided for @warningKeepAlive.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open in the background. If you swipe it away from recent apps, protection may stop.'**
  String get warningKeepAlive;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @menuShareLog.
  ///
  /// In en, this message translates to:
  /// **'Share log'**
  String get menuShareLog;

  /// No description provided for @menuShareLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'To report a problem. Phone numbers hidden, positions rounded to about 100 m.'**
  String get menuShareLogSubtitle;

  /// No description provided for @shareLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is no log yet.'**
  String get shareLogEmpty;

  /// No description provided for @shadowModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Record mode (beta)'**
  String get shadowModeTitle;

  /// No description provided for @shadowModeBody.
  ///
  /// In en, this message translates to:
  /// **'Notes knocks over 4 G and how they end, with the sensor data, to tune fall detection, also in Horse riding, which does not have it yet. And every 2 s, whether the phone moves and how fast you go, to tune inactivity. In Paragliding it notes the flight: take-off, landing and whether it would have asked (turn on the Inactivity Monitor). It never sounds and does not change the alarm. Uses the GPS, a little more battery and up to 25 MB. Sent with “Share log”.'**
  String get shadowModeBody;

  /// No description provided for @homeAlertDndSilent.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb is silencing everything: the alarm will not sound. Tap to fix.'**
  String get homeAlertDndSilent;

  /// No description provided for @dndDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'The alarm cannot sound'**
  String get dndDialogTitle;

  /// No description provided for @dndDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb is in total silence (or in a mode that does not let alarms through). Android then mutes every alarm, the vibration and the screen. The SOS SMS still goes out when the countdown ends, and the torch flashes during the alarm. Let alarms through in the Do Not Disturb settings.'**
  String get dndDialogBody;

  /// No description provided for @dndOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb settings'**
  String get dndOpenSettings;

  /// No description provided for @dndAllowAccess.
  ///
  /// In en, this message translates to:
  /// **'Let the alarm through'**
  String get dndAllowAccess;

  /// No description provided for @dndAccessExplain.
  ///
  /// In en, this message translates to:
  /// **'On this Android version the app can get past Do Not Disturb while its alarm sounds, if you give it Do Not Disturb access.'**
  String get dndAccessExplain;

  /// No description provided for @backstopTitle.
  ///
  /// In en, this message translates to:
  /// **'Oksigenia SOS stopped watching'**
  String get backstopTitle;

  /// No description provided for @backstopBody.
  ///
  /// In en, this message translates to:
  /// **'Android closed the app. Open it to be protected again.'**
  String get backstopBody;

  /// No description provided for @keepAliveTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep Android from closing it'**
  String get keepAliveTitle;

  /// No description provided for @keepAliveIntro.
  ///
  /// In en, this message translates to:
  /// **'Some phones close background apps even with unrestricted battery, and protection stops without warning.'**
  String get keepAliveIntro;

  /// No description provided for @keepAliveSamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung: Settings › Battery › Background usage limits › “Never sleeping apps”, and add Oksigenia SOS. In the app\'s battery, “Unrestricted”.'**
  String get keepAliveSamsung;

  /// No description provided for @keepAliveXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi, Redmi and POCO: turn on its “Autostart”, set its battery saver to “No restrictions” and lock it with the padlock in Recents.'**
  String get keepAliveXiaomi;

  /// No description provided for @keepAliveHuawei.
  ///
  /// In en, this message translates to:
  /// **'Huawei and Honor: in “App launch”, manage it manually with the three switches on, and lock it with the padlock in Recents.'**
  String get keepAliveHuawei;

  /// No description provided for @keepAliveOppo.
  ///
  /// In en, this message translates to:
  /// **'Oppo, Realme and OnePlus: allow auto-start and background activity, and don\'t optimise its battery. Check again after every update.'**
  String get keepAliveOppo;

  /// No description provided for @keepAliveOther.
  ///
  /// In en, this message translates to:
  /// **'In the app\'s battery, “Unrestricted”. If you use extreme battery saver, add it to the essential apps.'**
  String get keepAliveOther;

  /// No description provided for @keepAliveOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open the settings'**
  String get keepAliveOpenSettings;

  /// No description provided for @keepAliveUnusedOff.
  ///
  /// In en, this message translates to:
  /// **'Android may pause it and remove its permissions if you don\'t open it for months.'**
  String get keepAliveUnusedOff;

  /// No description provided for @keepAliveUnusedOk.
  ///
  /// In en, this message translates to:
  /// **'Android will not pause it, even if you don\'t open it.'**
  String get keepAliveUnusedOk;

  /// No description provided for @keepAliveUnusedFix.
  ///
  /// In en, this message translates to:
  /// **'Prevent it'**
  String get keepAliveUnusedFix;

  /// No description provided for @homeAlertUnusedPause.
  ///
  /// In en, this message translates to:
  /// **'Android may pause Oksigenia if you don\'t open it for months. Tap to prevent it.'**
  String get homeAlertUnusedPause;

  /// No description provided for @indicatorSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get indicatorSensor;

  /// No description provided for @indicatorNoSensor.
  ///
  /// In en, this message translates to:
  /// **'No sensor'**
  String get indicatorNoSensor;

  /// No description provided for @gpsSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get gpsSearching;

  /// No description provided for @gpsNoPermission.
  ///
  /// In en, this message translates to:
  /// **'No permission'**
  String get gpsNoPermission;

  /// No description provided for @smsCauseFall.
  ///
  /// In en, this message translates to:
  /// **'Possible fall at {time}, alarm not cancelled.'**
  String smsCauseFall(String time);

  /// No description provided for @smsCauseInactivity.
  ///
  /// In en, this message translates to:
  /// **'No movement since {time}, alarm not cancelled.'**
  String smsCauseInactivity(String time);

  /// No description provided for @smsCauseManual.
  ///
  /// In en, this message translates to:
  /// **'I pressed SOS at {time}.'**
  String smsCauseManual(String time);

  /// No description provided for @smsOldFix.
  ///
  /// In en, this message translates to:
  /// **'Position from {time}, not current:'**
  String smsOldFix(String time);

  /// No description provided for @smsNoFix.
  ///
  /// In en, this message translates to:
  /// **'No GPS position yet: it will follow as soon as I have one.'**
  String get smsNoFix;

  /// No description provided for @smsWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'Call me. If I don\'t answer, call emergency services and give these coordinates.'**
  String get smsWhatToDo;

  /// No description provided for @smsWhatToDoNoFix.
  ///
  /// In en, this message translates to:
  /// **'Call me. If I don\'t answer, call emergency services.'**
  String get smsWhatToDoNoFix;

  /// No description provided for @smsTestHeader.
  ///
  /// In en, this message translates to:
  /// **'TEST of Oksigenia SOS, NOT an emergency: do not call anyone. A real alert looks like this:'**
  String get smsTestHeader;

  /// No description provided for @smsBatteryLow.
  ///
  /// In en, this message translates to:
  /// **'OKSIGENIA: battery at {pct}%, my phone will switch off soon and stop watching over me. Not an SOS.'**
  String smsBatteryLow(String pct);

  /// No description provided for @smsLastPosition.
  ///
  /// In en, this message translates to:
  /// **'Last position {time}:'**
  String smsLastPosition(String time);

  /// No description provided for @smsNoPosition.
  ///
  /// In en, this message translates to:
  /// **'No GPS position.'**
  String get smsNoPosition;

  /// No description provided for @sentYourPosition.
  ///
  /// In en, this message translates to:
  /// **'Your position'**
  String get sentYourPosition;

  /// No description provided for @sentPositionFrom.
  ///
  /// In en, this message translates to:
  /// **'Your position at {time}'**
  String sentPositionFrom(String time);

  /// No description provided for @sentCoordinatesCopied.
  ///
  /// In en, this message translates to:
  /// **'Coordinates copied'**
  String get sentCoordinatesCopied;

  /// No description provided for @sentCallNumber.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String sentCallNumber(String number);

  /// No description provided for @welcomeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell your contact'**
  String get welcomeDialogTitle;

  /// No description provided for @welcomeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Send {number} an SMS explaining what they\'ll get if an alarm goes off, and what to do?'**
  String welcomeDialogBody(String number);

  /// No description provided for @welcomeSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get welcomeSend;

  /// No description provided for @welcomeLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get welcomeLater;

  /// No description provided for @welcomeSent.
  ///
  /// In en, this message translates to:
  /// **'Message sent'**
  String get welcomeSent;

  /// No description provided for @welcomeFailed.
  ///
  /// In en, this message translates to:
  /// **'The message could not be sent'**
  String get welcomeFailed;

  /// No description provided for @smsWelcome.
  ///
  /// In en, this message translates to:
  /// **'Oksigenia SOS: I\'ve added you as my emergency contact. If I fall and don\'t move, or press SOS, you\'ll get an SMS starting with SOS OKSIGENIA with my position. Then call me; if I don\'t answer, call emergency services and give the coordinates. No need to reply.'**
  String get smsWelcome;

  /// No description provided for @bandProtected.
  ///
  /// In en, this message translates to:
  /// **'Protected'**
  String get bandProtected;

  /// No description provided for @bandPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get bandPaused;

  /// No description provided for @bandUnprotected.
  ///
  /// In en, this message translates to:
  /// **'Not protected'**
  String get bandUnprotected;

  /// No description provided for @bandResumesAt.
  ///
  /// In en, this message translates to:
  /// **'Resumes by itself at {time}'**
  String bandResumesAt(String time);

  /// No description provided for @bandTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on Falls or Inactivity'**
  String get bandTurnOn;

  /// No description provided for @modeFalls.
  ///
  /// In en, this message translates to:
  /// **'Falls'**
  String get modeFalls;

  /// No description provided for @modeInactivity.
  ///
  /// In en, this message translates to:
  /// **'{time} of inactivity'**
  String modeInactivity(String time);

  /// No description provided for @modeFallsAndInactivity.
  ///
  /// In en, this message translates to:
  /// **'Falls and {time} of inactivity'**
  String modeFallsAndInactivity(String time);

  /// No description provided for @toggleFallsSub.
  ///
  /// In en, this message translates to:
  /// **'{profile}, impact of {g} G'**
  String toggleFallsSub(String profile, String g);

  /// No description provided for @toggleInactivitySub.
  ///
  /// In en, this message translates to:
  /// **'No movement for {time}'**
  String toggleInactivitySub(String time);

  /// No description provided for @warnNoContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody will get the SOS'**
  String get warnNoContactTitle;

  /// No description provided for @warnNoContactWhy.
  ///
  /// In en, this message translates to:
  /// **'There are no contacts'**
  String get warnNoContactWhy;

  /// No description provided for @warnDndTitle.
  ///
  /// In en, this message translates to:
  /// **'The alarm won\'t sound'**
  String get warnDndTitle;

  /// No description provided for @warnDndWhy.
  ///
  /// In en, this message translates to:
  /// **'Do Not Disturb silences everything'**
  String get warnDndWhy;

  /// No description provided for @warnBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery at {pct}%'**
  String warnBatteryTitle(String pct);

  /// No description provided for @warnBatteryWhy.
  ///
  /// In en, this message translates to:
  /// **'Your contacts get a message at 8%'**
  String get warnBatteryWhy;

  /// No description provided for @verbAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get verbAdd;

  /// No description provided for @verbFix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get verbFix;

  /// No description provided for @verbStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get verbStop;

  /// No description provided for @sosHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold for 3 s to call for help'**
  String get sosHoldHint;

  /// No description provided for @holdHint.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get holdHint;

  /// No description provided for @sentTitle.
  ///
  /// In en, this message translates to:
  /// **'SOS sent'**
  String get sentTitle;

  /// No description provided for @sentReachedOf.
  ///
  /// In en, this message translates to:
  /// **'To {sent} of {total} contacts.'**
  String sentReachedOf(String sent, String total);

  /// No description provided for @sentRetryingRest.
  ///
  /// In en, this message translates to:
  /// **'I keep trying the rest.'**
  String get sentRetryingRest;

  /// No description provided for @sentStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentStatusSent;

  /// No description provided for @sentStatusRetrying.
  ///
  /// In en, this message translates to:
  /// **'No signal, retrying in {time}'**
  String sentStatusRetrying(String time);

  /// No description provided for @sentStatusNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get sentStatusNotSent;

  /// No description provided for @sentCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get sentCopy;

  /// No description provided for @sentAltitude.
  ///
  /// In en, this message translates to:
  /// **'altitude'**
  String get sentAltitude;

  /// No description provided for @sentAccuracy.
  ///
  /// In en, this message translates to:
  /// **'accuracy'**
  String get sentAccuracy;

  /// No description provided for @tileBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get tileBattery;

  /// No description provided for @alarmQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you OK?'**
  String get alarmQuestion;

  /// No description provided for @alarmWhatFall.
  ///
  /// In en, this message translates to:
  /// **'A hard knock, then no movement.'**
  String get alarmWhatFall;

  /// No description provided for @alarmWhatInactivity.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t moved for {time}.'**
  String alarmWhatInactivity(String time);

  /// No description provided for @alarmWhatManual.
  ///
  /// In en, this message translates to:
  /// **'You asked for help.'**
  String get alarmWhatManual;

  /// No description provided for @alarmIfNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t answer, I\'ll alert your contacts in'**
  String get alarmIfNoAnswer;

  /// No description provided for @alarmHelpNow.
  ///
  /// In en, this message translates to:
  /// **'Get help now'**
  String get alarmHelpNow;

  /// No description provided for @alarmImOk.
  ///
  /// In en, this message translates to:
  /// **'I\'m OK'**
  String get alarmImOk;

  /// No description provided for @alarmSoundsUntil.
  ///
  /// In en, this message translates to:
  /// **'It rings and vibrates until you answer'**
  String get alarmSoundsUntil;

  /// No description provided for @sentToYourContact.
  ///
  /// In en, this message translates to:
  /// **'To your contact.'**
  String get sentToYourContact;

  /// No description provided for @sentToAllContacts.
  ///
  /// In en, this message translates to:
  /// **'To your {total} contacts.'**
  String sentToAllContacts(String total);

  /// No description provided for @smsAllClear.
  ///
  /// In en, this message translates to:
  /// **'OKSIGENIA: I\'m OK. The SOS of {time} is over, no help needed. No more updates will follow.'**
  String smsAllClear(String time);

  /// No description provided for @verbImSafe.
  ///
  /// In en, this message translates to:
  /// **'I\'m safe'**
  String get verbImSafe;

  /// No description provided for @safeDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you safe?'**
  String get safeDialogTitle;

  /// No description provided for @safeDialogBody.
  ///
  /// In en, this message translates to:
  /// **'I\'ll tell your contacts you\'re OK and stop the position updates.'**
  String get safeDialogBody;

  /// No description provided for @safeDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Tell them and stop'**
  String get safeDialogConfirm;

  /// No description provided for @landingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you land safely?'**
  String get landingQuestion;

  /// No description provided for @landingWhat.
  ///
  /// In en, this message translates to:
  /// **'You landed and haven\'t walked off.'**
  String get landingWhat;

  /// No description provided for @landingWalkHint.
  ///
  /// In en, this message translates to:
  /// **'If you walk off, I\'ll take it you\'re fine.'**
  String get landingWalkHint;

  /// No description provided for @alertLandingBody.
  ///
  /// In en, this message translates to:
  /// **'No answer after landing.'**
  String get alertLandingBody;

  /// No description provided for @smsCauseLanding.
  ///
  /// In en, this message translates to:
  /// **'No answer after landing at {time}.'**
  String smsCauseLanding(String time);

  /// No description provided for @settingsLandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask after landing (testing)'**
  String get settingsLandingTitle;

  /// No description provided for @settingsLandingBody.
  ///
  /// In en, this message translates to:
  /// **'After a flight, if you stay still or don\'t walk off, it asks whether you\'re OK. If you don\'t answer, it alerts your contacts. Needs the inactivity monitor on.'**
  String get settingsLandingBody;

  /// No description provided for @settingsLandingWindow.
  ///
  /// In en, this message translates to:
  /// **'Time to answer'**
  String get settingsLandingWindow;

  /// No description provided for @notifAnswerWithin.
  ///
  /// In en, this message translates to:
  /// **'Answer within {time} or I\'ll alert your contacts.'**
  String notifAnswerWithin(String time);

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Legal Disclaimer'**
  String get aboutDisclaimer;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code (GitHub)'**
  String get aboutSourceCode;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Software Licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutDevelopedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed with ❤️ by Oksigenia'**
  String get aboutDevelopedBy;

  /// No description provided for @dialogClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dialogClose;

  /// No description provided for @permSmsText.
  ///
  /// In en, this message translates to:
  /// **'Missing SMS permissions. The app cannot send alerts.'**
  String get permSmsText;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (e.g. +1...)'**
  String get phoneLabel;

  /// No description provided for @btnAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get btnAdd;

  /// No description provided for @noContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts configured.'**
  String get noContacts;

  /// No description provided for @inactivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Inactivity Time'**
  String get inactivityTitle;

  /// No description provided for @invalidNumberWarning.
  ///
  /// In en, this message translates to:
  /// **'Invalid or too short number'**
  String get invalidNumberWarning;

  /// No description provided for @contactMain.
  ///
  /// In en, this message translates to:
  /// **'Main contact — also gets live tracking'**
  String get contactMain;

  /// No description provided for @inactivitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Time without movement before calling for help.'**
  String get inactivitySubtitle;

  /// No description provided for @dialogPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'How to enable permissions'**
  String get dialogPermissionTitle;

  /// No description provided for @dialogPermissionStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Tap \'Go to settings\' below.'**
  String get dialogPermissionStep1;

  /// No description provided for @dialogPermissionStep2.
  ///
  /// In en, this message translates to:
  /// **'2. On the new screen, tap the 3 dots (⠇) top right.'**
  String get dialogPermissionStep2;

  /// No description provided for @dialogPermissionStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Select \'Allow restricted settings\' (if visible).'**
  String get dialogPermissionStep3;

  /// No description provided for @dialogPermissionStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Return to this app.'**
  String get dialogPermissionStep4;

  /// No description provided for @btnGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to settings'**
  String get btnGoToSettings;

  /// No description provided for @timerLabel.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerLabel;

  /// No description provided for @timerSeconds.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get timerSeconds;

  /// No description provided for @permSmsOk.
  ///
  /// In en, this message translates to:
  /// **'SMS Permission Active'**
  String get permSmsOk;

  /// No description provided for @permSensorsOk.
  ///
  /// In en, this message translates to:
  /// **'Sensors Active'**
  String get permSensorsOk;

  /// No description provided for @permNotifOk.
  ///
  /// In en, this message translates to:
  /// **'Notifications Active'**
  String get permNotifOk;

  /// No description provided for @permSmsMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing SMS Permission'**
  String get permSmsMissing;

  /// No description provided for @permSensorsMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing Sensors'**
  String get permSensorsMissing;

  /// No description provided for @permNotifMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing Notifications'**
  String get permNotifMissing;

  /// No description provided for @permOverlayMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing Overlay Permission'**
  String get permOverlayMissing;

  /// No description provided for @permDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permDialogTitle;

  /// No description provided for @permSmsHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'SMS Help'**
  String get permSmsHelpTitle;

  /// No description provided for @permGoSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get permGoSettings;

  /// No description provided for @gpsHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'About GPS'**
  String get gpsHelpTitle;

  /// No description provided for @gpsHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Accuracy depends on your phone\'s physical chip and direct sky visibility.\n\nIndoors, in garages, or tunnels, satellite signal is blocked, and location may be approximate or null.\n\nOksigenia will always try to triangulate the best possible position.'**
  String get gpsHelpBody;

  /// No description provided for @holdToCancel.
  ///
  /// In en, this message translates to:
  /// **'Hold to cancel'**
  String get holdToCancel;

  /// No description provided for @statusMonitorStopped.
  ///
  /// In en, this message translates to:
  /// **'Monitor stopped.'**
  String get statusMonitorStopped;

  /// No description provided for @statusScreenSleep.
  ///
  /// In en, this message translates to:
  /// **'Screen sleeping soon.'**
  String get statusScreenSleep;

  /// No description provided for @btnRestartSystem.
  ///
  /// In en, this message translates to:
  /// **'Restart system'**
  String get btnRestartSystem;

  /// No description provided for @smsDyingGasp.
  ///
  /// In en, this message translates to:
  /// **'BATTERY <5%. System shutting down. Loc:'**
  String get smsDyingGasp;

  /// No description provided for @smsHelpMessage.
  ///
  /// In en, this message translates to:
  /// **'HELP! I need assistance.'**
  String get smsHelpMessage;

  /// No description provided for @smsBeaconHeader.
  ///
  /// In en, this message translates to:
  /// **'OKSIGENIA SOS - follow-up (NOT a new alarm):'**
  String get smsBeaconHeader;

  /// No description provided for @batteryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery Restriction'**
  String get batteryDialogTitle;

  /// No description provided for @btnDisableBatterySaver.
  ///
  /// In en, this message translates to:
  /// **'Disable saver'**
  String get btnDisableBatterySaver;

  /// No description provided for @batteryDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The system is restricting this app\'s battery. For SOS to work in the background, you must select \'Unrestricted\' or \'Don\'t Optimize\'.'**
  String get batteryDialogBody;

  /// No description provided for @permBgLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'GPS in background'**
  String get permBgLocationTitle;

  /// No description provided for @bgLocationDialogBody.
  ///
  /// In en, this message translates to:
  /// **'When the alarm fires, your phone is usually in your pocket with the screen off. For the SOS to leave with your exact position at that moment, Android needs location set to \'Allow all the time\'.\n\nYour location never leaves the phone: no internet, no cloud, no trackers — it only travels inside the SOS SMS to your own contacts.\n\nOn the next screen, choose \'Allow all the time\'.'**
  String get bgLocationDialogBody;

  /// No description provided for @whyPermsBgLocation.
  ///
  /// In en, this message translates to:
  /// **'Gets your GPS position while the screen is off or the app is in the background — exactly when an SOS fires. The location is only ever sent inside the SOS SMS to your contacts; it never leaves your phone otherwise.'**
  String get whyPermsBgLocation;

  /// No description provided for @btnEnableBgLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow all the time'**
  String get btnEnableBgLocation;

  /// No description provided for @permLocMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing Location Permission'**
  String get permLocMissing;

  /// No description provided for @slideStopSystem.
  ///
  /// In en, this message translates to:
  /// **'Hold to stop everything'**
  String get slideStopSystem;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure your safety system'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'These permissions are essential for Oksigenia SOS to protect you in the field.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingGrant.
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get onboardingGrant;

  /// No description provided for @onboardingGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted ✓'**
  String get onboardingGranted;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingNext;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'All set — open the app'**
  String get onboardingFinish;

  /// No description provided for @onboardingMandatory.
  ///
  /// In en, this message translates to:
  /// **'Required to activate monitoring'**
  String get onboardingMandatory;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @fullScreenIntentTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock Screen Alarm'**
  String get fullScreenIntentTitle;

  /// No description provided for @fullScreenIntentBody.
  ///
  /// In en, this message translates to:
  /// **'Allows the alarm to appear on top of the lock screen. Without this, the alarm sounds but the screen does not wake. On Android 14+: Settings → Apps → Oksigenia SOS → Full-screen notifications.'**
  String get fullScreenIntentBody;

  /// No description provided for @btnEnableFullScreenIntent.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get btnEnableFullScreenIntent;

  /// No description provided for @pauseMonitoringSheet.
  ///
  /// In en, this message translates to:
  /// **'Pause all monitoring for… (resumes by itself)'**
  String get pauseMonitoringSheet;

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Monitoring paused'**
  String get pauseTitle;

  /// No description provided for @pauseResumeNow.
  ///
  /// In en, this message translates to:
  /// **'Resume now'**
  String get pauseResumeNow;

  /// No description provided for @pauseResumedMsg.
  ///
  /// In en, this message translates to:
  /// **'Monitoring resumed'**
  String get pauseResumedMsg;

  /// No description provided for @pauseHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Hold to pause'**
  String get pauseHoldHint;

  /// No description provided for @pauseSec5.
  ///
  /// In en, this message translates to:
  /// **'5 seconds'**
  String get pauseSec5;

  /// No description provided for @liveTrackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking'**
  String get liveTrackingTitle;

  /// No description provided for @liveTrackingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sends your GPS position by SMS at regular intervals.'**
  String get liveTrackingSubtitle;

  /// No description provided for @liveTrackingInterval.
  ///
  /// In en, this message translates to:
  /// **'Send interval'**
  String get liveTrackingInterval;

  /// No description provided for @liveTrackingShutdownReminder.
  ///
  /// In en, this message translates to:
  /// **'Shutdown reminder'**
  String get liveTrackingShutdownReminder;

  /// No description provided for @liveTrackingNoReminder.
  ///
  /// In en, this message translates to:
  /// **'❌ No reminder'**
  String get liveTrackingNoReminder;

  /// No description provided for @liveTrackingReminder2h.
  ///
  /// In en, this message translates to:
  /// **'⏰ After 2 hours'**
  String get liveTrackingReminder2h;

  /// No description provided for @liveTrackingReminder3h.
  ///
  /// In en, this message translates to:
  /// **'⏰ After 3 hours'**
  String get liveTrackingReminder3h;

  /// No description provided for @liveTrackingReminder4h.
  ///
  /// In en, this message translates to:
  /// **'⏰ After 4 hours'**
  String get liveTrackingReminder4h;

  /// No description provided for @liveTrackingReminder5h.
  ///
  /// In en, this message translates to:
  /// **'⏰ After 5 hours'**
  String get liveTrackingReminder5h;

  /// No description provided for @liveTrackingLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'⚠️ SMS Costs'**
  String get liveTrackingLegalTitle;

  /// No description provided for @liveTrackingLegalBody.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking sends one SMS per interval to your primary contact. Your carrier\'s rates apply. You are solely responsible for all messaging costs.'**
  String get liveTrackingLegalBody;

  /// No description provided for @liveTrackingActivate.
  ///
  /// In en, this message translates to:
  /// **'Activate tracking'**
  String get liveTrackingActivate;

  /// No description provided for @liveTrackingDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get liveTrackingDeactivate;

  /// No description provided for @liveTrackingNextUpdate.
  ///
  /// In en, this message translates to:
  /// **'Next update in {time}'**
  String liveTrackingNextUpdate(Object time);

  /// No description provided for @liveTrackingCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Tracking Active'**
  String get liveTrackingCardTitle;

  /// No description provided for @liveTrackingPausedSOS.
  ///
  /// In en, this message translates to:
  /// **'Paused — SOS active'**
  String get liveTrackingPausedSOS;

  /// No description provided for @liveTrackingTest1m.
  ///
  /// In en, this message translates to:
  /// **'🧪 1 min (test)'**
  String get liveTrackingTest1m;

  /// No description provided for @liveTrackingTest2m.
  ///
  /// In en, this message translates to:
  /// **'🧪 2 min (test)'**
  String get liveTrackingTest2m;

  /// No description provided for @liveTrackingTestWarning.
  ///
  /// In en, this message translates to:
  /// **'Test mode: Live Tracking will send every {time}.'**
  String liveTrackingTestWarning(Object time);

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @whyPermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Why these permissions?'**
  String get whyPermsTitle;

  /// No description provided for @whyPermsSms.
  ///
  /// In en, this message translates to:
  /// **'Sends emergency alerts by SMS to your contacts. Works without internet.'**
  String get whyPermsSms;

  /// No description provided for @whyPermsLocation.
  ///
  /// In en, this message translates to:
  /// **'Includes GPS coordinates in the alert so rescuers know exactly where you are.'**
  String get whyPermsLocation;

  /// No description provided for @whyPermsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Shows monitoring status and lets you cancel a false alarm from the lock screen.'**
  String get whyPermsNotifications;

  /// No description provided for @whyPermsActivity.
  ///
  /// In en, this message translates to:
  /// **'Detects movement patterns to avoid false alarms when walking or running.'**
  String get whyPermsActivity;

  /// No description provided for @whyPermsSensors.
  ///
  /// In en, this message translates to:
  /// **'Reads the accelerometer to detect the G-force of a fall.'**
  String get whyPermsSensors;

  /// No description provided for @whyPermsBattery.
  ///
  /// In en, this message translates to:
  /// **'Prevents Android from killing the app while it monitors in the background.'**
  String get whyPermsBattery;

  /// No description provided for @whyPermsFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Shows the alarm over the lock screen so you can respond without unlocking.'**
  String get whyPermsFullScreen;

  /// No description provided for @sentinelGreen.
  ///
  /// In en, this message translates to:
  /// **'System active'**
  String get sentinelGreen;

  /// No description provided for @sentinelYellow.
  ///
  /// In en, this message translates to:
  /// **'Impact detected. Analysing…'**
  String get sentinelYellow;

  /// No description provided for @sentinelOrange.
  ///
  /// In en, this message translates to:
  /// **'Alert imminent!'**
  String get sentinelOrange;

  /// No description provided for @sentinelRed.
  ///
  /// In en, this message translates to:
  /// **'Alarm active'**
  String get sentinelRed;

  /// No description provided for @activityProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity profile'**
  String get activityProfileTitle;

  /// No description provided for @activityProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick the activity closest to yours. It sets how hard a knock must be to count as a fall and how long it waits before the alarm.'**
  String get activityProfileSubtitle;

  /// No description provided for @profileTrekking.
  ///
  /// In en, this message translates to:
  /// **'Trekking / Hiking'**
  String get profileTrekking;

  /// No description provided for @profileTrekkingDesc.
  ///
  /// In en, this message translates to:
  /// **'Default. Walking outdoors with the phone in a pocket or backpack. Balanced sensitivity.'**
  String get profileTrekkingDesc;

  /// No description provided for @profileRunning.
  ///
  /// In en, this message translates to:
  /// **'Running (road)'**
  String get profileRunning;

  /// No description provided for @profileRunningDesc.
  ///
  /// In en, this message translates to:
  /// **'Road running on asphalt or hard pavement. Higher impact threshold (10G) and adaptive cadence detector — handles the persistent horizontal-G of running gait that breaks the walk-baseline cadence check.'**
  String get profileRunningDesc;

  /// No description provided for @profileTrailMtb.
  ///
  /// In en, this message translates to:
  /// **'Trail running / MTB'**
  String get profileTrailMtb;

  /// No description provided for @profileTrailMtbDesc.
  ///
  /// In en, this message translates to:
  /// **'Higher impact threshold and more permissive cadence — constant vibration on uneven ground would otherwise trigger false alarms.'**
  String get profileTrailMtbDesc;

  /// No description provided for @profileMountaineering.
  ///
  /// In en, this message translates to:
  /// **'Mountaineering'**
  String get profileMountaineering;

  /// No description provided for @profileMountaineeringDesc.
  ///
  /// In en, this message translates to:
  /// **'Same baseline as trekking with a longer 90-second observation window after impact, accounting for slow recoveries on technical terrain.'**
  String get profileMountaineeringDesc;

  /// No description provided for @profileParagliding.
  ///
  /// In en, this message translates to:
  /// **'Paragliding'**
  String get profileParagliding;

  /// No description provided for @profileParaglidingDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatic fall detection is disabled — accelerometer cannot reliably distinguish flight manoeuvres from a fall. Manual SOS and inactivity monitor remain active.'**
  String get profileParaglidingDesc;

  /// No description provided for @profileKayak.
  ///
  /// In en, this message translates to:
  /// **'Kayak / Watersports'**
  String get profileKayak;

  /// No description provided for @profileKayakDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatic fall detection is disabled — water absorbs impact and floating motion is not informative. Use the inactivity monitor and manual SOS.'**
  String get profileKayakDesc;

  /// No description provided for @profileEquitation.
  ///
  /// In en, this message translates to:
  /// **'Horse riding'**
  String get profileEquitation;

  /// No description provided for @profileEquitationDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatic fall detection is disabled — horse cadence (trot, canter) interferes with the human-walk detector. The inactivity monitor and manual SOS protect during the ride.'**
  String get profileEquitationDesc;

  /// No description provided for @profileProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional / Rescue'**
  String get profileProfessional;

  /// No description provided for @profileProfessionalDesc.
  ///
  /// In en, this message translates to:
  /// **'Extended 120-second observation window for advanced operational use where recovery time after a fall may exceed standard timeouts.'**
  String get profileProfessionalDesc;

  /// No description provided for @homeAlertSensorPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Sensor permission denied'**
  String get homeAlertSensorPermDenied;

  /// No description provided for @homeConfirmTitleImpact.
  ///
  /// In en, this message translates to:
  /// **'Impact detection'**
  String get homeConfirmTitleImpact;

  /// No description provided for @homeConfirmTitleObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get homeConfirmTitleObservation;

  /// No description provided for @homeConfirmTitleGps.
  ///
  /// In en, this message translates to:
  /// **'GPS interval'**
  String get homeConfirmTitleGps;

  /// No description provided for @homeConfirmValueOn.
  ///
  /// In en, this message translates to:
  /// **'On, {threshold} G'**
  String homeConfirmValueOn(int threshold);

  /// No description provided for @homeConfirmValueOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get homeConfirmValueOff;

  /// No description provided for @homeProfileNoFallWarning.
  ///
  /// In en, this message translates to:
  /// **'This profile does not detect falls. Turn on the Inactivity Monitor; the SOS button always works.'**
  String get homeProfileNoFallWarning;

  /// No description provided for @homeActionApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get homeActionApply;

  /// No description provided for @smsBeaconDistance.
  ///
  /// In en, this message translates to:
  /// **'from the SOS point.'**
  String get smsBeaconDistance;

  /// No description provided for @homeBeaconBanner.
  ///
  /// In en, this message translates to:
  /// **'Sending location updates to your contact after the SOS — tap to stop'**
  String get homeBeaconBanner;

  /// No description provided for @beaconStopped.
  ///
  /// In en, this message translates to:
  /// **'Movement alerts stopped'**
  String get beaconStopped;

  /// No description provided for @smsLimitBanner.
  ///
  /// In en, this message translates to:
  /// **'SMS limit too low — your SOS may not get out'**
  String get smsLimitBanner;

  /// No description provided for @smsLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Android\'s SMS limit is too low'**
  String get smsLimitTitle;

  /// No description provided for @smsLimitBody.
  ///
  /// In en, this message translates to:
  /// **'This phone asks for confirmation once an app sends more than {limit} SMS in a short time. Your SOS needs {needed} ({parts} per contact): if nobody confirms, part of it will not be sent.\n\nRaise the limit to at least {needed} (on LineageOS: Trust → SMS message limit) and restart the phone to be sure: on some phones the change only takes effect after a restart. Or use fewer contacts or a shorter custom message.'**
  String smsLimitBody(int limit, int needed, int parts);

  /// No description provided for @smsLimitBodyAlways.
  ///
  /// In en, this message translates to:
  /// **'This phone asks for confirmation before any app sends an SMS (\"Always confirm\"): if nobody confirms, your SOS will not be sent.\n\nChoose a limit of at least {needed} (on LineageOS: Trust → SMS message limit) and restart the phone to be sure: on some phones the change only takes effect after a restart.'**
  String smsLimitBodyAlways(int needed);

  /// No description provided for @homeAlertProfileNoImpact.
  ///
  /// In en, this message translates to:
  /// **'Not protected — this profile has no fall detection. Turn on the Inactivity Monitor.'**
  String get homeAlertProfileNoImpact;

  /// Subtitle of the greyed-out Fall Detection switch in profiles without impact detection (paragliding, kayak, horse riding).
  ///
  /// In en, this message translates to:
  /// **'Not available in this profile'**
  String get homeFallUnavailable;

  /// Home banner while monitoring is paused. time = local clock time when it resumes by itself (e.g. 14:32).
  ///
  /// In en, this message translates to:
  /// **'Paused until {time}'**
  String homeAlertPaused(String time);

  /// Screen-reader hint of the SOS button.
  ///
  /// In en, this message translates to:
  /// **'Hold for 3 seconds to send an alert to your contacts'**
  String get a11ySosHint;

  /// Screen readers say 'Double-tap and hold to …' followed by this (infinitive, lower case).
  ///
  /// In en, this message translates to:
  /// **'send an SOS'**
  String get a11ySosLongPress;

  /// Read by screen readers while the SOS countdown started from an accessibility long press runs.
  ///
  /// In en, this message translates to:
  /// **'SOS in 3 seconds. Double-tap to cancel.'**
  String get a11ySosCountdown;

  /// Screen-reader name of the hold-to-stop control at the bottom of Home.
  ///
  /// In en, this message translates to:
  /// **'Stop Oksigenia SOS'**
  String get a11yStopLabel;

  /// Screen-reader hint of the hold-to-stop control.
  ///
  /// In en, this message translates to:
  /// **'Hold for 2 seconds. Stops all monitoring and closes the app.'**
  String get a11yStopHint;

  /// Screen readers say 'Double-tap and hold to …' followed by this (infinitive, lower case).
  ///
  /// In en, this message translates to:
  /// **'stop monitoring and close the app'**
  String get a11yStopLongPress;

  /// Read by screen readers while the stop countdown started from an accessibility long press runs.
  ///
  /// In en, this message translates to:
  /// **'Closing in 2 seconds. Double-tap to cancel.'**
  String get a11yStopCountdown;

  /// Screen-reader hint of the alarm screen's hold-to-cancel control.
  ///
  /// In en, this message translates to:
  /// **'Hold for 2 seconds to cancel the alert'**
  String get a11yAlarmCancelHint;

  /// Screen readers say 'Double-tap and hold to …' followed by this (infinitive, lower case).
  ///
  /// In en, this message translates to:
  /// **'cancel the alert'**
  String get a11yAlarmCancelLongPress;

  /// Read by screen readers while the cancel countdown started from an accessibility long press runs. A double-tap stops it and the alert goes on.
  ///
  /// In en, this message translates to:
  /// **'Cancelling the alert in 2 seconds. Double-tap to keep it.'**
  String get a11yAlarmCancelCountdown;

  /// Screen-reader name of the motion (G-force) indicator on Home when the sensor works.
  ///
  /// In en, this message translates to:
  /// **'Motion sensor working'**
  String get a11yMotionOk;

  /// Screen-reader name of the motion indicator when the sensor permission is missing (tapping it explains).
  ///
  /// In en, this message translates to:
  /// **'Motion sensor not allowed'**
  String get a11yMotionOff;

  /// Screen-reader name of the battery indicator.
  ///
  /// In en, this message translates to:
  /// **'Battery {level}%'**
  String a11yBattery(int level);

  /// Battery indicator when Android's battery optimisation can stop the app (tapping it explains).
  ///
  /// In en, this message translates to:
  /// **'Battery {level}%, restricted by Android'**
  String a11yBatteryRestricted(int level);

  /// Screen-reader name of the GPS indicator with a fix.
  ///
  /// In en, this message translates to:
  /// **'GPS accurate to {meters} m'**
  String a11yGps(String meters);

  /// Screen-reader name of the GPS indicator showing '--'.
  ///
  /// In en, this message translates to:
  /// **'GPS: no position yet'**
  String get a11yGpsNone;

  /// Screen-reader name / tooltip of the + button in Settings.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get a11yAddContact;

  /// Screen-reader name / tooltip of the bin button next to a contact.
  ///
  /// In en, this message translates to:
  /// **'Delete {number}'**
  String a11yDeleteContact(String number);

  /// Tooltip / screen-reader name of the stop icon on Home's live-tracking card.
  ///
  /// In en, this message translates to:
  /// **'Stop live tracking'**
  String get a11yStopTracking;

  /// No description provided for @contactCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the country code right?'**
  String get contactCheckTitle;

  /// No description provided for @contactCheckBody.
  ///
  /// In en, this message translates to:
  /// **'Your SOS will be texted to {number}. If the country code is wrong, write the number with + and its country code.'**
  String contactCheckBody(String number);

  /// No description provided for @contactCheckSave.
  ///
  /// In en, this message translates to:
  /// **'Yes, save'**
  String get contactCheckSave;

  /// No description provided for @contactCheckEdit.
  ///
  /// In en, this message translates to:
  /// **'Correct it'**
  String get contactCheckEdit;

  /// No description provided for @onboardingPermLocation.
  ///
  /// In en, this message translates to:
  /// **'GPS / Location'**
  String get onboardingPermLocation;

  /// No description provided for @onboardingPermNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onboardingPermNotifications;

  /// No description provided for @onboardingPermActivity.
  ///
  /// In en, this message translates to:
  /// **'Physical activity'**
  String get onboardingPermActivity;

  /// No description provided for @onboardingPermSensors.
  ///
  /// In en, this message translates to:
  /// **'Motion sensors'**
  String get onboardingPermSensors;

  /// No description provided for @onboardingSettingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get onboardingSettingsLocation;

  /// No description provided for @onboardingSettingsSensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get onboardingSettingsSensors;

  /// No description provided for @onboardingSettingsPath.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → Oksigenia SOS → Permissions → {permission}'**
  String onboardingSettingsPath(String permission);

  /// No description provided for @onboardingSmsStep1Done.
  ///
  /// In en, this message translates to:
  /// **'Step 1 done: Android has shown its security notice.'**
  String get onboardingSmsStep1Done;

  /// No description provided for @onboardingSmsStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Open Settings (button below).'**
  String get onboardingSmsStep2;

  /// No description provided for @onboardingSmsStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Tap ⋮ (top right) → \"Allow restricted settings\" → PIN.'**
  String get onboardingSmsStep3;

  /// No description provided for @onboardingSmsStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Permissions → SMS → Allow.'**
  String get onboardingSmsStep4;

  /// No description provided for @smsPlanStart.
  ///
  /// In en, this message translates to:
  /// **'OKSIGENIA: I\'m heading out at {start} and will be back by {back}. If you haven\'t heard from me by {deadline}, call {number}.'**
  String smsPlanStart(
      String start, String back, String deadline, String number);

  /// No description provided for @smsPlanRoute.
  ///
  /// In en, this message translates to:
  /// **'Route: {note}'**
  String smsPlanRoute(String note);

  /// No description provided for @smsPlanStartPoint.
  ///
  /// In en, this message translates to:
  /// **'Starting from here:'**
  String get smsPlanStartPoint;

  /// No description provided for @smsPlanNoFix.
  ///
  /// In en, this message translates to:
  /// **'No GPS position at the start.'**
  String get smsPlanNoFix;

  /// No description provided for @smsPlanBack.
  ///
  /// In en, this message translates to:
  /// **'OKSIGENIA: I\'m back and I\'m OK.'**
  String get smsPlanBack;

  /// No description provided for @smsPlanLate.
  ///
  /// In en, this message translates to:
  /// **'OKSIGENIA: running late, now back by {back}. If you haven\'t heard from me by {deadline}, call {number}.'**
  String smsPlanLate(String back, String deadline, String number);

  /// No description provided for @smsCauseOverdue.
  ///
  /// In en, this message translates to:
  /// **'Not back: I planned to be back by {time}.'**
  String smsCauseOverdue(String time);

  /// No description provided for @alertOverdueBody.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t come back from your exit plan.'**
  String get alertOverdueBody;

  /// No description provided for @alarmWhatOverdue.
  ///
  /// In en, this message translates to:
  /// **'You were due back at {time}'**
  String alarmWhatOverdue(String time);

  /// No description provided for @planReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you back?'**
  String get planReminderTitle;

  /// No description provided for @planReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Answer before {time} or I\'ll alert your contacts.'**
  String planReminderBody(String time);

  /// No description provided for @planCardBack.
  ///
  /// In en, this message translates to:
  /// **'Back at {time}'**
  String planCardBack(String time);

  /// No description provided for @planCardIfNot.
  ///
  /// In en, this message translates to:
  /// **'If not, I\'ll alert your contacts at {time}'**
  String planCardIfNot(String time);

  /// No description provided for @planBack.
  ///
  /// In en, this message translates to:
  /// **'I\'m back'**
  String get planBack;

  /// No description provided for @planLate30.
  ///
  /// In en, this message translates to:
  /// **'+30 min'**
  String get planLate30;

  /// No description provided for @planRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit plan'**
  String get planRowTitle;

  /// No description provided for @planRowSub.
  ///
  /// In en, this message translates to:
  /// **'Your contacts will know when you\'ll be back'**
  String get planRowSub;

  /// No description provided for @planRowAction.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get planRowAction;

  /// No description provided for @planOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you back? You were due at {time}'**
  String planOverdueTitle(String time);

  /// No description provided for @planAlertAt.
  ///
  /// In en, this message translates to:
  /// **'I\'ll alert your contacts at {time}, in {left}'**
  String planAlertAt(String time, String left);

  /// No description provided for @planSnoozedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re OK, but you\'re not back yet'**
  String get planSnoozedTitle;

  /// No description provided for @planSnoozedAsk.
  ///
  /// In en, this message translates to:
  /// **'I\'ll ask you again at {time}'**
  String planSnoozedAsk(String time);

  /// No description provided for @planSentOne.
  ///
  /// In en, this message translates to:
  /// **'Sent to your contact'**
  String get planSentOne;

  /// No description provided for @planSentAll.
  ///
  /// In en, this message translates to:
  /// **'Sent to your {count} contacts'**
  String planSentAll(String count);

  /// No description provided for @planSentSome.
  ///
  /// In en, this message translates to:
  /// **'Sent to {sent} of {total}. I keep trying the rest'**
  String planSentSome(String sent, String total);

  /// No description provided for @planSentNone.
  ///
  /// In en, this message translates to:
  /// **'Your contacts don\'t have it yet: I keep trying'**
  String get planSentNone;

  /// No description provided for @planLate.
  ///
  /// In en, this message translates to:
  /// **'I\'ll be late'**
  String get planLate;

  /// No description provided for @planLateTitle.
  ///
  /// In en, this message translates to:
  /// **'How much later?'**
  String get planLateTitle;

  /// No description provided for @planLateOption.
  ///
  /// In en, this message translates to:
  /// **'+{add}, back at {time}'**
  String planLateOption(String add, String time);

  /// No description provided for @planDetailCalm.
  ///
  /// In en, this message translates to:
  /// **'The plan already counts on your phone: if you don\'t come back, the alarm goes off anyway.'**
  String get planDetailCalm;

  /// No description provided for @planEnded.
  ///
  /// In en, this message translates to:
  /// **'Plan over. I\'ve told them you\'re OK'**
  String get planEnded;

  /// No description provided for @planEndedNoSignal.
  ///
  /// In en, this message translates to:
  /// **'Plan over. I\'ll tell them as soon as there\'s signal'**
  String get planEndedNoSignal;

  /// No description provided for @planEndedNotSent.
  ///
  /// In en, this message translates to:
  /// **'Plan over. Your contacts never got it.'**
  String get planEndedNotSent;

  /// No description provided for @planStopTitle.
  ///
  /// In en, this message translates to:
  /// **'You have an exit plan running'**
  String get planStopTitle;

  /// No description provided for @planStopBody.
  ///
  /// In en, this message translates to:
  /// **'If you stop now, your contacts won\'t know you\'re back.'**
  String get planStopBody;

  /// No description provided for @planStopBack.
  ///
  /// In en, this message translates to:
  /// **'I\'m back: tell them and stop'**
  String get planStopBack;

  /// No description provided for @planScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit plan'**
  String get planScreenTitle;

  /// No description provided for @planBackAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Back at'**
  String get planBackAtLabel;

  /// No description provided for @planIn.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String planIn(String time);

  /// No description provided for @planDeadlineLabel.
  ///
  /// In en, this message translates to:
  /// **'If I\'m not back, alert at'**
  String get planDeadlineLabel;

  /// No description provided for @planRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Route (optional)'**
  String get planRouteLabel;

  /// No description provided for @planRouteHint.
  ///
  /// In en, this message translates to:
  /// **'Teide by Montaña Blanca'**
  String get planRouteHint;

  /// No description provided for @planWhoLabel.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get planWhoLabel;

  /// No description provided for @planNoContacts.
  ///
  /// In en, this message translates to:
  /// **'Add an emergency contact first.'**
  String get planNoContacts;

  /// No description provided for @planNoneChosen.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one contact'**
  String get planNoneChosen;

  /// No description provided for @planWhatTheyGet.
  ///
  /// In en, this message translates to:
  /// **'What they get'**
  String get planWhatTheyGet;

  /// No description provided for @planSmsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} SMS'**
  String planSmsCount(int count);

  /// No description provided for @planSend.
  ///
  /// In en, this message translates to:
  /// **'Send the plan'**
  String get planSend;

  /// No description provided for @planSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get planSending;

  /// No description provided for @afterOkTitle.
  ///
  /// In en, this message translates to:
  /// **'OK, I\'m still watching'**
  String get afterOkTitle;

  /// No description provided for @afterOkNobody.
  ///
  /// In en, this message translates to:
  /// **'Your contacts haven\'t received anything.'**
  String get afterOkNobody;

  /// No description provided for @afterOkHeading.
  ///
  /// In en, this message translates to:
  /// **'So it doesn\'t go off again at this stop'**
  String get afterOkHeading;

  /// No description provided for @afterOkPause.
  ///
  /// In en, this message translates to:
  /// **'Pause {time}'**
  String afterOkPause(String time);

  /// No description provided for @afterOkPauseUntil.
  ///
  /// In en, this message translates to:
  /// **'Back on by itself at {time}'**
  String afterOkPauseUntil(String time);

  /// No description provided for @afterOkLonger.
  ///
  /// In en, this message translates to:
  /// **'Switch to {time}'**
  String afterOkLonger(String time);

  /// No description provided for @afterOkLongerDetail.
  ///
  /// In en, this message translates to:
  /// **'From now on, until you change it'**
  String get afterOkLongerDetail;

  /// No description provided for @afterOkKeep.
  ///
  /// In en, this message translates to:
  /// **'Leave it as it is'**
  String get afterOkKeep;

  /// No description provided for @afterOkKeepDetail.
  ///
  /// In en, this message translates to:
  /// **'Stays at {time}'**
  String afterOkKeepDetail(String time);

  /// No description provided for @afterOkAutoClose.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t choose, it stays as it is.'**
  String get afterOkAutoClose;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'nb',
        'nl',
        'pl',
        'pt',
        'ru',
        'sv'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
