import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart'; 
import 'package:another_telephony/telephony.dart';
import 'package:oksigenia_sms/oksigenia_sms.dart';
import 'package:oksigenia_device/oksigenia_device.dart';
import 'activity_profile.dart';
import 'alert_cause.dart';
import 'alert_cause_texts.dart';
import 'exit_plan.dart';
import '../services/preferences_service.dart';
import '../utils/phone_utils.dart';
import '../utils/sentinel_log.dart';
import '../utils/sms_budget.dart';
import '../utils/sos_message.dart';
import '../utils/emergency_number.dart';
import '../utils/sms_splitter.dart';
import '../utils/sos_sms.dart';
import '../screens/settings_screen.dart';
import '../screens/alarm_screen.dart';
import '../screens/after_ok_screen.dart';
import '../screens/sent_screen.dart';
import '../screens/home_screen.dart';

export 'alert_cause.dart';

final GlobalKey<NavigatorState> oksigeniaNavigatorKey = GlobalKey<NavigatorState>();

enum SOSStatus { ready, scanning, locationFixed, preAlert, sent, error }
enum SentinelState { green, yellow, orange, red }

class SOSLogic extends ChangeNotifier with WidgetsBindingObserver {
  SOSStatus _status = SOSStatus.ready;
  String _errorMessage = '';
  static const platform = MethodChannel('com.oksigenia.sos/sms');
  final Telephony _telephony = Telephony.instance;

  bool _isFallDetectionActive = false;
  bool _isInactivityMonitorActive = false;
  DateTime? _pausedUntil;
  int _pauseFrozenElapsed = 0;

  bool _isLiveTrackingActive = false;
  DateTime? _liveTrackingNextSend;
  int _liveTrackingIntervalMinutes = 30;
  
  bool _uiCooldown = false;
  bool _ignoreSensors = true;
  bool _sentinelYellow = false;
  bool _sentinelOrange = false;
  
  AlertCause _lastTrigger = AlertCause.manual;
  // The cause of the SOS being sent from the UI, kept for a retry after it
  // fails.
  AlertCause _sendCause = AlertCause.manual;
  AlertCause get lastTrigger => _lastTrigger;

  int _currentInactivityLimit = 3600; 
  int get currentInactivityLimit => _currentInactivityLimit;

  double _visualGForce = 1.0;
  DateTime _lastMovementTime = DateTime.now();
  // The accelerometer listener used to call notifyListeners() on every sample
  // (50-200 a second), also with the app in the background: the UI isolate
  // never rested (about 22 % of a core measured with monitoring armed). Only
  // the G gauge needs those notifications, so they go out at most 10 times a
  // second and not at all while the app is not on screen.
  bool _appResumed = true;
  DateTime _lastGaugeNotify = DateTime.fromMillisecondsSinceEpoch(0);
  
  DateTime _lastSensorPacket = DateTime.now();
  bool _isWarmingUp = false;
  DateTime _lastCancellationTime = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _inactivityTimer;
  Timer? _periodicUpdateTimer;
  StreamSubscription? _accelerometerSubscription;
  StreamSubscription? _gpsSubscription;
  
  int _batteryLevel = 0;
  double _gpsAccuracy = 0.0;
  Timer? _healthCheckTimer;
  DateTime _lastBackgroundHealth = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastServiceRevive = DateTime.fromMillisecondsSinceEpoch(0);

  // init() se llama en main(), en cada initState de HomeScreen y en cada
  // resume: sin registrar las suscripciones aquí se acumulaban N listeners
  // duplicados (N pre-alerts paralelas, N health-checks de 5s).
  final List<StreamSubscription> _serviceSubscriptions = [];
  // Para causas automáticas Sylvia es el emisor: no mostramos "ENVIADO"
  // hasta su confirmación onSosSent.
  bool _awaitingServiceSend = false;
  Timer? _serviceSendTimeout;
  
  bool _sensorsPermissionOk = true;
  bool _batteryOptimizationOk = true;
  bool _fullScreenIntentOk = true;
  bool _bgLocationOk = true;
  // Smart Beacon activo tras un SOS: la UI lo refleja para ofrecer un botón
  // visible de parada (antes era imposible apagarlo desde la app).
  bool _beaconActive = false;
  // How the last SOS went, for the sent screen: contacts reached, contacts in
  // total, and how many wait in Sylvia's retry queue.
  int _sentCount = 0;
  int _sentTotal = 0;
  int _retryPendingCount = 0;

  bool _smsPermissionOk = true;
  bool _notificationPermissionOk = true;
  // #13: cuánto SMS cuesta un SOS frente al límite por app de Android. null =
  // aún sin calcular o el sistema no lo dice (se asume que cabe).
  SmsBudget? _smsBudget;
  DateTime _smsBudgetCheckedAt = DateTime.fromMillisecondsSinceEpoch(0);

  int get batteryLevel => _batteryLevel;
  SmsBudget? get smsBudget => _smsBudget;
  bool get smsRateLimitOk => _smsBudget?.ok ?? true;
  double get gpsAccuracy => _gpsAccuracy;
  bool get sensorsPermissionOk => _sensorsPermissionOk;

  // Do Not Disturb would keep the alarm mute and dark, and the alarm cannot
  // lift it itself (Android 15+, or no access granted): Home warns.
  bool _dndBlocksAlarm = false;
  bool get dndBlocksAlarm => _dndBlocksAlarm;
  // Android 14 and earlier without the access: granting it would fix it.
  bool _dndAccessHelps = false;
  bool get dndAccessHelps => _dndAccessHelps;
  Future<void> openDndSettings() => OksigeniaDevice.openDndSettings();

  // What keeps the app alive on this phone (26-11 study, B4-6): the brand for
  // its own advice and screen, and whether Android may pause the app after
  // months without opening it (hibernation takes the permissions away).
  bool _unusedExempt = true;
  bool get unusedExempt => _unusedExempt;
  KeepAliveBrand _brand = KeepAliveBrand.other;
  KeepAliveBrand get brand => _brand;
  Future<void> openUnusedAppSettings() => OksigeniaDevice.openUnusedAppSettings();
  Future<void> openBrandBatterySettings() => OksigeniaDevice.openBrandBatterySettings();
  Future<void> openDndAccessSettings() => OksigeniaDevice.openDndAccessSettings();
  bool get batteryOptimizationOk => _batteryOptimizationOk;
  bool get fullScreenIntentOk => _fullScreenIntentOk;
  bool get bgLocationOk => _bgLocationOk;
  bool get beaconActive => _beaconActive;
  int get sentCount => _sentCount;
  int get sentTotal => _sentTotal;
  int get retryPendingCount => _retryPendingCount;
  /// True when the last SOS reached every contact (or its count is unknown).
  bool get sentToEveryone => _sentTotal <= 0 || _sentCount >= _sentTotal;
  bool get smsPermissionOk => _smsPermissionOk;
  bool get notificationPermissionOk => _notificationPermissionOk;
  int get inactivityElapsedSeconds => isMonitoringPaused
      ? _pauseFrozenElapsed
      : DateTime.now().difference(_lastMovementTime).inSeconds;

  Timer? _preAlertTimer;
  int _countdownSeconds = 30; 
  int get currentCountdownSeconds => _countdownSeconds; 
  
  AudioPlayer? _audioPlayer; 
  final Battery _battery = Battery();

  SOSStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isFallDetectionActive => _isFallDetectionActive;
  bool get isInactivityMonitorActive => _isInactivityMonitorActive;
  bool get isMonitoringPaused => _pausedUntil != null && _pausedUntil!.isAfter(DateTime.now());
  int get pauseRemainingSeconds => _pausedUntil != null ? max(0, _pausedUntil!.difference(DateTime.now()).inSeconds) : 0;

  bool get isLiveTrackingActive => _isLiveTrackingActive;
  int get liveTrackingIntervalMinutes => _liveTrackingIntervalMinutes;
  int get liveTrackingNextSendSeconds => _liveTrackingNextSend != null
      ? max(0, _liveTrackingNextSend!.difference(DateTime.now()).inSeconds)
      : 0;

  double get currentGForce => _visualGForce;

  SentinelState get sentinelState {
    if (_status == SOSStatus.sent) return SentinelState.red;
    if (_status == SOSStatus.preAlert) return SentinelState.red;
    if (_sentinelOrange) return SentinelState.orange;
    if (_sentinelYellow) return SentinelState.yellow;
    return SentinelState.green;
  }

  Color get sentinelColor {
    switch (sentinelState) {
      case SentinelState.yellow: return Colors.amber;
      case SentinelState.orange: return Colors.orange;
      case SentinelState.red: return Colors.red;
      case SentinelState.green: return Colors.green;
    }
  }
  
  /// Fall detection that really runs: the switch alone is not enough in the
  /// profiles without impact detection (paragliding, kayak, horse riding).
  bool get fallDetectionEffective =>
      _isFallDetectionActive &&
      activityProfileConfigs[PreferencesService().getActivityProfile()]!.impactDetectionEnabled;

  /// Something automatic is watching: what "protected" may honestly mean.
  bool get protectionEffective => fallDetectionEffective || _isInactivityMonitorActive;

  /// What is watching, as the band and the notification say it: "Falls and 1 h
  /// of inactivity", "Falls", "1 h of inactivity". Joined with words, not a
  /// middle dot (Jujol, 29-11: AI tells list).
  String activeModesText(AppLocalizations t) {
    final String d = durationShort(_currentInactivityLimit);
    if (fallDetectionEffective && _isInactivityMonitorActive) return t.modeFallsAndInactivity(d);
    if (fallDetectionEffective) return t.modeFalls;
    if (_isInactivityMonitorActive) return t.modeInactivity(d);
    return '';
  }

  /// "1 h", "30 min", "30 s".
  static String durationShort(int seconds) {
    if (seconds < 60) return "$seconds s";
    if (seconds < 3600) return "${seconds ~/ 60} min";
    final int h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60;
    return m == 0 ? "$h h" : "$h h $m min";
  }

  // Location permission, so the GPS indicator can tell "searching" from "no
  // permission" (it showed «--» for both).
  bool _locationPermissionOk = true;
  bool get locationPermissionOk => _locationPermissionOk;

  String? get emergencyContact {
    final contacts = PreferencesService().getContacts();
    return contacts.isNotEmpty ? contacts.first : null;
  }

  /// The texts Sylvia shows and sends, in the language of [l10n].
  Map<String, String> _serviceTexts(AppLocalizations l10n) => {
        'alertFallDetected': l10n.alertFallDetected,
        'alertInactivityDetected': l10n.alertInactivityDetected,
        'alertInactivityBody': l10n.alertInactivityBody,
        'backstopTitle': l10n.backstopTitle,
        'backstopBody': l10n.backstopBody,
        'holdToCancel': l10n.holdToCancel,
        'landingQuestion': l10n.landingQuestion,
        'alarmQuestion': l10n.alarmQuestion,
        'notifAnswerWithin': l10n.notifAnswerWithin('{time}'),
        'planReminderTitle': l10n.planReminderTitle,
        'planReminderBody': l10n.planReminderBody('{time}'),
        'planCardBack': l10n.planCardBack('{time}'),
        'planCardIfNot': l10n.planCardIfNot('{time}'),
        'planBack': l10n.planBack,
        'planLate30': l10n.planLate30,
        ..._planSmsTexts(l10n).toMap(),
        'landingWalkHint': l10n.landingWalkHint,
        'alertLandingBody': l10n.alertLandingBody,
        'bandProtected': l10n.bandProtected,
        'bandPaused': l10n.bandPaused,
        'modeFalls': l10n.modeFalls,
        'modeInactivity': l10n.modeInactivity('{time}'),
        'modeFallsAndInactivity': l10n.modeFallsAndInactivity('{time}'),
        'alertSendingIn': l10n.alertSendingIn,
        'statusSent': l10n.statusSent,
        'statusSendFailed': l10n.statusSendFailed,
        'statusSendFailedBody': l10n.statusSendFailedBody,
        'statusSendRetrying': l10n.statusSendRetrying,
        'statusReady': l10n.statusReady,
        'smsHelpMessage': l10n.smsHelpMessage,
        ..._smsTexts(l10n).toMap(),
        'smsDyingGasp': l10n.smsDyingGasp,
        'pauseTitle': l10n.pauseTitle,
        // Sylvia fills in {time} on every refresh of the pause notification.
        'pauseNotifResumesIn': l10n.pauseNotifResumesIn('{time}'),
        'resumeNow': l10n.pauseResumeNow,
        'smsBeaconHeader': l10n.smsBeaconHeader,
        'smsBeaconDistance': l10n.smsBeaconDistance,
        // Sylvia fills in the two numbers.
        'sentPartialTitle': l10n.sentPartialTitle('{sent}', '{total}'),
        'liveTrackingTitle': l10n.liveTrackingTitle,
        'liveTrackingCardTitle': l10n.liveTrackingCardTitle,
        'liveTrackingShutdownReminder': l10n.liveTrackingShutdownReminder,
        'smsLiveTrackingHeader': l10n.smsLiveTrackingHeader,
        'smsLiveCheckinHeader': l10n.smsLiveCheckinHeader,
      };

  /// The app's texts for code that has no widget at hand (notifications, SMS).
  ///
  /// With a context it is the language on screen, and that language is
  /// remembered. Without one (the UI not built yet, or gone) it is the language
  /// the user chose by hand, else the last one the UI was shown in, else
  /// English. Before, that last case was always English for anyone who never
  /// picked a language in the menu: 'language_code' is only written there, and
  /// it is not written here either, or the app would stay in that language.
  Future<AppLocalizations> _l10nNow() async {
    final BuildContext? ctx = oksigeniaNavigatorKey.currentContext;
    if (ctx != null) {
      final AppLocalizations? onScreen = AppLocalizations.of(ctx);
      if (onScreen != null) {
        try {
          final sharedPrefs = await SharedPreferences.getInstance();
          final String lang = onScreen.localeName.split('_').first;
          if (sharedPrefs.getString(PreferencesService.keyLastUiLanguage) != lang) {
            await sharedPrefs.setString(PreferencesService.keyLastUiLanguage, lang);
          }
        } catch (_) {}
        return onScreen;
      }
    }
    String langCode = 'en';
    try {
      final sharedPrefs = await SharedPreferences.getInstance();
      langCode = sharedPrefs.getString('language_code') ??
          sharedPrefs.getString(PreferencesService.keyLastUiLanguage) ??
          'en';
    } catch (_) {}
    try {
      return await AppLocalizations.delegate.load(Locale(langCode));
    } catch (_) {
      return AppLocalizations.delegate.load(const Locale('en'));
    }
  }

  Future<void> _syncConfigWithService() async {
    final service = FlutterBackgroundService();
    if (!(await service.isRunning())) return;

    final prefs = PreferencesService();
    final Map<String, String> texts = _serviceTexts(await _l10nNow());

    service.invoke("setConfig", {
      "recipients": prefs.getContacts(),
      "customMessage": prefs.getSosMessage(),
      "texts": texts
    });
  }

  Future<void> init() async {
    if (_status == SOSStatus.preAlert || _status == SOSStatus.sent) {
      return; 
    }

    WidgetsBinding.instance.removeObserver(this);
    WidgetsBinding.instance.addObserver(this);
    // Unknown (null) before the first frame: taken as on screen.
    _appResumed = (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    
    // 🟢 FIX: Limpieza de buffer. Forzamos 1.0G visualmente al inicio.
    _visualGForce = 1.0;
    _ignoreSensors = true;
    // Aumentado a 4 segundos para asegurar purga completa
    Future.delayed(const Duration(seconds: 4), () => _ignoreSensors = false);
    
    await _loadSettings();
    await _checkPermissions(); 
    
    final service = FlutterBackgroundService();
    if (!(await service.isRunning())) {
      await service.startService();
    }
    
    Future.delayed(const Duration(seconds: 1), () => _syncConfigWithService());

    for (final sub in _serviceSubscriptions) {
      sub.cancel();
    }
    _serviceSubscriptions.clear();

    _serviceSubscriptions.add(service.on("onPauseResumed").listen((_) {
      _pausedUntil = null;
      _lastMovementTime = DateTime.now();
      _updateSylviaStatus();
      notifyListeners();
    }));

    // Sylvia's answer to getInactivityState (sent when the app comes back to
    // the screen): the counter resumes from Sylvia's clock, which kept going
    // while this one was stopped.
    _serviceSubscriptions.add(service.on("inactivityState").listen((event) {
      final dynamic elapsed = event?['elapsedSeconds'];
      if (elapsed is! int || !_isInactivityMonitorActive || isMonitoringPaused) return;
      _lastMovementTime = DateTime.now().subtract(Duration(seconds: elapsed));
      notifyListeners();
    }));

    // Sylvia ended the 30 s test limit after its SOS (decision 3).
    // "Did you land safely?" (issue #14): Sylvia asks, the alarm screen shows
    // it; it ends answered, walked off, flying again or unanswered.
    _serviceSubscriptions.add(service.on("onLandingAsk").listen((event) {
      final dynamic until = event?['untilMs'];
      final dynamic window = event?['windowS'];
      if (until is! int) return;
      _startLandingAsk(DateTime.fromMillisecondsSinceEpoch(until),
          window is int ? window : PreferencesService.defaultLandingWindowS);
    }));
    _serviceSubscriptions.add(service.on("onLandingAskEnded").listen((_) => _clearLandingAsk()));

    _serviceSubscriptions.add(service.on("inactivityLimitChanged").listen((event) async {
      final dynamic seconds = event?['seconds'];
      if (seconds is! int) return;
      _currentInactivityLimit = seconds;
      await PreferencesService().saveInactivityTime(seconds);
      notifyListeners();
    }));

    _serviceSubscriptions.add(service.on("onLiveTrackingSent").listen((_) async {
      if (_isLiveTrackingActive) {
        _liveTrackingNextSend = DateTime.now().add(Duration(minutes: _liveTrackingIntervalMinutes));
      }
      notifyListeners();
    }));

    _serviceSubscriptions.add(service.on("sentinelYellow").listen((_) {
      _sentinelYellow = true;
      _sentinelOrange = false;
      notifyListeners();
    }));

    _serviceSubscriptions.add(service.on("sentinelOrange").listen((_) {
      _sentinelYellow = true;
      _sentinelOrange = true;
      notifyListeners();
    }));

    _serviceSubscriptions.add(service.on("sentinelGreen").listen((_) {
      _sentinelYellow = false;
      _sentinelOrange = false;
      notifyListeners();
    }));

    _serviceSubscriptions.add(service.on("onAlarmTriggered").listen((event) {
      _sentinelYellow = false;
      _sentinelOrange = false;
      // M7: respetar la causa que envía Sylvia. Antes era SIEMPRE fall, así que
      // una alarma de inactividad se mostraba como "IMPACT DETECTED".
      _triggerPreAlert(AlertCause.parse(event?["cause"]), startedByService: true);
    }));

    _serviceSubscriptions.add(service.on("onSosSent").listen((event) {
      _onServiceSendResult(((event?["sent"]) ?? 0) as int, event);
    }));

    _startGForceMonitoring();
    _startHealthMonitor();
    _startPassiveGPS();
    _updateSylviaStatus();
  }

  Future<bool> arePermissionsRestricted() async {
    bool smsRestricted = await Permission.sms.isPermanentlyDenied;
    bool locRestricted = await Permission.location.isPermanentlyDenied;
    return smsRestricted || locRestricted;
  }

  void _startHealthMonitor() {
    _healthCheckTimer?.cancel();
    _checkHealth();
    _healthCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkHealth());
  }

  Future<void> _checkHealth() async {
    // Off screen nobody sees the icons: once every 30 s is enough for what
    // still matters there (the dying-gasp SMS and reviving a dead service).
    if (!_appResumed) {
      final DateTime now = DateTime.now();
      if (now.difference(_lastBackgroundHealth).inSeconds < 30) return;
      _lastBackgroundHealth = now;
    }
    try {
      _batteryLevel = await _battery.batteryLevel;
      _smsPermissionOk = await Permission.sms.isGranted;
      _notificationPermissionOk = await Permission.notification.isGranted;

      if (_isWarmingUp || !_appResumed) {
        // Warming up, or off screen with the accelerometer stopped on purpose:
        // a silent sensor here says nothing. Kept as it was.
        if (_isWarmingUp) _sensorsPermissionOk = true;
      } else {
        bool permActivity = await Permission.activityRecognition.isGranted;
        if (!permActivity) {
           _sensorsPermissionOk = false;
        } else {
           if (_isFallDetectionActive || _isInactivityMonitorActive) {
              bool isSensorAlive = DateTime.now().difference(_lastSensorPacket).inSeconds < 5;
              _sensorsPermissionOk = isSensorAlive;
           } else {
              _sensorsPermissionOk = true; 
           }
        }
      }

      _batteryOptimizationOk = await Permission.ignoreBatteryOptimizations.isGranted;
      _locationPermissionOk = await Permission.location.isGranted;
      final DndState? dnd = await OksigeniaDevice.dndState();
      _dndBlocksAlarm = dnd != null && dnd.blocksAlarm && !dnd.canLift;
      _dndAccessHelps = dnd != null && dnd.accessHelps && !dnd.access;
      final KeepAliveState? keep = await OksigeniaDevice.keepAlive();
      if (keep != null) {
        _unusedExempt = keep.unusedExempt;
        _brand = keep.brand;
      }
      // "Permitir siempre": sin él, en Android stock 11+ el servicio puede
      // quedarse sin GPS fresco justo cuando el SOS sale desde el bolsillo.
      // Cubre a usuarios existentes que no vuelven a pasar por el onboarding.
      _bgLocationOk = await Permission.locationAlways.isGranted;
      try {
        _fullScreenIntentOk = await platform.invokeMethod('canUseFullScreenIntent') ?? true;
      } catch (_) {}
      await refreshSmsBudget();
      if (_status != SOSStatus.locationFixed) _gpsAccuracy = 0.0;

      // Estado del beacon: lo escribe Sylvia en otro isolate, así que recargamos
      // antes de leer. Alimenta el banner de "detener avisos" en Home.
      try {
        final raw = await SharedPreferences.getInstance();
        await raw.reload();
        _beaconActive = raw.getBool('beacon_active') ?? false;
        _readPlan(raw);
        _adoptServiceAlarm(raw);
      } catch (_) {}

      bool isSystemArmed = _isFallDetectionActive || _isInactivityMonitorActive;
      // The last SMS before the battery dies is Sylvia's (maybeDyingGasp in
      // background_service.dart): one sender, also with the app closed.

      // Watchdog UI-side: si los toggles dicen "armado" pero Sylvia está
      // muerta, la UI mentiría mostrando protección inexistente. Revivir el
      // servicio y reenviar config (máx. un intento cada 30s para no
      // encadenar startForegroundService).
      // An exit plan needs Sylvia too: she keeps its reminder and its alarm.
      if ((isSystemArmed || _planActive) &&
          DateTime.now().difference(_lastServiceRevive).inSeconds > 30) {
        final service = FlutterBackgroundService();
        if (!(await service.isRunning())) {
          _lastServiceRevive = DateTime.now();
          debugPrint("LOGIC: ⚠️ Servicio muerto con sistema armado. Reviviendo...");
          await service.startService();
          Future.delayed(const Duration(seconds: 1), () {
            _syncConfigWithService();
            reapplyMonitoringConfig();
          });
        }
      }

      notifyListeners();
    } catch(e) { debugPrint("Health Check Error: $e"); }
  }

  // Sylvia can start an alarm while this UI is not listening yet: at start-up,
  // when the inactivity backstop came due with the service down, or when it
  // resumes a countdown after a respawn. Its onAlarmTriggered is then lost and
  // the siren sounded with no screen to cancel it from. The 5 s health check
  // picks the alarm up from what Sylvia leaves in prefs. The alarm, its siren
  // and its countdown stay Sylvia's: this only shows them. [p] must be freshly
  // reloaded.
  void _adoptServiceAlarm(SharedPreferences p) {
    if (_status != SOSStatus.ready && _status != SOSStatus.locationFixed) return;
    // Just cancelled: Sylvia may not have cleared its flag yet.
    if (DateTime.now().difference(_lastCancellationTime).inSeconds < 10) return;
    if (!(p.getBool('is_alarm_active') ?? false)) return;
    final int startMs = p.getInt('alarm_start_timestamp') ?? 0;
    if (startMs <= 0) return;
    final int remaining =
        30 - (DateTime.now().millisecondsSinceEpoch - startMs) ~/ 1000;
    // Over: Sylvia is sending or has sent, there is nothing left to cancel.
    if (remaining <= 0 || remaining > 30) return;
    final String causeName = p.getString(PreferencesService.keyAlarmCause) ?? '';
    final AlertCause cause = AlertCause.parse(causeName);
    debugPrint("LOGIC: 🚨 Alarma de Sylvia en curso sin pantalla ($causeName, ${remaining}s). Mostrándola.");
    _triggerPreAlert(cause, startedByService: true, countdown: remaining);
  }

  Future<void> requestBatteryOptimizationIgnore() async {
     var status = await Permission.ignoreBatteryOptimizations.request();
     if (status.isGranted) {
       _batteryOptimizationOk = true;
       notifyListeners();
     } else {
       openAppSettings();
     }
  }

  Future<void> requestBackgroundLocation() async {
    final status = await Permission.locationAlways.request();
    _bgLocationOk = status.isGranted;
    if (!_bgLocationOk) {
      // Android 11+ no muestra diálogo para este nivel: hay que ir a Ajustes.
      await openAppSettings();
    }
    notifyListeners();
  }

  Future<void> requestFullScreenIntentPermission() async {
    try {
      await platform.invokeMethod('requestFullScreenIntentPermission');
      await Future.delayed(const Duration(milliseconds: 500));
      _fullScreenIntentOk = await platform.invokeMethod('canUseFullScreenIntent') ?? true;
      notifyListeners();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appResumed = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      _startGForceMonitoring();
      if (_status == SOSStatus.preAlert || _status == SOSStatus.sent) return;

      // Off screen this clock did not run; Sylvia's did. Count from now until
      // Sylvia answers getInactivityState, so a stale mark from before the
      // pause cannot fire an inactivity alarm from here in the meantime.
      _lastMovementTime = DateTime.now();
      if (_isInactivityMonitorActive) {
        try { FlutterBackgroundService().invoke('getInactivityState'); } catch (_) {}
      }
      _checkHealth();
      if (_status == SOSStatus.ready || _status == SOSStatus.locationFixed) _startPassiveGPS();
      _syncConfigWithService();

    } else if (state == AppLifecycleState.paused) {
      // Off screen, this accelerometer and this GPS only fed the gauge, the
      // accuracy icon and a second inactivity clock. Sylvia has its own
      // sensors, its own clock and its own positions (decision 5, 28-11-2026):
      // keeping these alive cost about a fifth of a core and the GPS chip.
      _accelerometerSubscription?.cancel();
      _accelerometerSubscription = null;
      _gpsSubscription?.cancel();
      _gpsSubscription = null;
    }
  }

  Future<void> _loadSettings() async {
    final prefs = PreferencesService();
    _currentInactivityLimit = prefs.getInactivityTime();
    _isLiveTrackingActive = prefs.getLiveTrackingEnabled();
    _liveTrackingIntervalMinutes = prefs.getLiveTrackingIntervalMinutes();
    
    bool hasContact = emergencyContact != null;
    bool savedFallState = prefs.getFallDetectionState();
    
    if (savedFallState && hasContact) {
      _isFallDetectionActive = true; 
    } else {
      _isFallDetectionActive = false;
      if (savedFallState) prefs.saveFallDetectionState(false);
    }
    
    bool savedInactivityState = prefs.getInactivityState();
    bool inactivityToggleSentSetMonitoring = false;
    // Awaited intentionally — toggleInactivityMonitor calls startService(),
    // and the init flow below also checks isRunning() and may call it again.
    // Without the await, both fire concurrently and trigger a second
    // startForegroundService() that Android can't satisfy → FGS timeout.
    if (savedInactivityState && hasContact) {
      if (!_isInactivityMonitorActive) {
        await toggleInactivityMonitor(true);
        inactivityToggleSentSetMonitoring = true;
      }
    } else {
      if (_isInactivityMonitorActive) {
        await toggleInactivityMonitor(false);
        inactivityToggleSentSetMonitoring = true;
      }
      if (savedInactivityState) prefs.saveInactivityState(false);
    }

    // Skip the redundant invoke when toggleInactivityMonitor already sent it.
    // Two startForegroundService calls within ~150ms have triggered
    // ForegroundServiceDidNotStartInTimeException on Pixel 7 (Android 14, FGS
    // type=location). One coalesced invoke avoids the race entirely.
    if (!inactivityToggleSentSetMonitoring) {
      final service = FlutterBackgroundService();
      if (await service.isRunning()) {
         service.invoke("setMonitoring", {
           "active": _isFallDetectionActive,
           "inactivity_limit": _currentInactivityLimit,
           "inactivity_enabled": _isInactivityMonitorActive,
           "profile": PreferencesService().getActivityProfile().name,
         });
      }
    }

    if (_errorMessage == "NO_CONTACT") {
       if (hasContact || (!_isFallDetectionActive && !_isInactivityMonitorActive)) {
         _setStatus(SOSStatus.ready);
       }
    }

    final rawPrefs = await SharedPreferences.getInstance();
    // What follows is written by Sylvia, in another isolate: without a reload
    // this one only sees its own cached copy.
    try { await rawPrefs.reload(); } catch (_) {}

    // M1 (lado UI): restaurar una pausa en curso tras un respawn. Sylvia ya la
    // restaura por su lado (paused_until en prefs), pero la UI tenía su
    // _pausedUntil solo en memoria → al reabrir mostraba "activo" mientras el
    // servicio seguía pausado (engañoso). Releerla aquí alinea la UI con Sylvia.
    final int pausedUntilMs = rawPrefs.getInt('paused_until') ?? 0;
    if (pausedUntilMs > DateTime.now().millisecondsSinceEpoch) {
      _pausedUntil = DateTime.fromMillisecondsSinceEpoch(pausedUntilMs);
    }

    // The UI no longer turns a passed inactivity backstop into an alarm of its
    // own. It did, by writing is_alarm_active itself and running a countdown
    // with no siren and no vibration, and after 90 s it sent the SOS: a silent
    // pre-alarm. A backstop that came due is now Sylvia's business when it
    // starts (_loadConfigFromDisk): it watches the sensors for 45 s and, if
    // the phone stays still, raises the normal alarm. The siren and the
    // countdown are Sylvia's; this UI only shows them, here below, on
    // onAlarmTriggered or from _adoptServiceAlarm.

    // A landing question open while the UI was closed (the full-screen
    // notification opened it): show it.
    final int landingUntil = rawPrefs.getInt(PreferencesService.keyLandingAskUntil) ?? 0;
    if (landingUntil > DateTime.now().millisecondsSinceEpoch) {
      _startLandingAsk(DateTime.fromMillisecondsSinceEpoch(landingUntil),
          rawPrefs.getInt(PreferencesService.keyLandingWindowS) ?? PreferencesService.defaultLandingWindowS);
    }

    bool isZombieAlarming = rawPrefs.getBool('is_alarm_active') ?? false;

    if (isZombieAlarming) {
       debugPrint("LOGIC: 🧟 ¡Detectada alarma zombie!");
       try { await platform.invokeMethod('wakeScreen'); } catch (_) {}

       // Restaurar la causa real (persistida en _triggerPreAlert). El default
       // es fall, no manual: una alarma zombie sin causa conocida es casi
       // seguro del servicio, y con fall el emisor es Sylvia (sin doble SMS).
       final String causeName = rawPrefs.getString(PreferencesService.keyAlarmCause) ?? '';
       _lastTrigger = AlertCause.parse(causeName);

       int startTime = rawPrefs.getInt('alarm_start_timestamp') ?? 0;
       int now = DateTime.now().millisecondsSinceEpoch;
       int elapsedSeconds = ((now - startTime) / 1000).floor();
       int remaining = 30 - elapsedSeconds;

       if (remaining > 0) {
          _status = SOSStatus.preAlert;
          _countdownSeconds = remaining; 
          
          Future.delayed(const Duration(milliseconds: 500), _showAlarmScreen);

          _preAlertTimer?.cancel();
          _preAlertTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
            _countdownSeconds--;
            notifyListeners();
            if (_countdownSeconds <= 0) {
              timer.cancel();
              if (_lastTrigger == AlertCause.manual) {
                 try { FlutterBackgroundService().invoke("stopAlarm"); } catch (_) {}
                 sendSOS();
              } else {
                 _onAutoAlertSent();
              }
            }
          });
          notifyListeners();
          return;
       } else {
          debugPrint("LOGIC: 🧟 Tiempo agotado. Esperando confirmación de Sylvia...");
          await rawPrefs.setBool('is_alarm_active', false);
       }
    }

    bool sentRecently = rawPrefs.getBool('sos_sent_recently') ?? false;
    if (sentRecently) {
       _status = SOSStatus.sent;
       await rawPrefs.setBool('sos_sent_recently', false); 
       Future.delayed(const Duration(milliseconds: 500), () {
          if (oksigeniaNavigatorKey.currentState != null) {
             oksigeniaNavigatorKey.currentState!.popUntil((route) => route.isFirst);
             oksigeniaNavigatorKey.currentState!.push(
                MaterialPageRoute(builder: (context) => const SentScreen())
             );
          }
       });
       notifyListeners();
    }
  }

  void _onAutoAlertSent() {
    // Para causas automáticas el SMS lo envía Sylvia. Antes esto saltaba
    // directo a "ENVIADO" sin confirmación: si el servicio había muerto, el
    // usuario veía el check verde y nadie había recibido nada. Ahora queda en
    // scanning hasta el onSosSent real (con timeout honesto a error).
    _setStatus(SOSStatus.scanning);
    _awaitingServiceSend = true;
    _serviceSendTimeout?.cancel();
    // Sylvia can take up to ~15 s for the GPS plus ~20-30 s per contact before it
    // reports: a fixed 90 s made the UI send a duplicate SOS with 4+ contacts.
    final int contacts = PreferencesService().getContacts().length;
    _serviceSendTimeout = Timer(Duration(seconds: 90 + 30 * max(0, contacts - 1)), () async {
      if (_awaitingServiceSend) {
        _awaitingServiceSend = false;
        debugPrint("LOGIC: ❌ Sin confirmación de Sylvia tras 90s. Fallback de la UI.");
        // A4: Sylvia no confirmó (muerta o colgada — justo cuando el timer de
        // inactividad de la UI puede ser el único detector vivo). En vez de
        // rendirse con "error", la UI —que tiene permiso de SMS y el plugin a
        // mano— intenta el envío como último recurso. Guard anti-duplicado por
        // si Sylvia sí llegó a enviar.
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.reload();
          if (prefs.getBool('sos_sent_recently') ?? false) {
            _setStatus(SOSStatus.sent);
            return;
          }
        } catch (_) {}
        await sendSOS();
      }
    });
  }

  void _onServiceSendResult(int sentCount, [Map<String, dynamic>? details]) async {
    // Confirmación de Sylvia. Se acepta también en preAlert: si su zombie
    // ganó la carrera y ya envió, mostrar SentScreen es lo veraz.
    // Also from the error screen: a queued retry that got through later is the
    // truth the user must see.
    if (_status != SOSStatus.scanning && _status != SOSStatus.preAlert &&
        !(_status == SOSStatus.error && sentCount > 0)) {
      return;
    }
    _awaitingServiceSend = false;
    _serviceSendTimeout?.cancel();
    _preAlertTimer?.cancel();

    if (sentCount <= 0) {
      _setStatus(SOSStatus.error, "SMS_FAILED");
      return;
    }

    // What the sent screen will say: Sylvia tells how many contacts have it.
    final int? reached = (details?["reached"] ?? details?["sent"]) as int?;
    final int? total = details?["total"] as int?;
    if (reached != null && total != null) {
      _sentCount = reached;
      _sentTotal = total;
      _retryPendingCount = (details?["pending"] as int?) ?? 0;
    }
    _setStatus(SOSStatus.sent);
    final sharedPrefs = await SharedPreferences.getInstance();
    await sharedPrefs.setBool('sos_sent_recently', true);
    await sharedPrefs.setBool('is_alarm_active', false);

    try { await platform.invokeMethod('sleepScreen'); } catch (_) {}

    try {
      _audioPlayer = AudioPlayer();
      await _audioPlayer!.setAudioContext(AudioContext(
         android: AudioContextAndroid(
             isSpeakerphoneOn: false, stayAwake: false, contentType: AndroidContentType.sonification, usageType: AndroidUsageType.media, audioFocus: AndroidAudioFocus.gainTransient
         ),
         iOS: AudioContextIOS(category: AVAudioSessionCategory.playback)
      ));
      await _audioPlayer!.setVolume(1.0);
      await _audioPlayer!.play(AssetSource('sounds/send.mp3'));
    } catch(e) {}

    if (oksigeniaNavigatorKey.currentState != null) {
       oksigeniaNavigatorKey.currentState!.pushReplacement(
          MaterialPageRoute(builder: (context) => const SentScreen())
       );
    }
  }

  /// Reads how the last SOS went from what both isolates leave in prefs:
  /// contacts reached, contacts in total, the retry queue and the beacon. The
  /// sent screen calls it when it opens, which also covers a UI that was not
  /// running when Sylvia sent.
  // The position the last SOS carried, for the sent screen; null without one.
  SmsFix? _sosFix;
  SmsFix? get sosFix => _sosFix;
  List<String> _retryNumbers = const [];
  List<String> get retryNumbers => _retryNumbers;
  DateTime? _retryNextAt;
  DateTime? get retryNextAt => _retryNextAt;

  // The number for where the SOS was sent from (lib/utils/emergency_number.dart):
  // the country's own well inside it, 112 near a border, at sea or without a
  // position.
  String _emergencyNumber = defaultEmergencyNumber;
  String get emergencyNumber => _emergencyNumber;
  static CountryShapes? _countryShapes;

  Future<String> _emergencyNumberFor(SmsFix? fix) async {
    if (fix == null) return defaultEmergencyNumber;
    try {
      _countryShapes ??= CountryShapes.parse(
          (await rootBundle.load('assets/geo/countries.bin')).buffer.asUint8List());
      return emergencyNumberAt(_countryShapes!, fix.lat, fix.lon);
    } catch (_) {
      return defaultEmergencyNumber;
    }
  }

  Future<void> callEmergency() async {
    // ACTION_DIAL: the dialer opens with the number typed, nothing is called
    // without the person, and no permission is needed.
    try { await launchUrl(Uri(scheme: 'tel', path: _emergencyNumber)); } catch (_) {}
  }

  Future<void> refreshSentSummary() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      final int total = p.getInt(PreferencesService.keySosLastTotal) ?? 0;
      final int sent = p.getInt(PreferencesService.keySosLastSent) ?? 0;
      final bool queued = p.getBool(PreferencesService.keySosRetryActive) ?? false;
      final int pending = queued
          ? (p.getStringList(PreferencesService.keySosRetryNumbers) ?? const []).length
          : 0;
      final bool beacon = p.getBool('beacon_active') ?? false;
      final double? lat = p.getDouble(PreferencesService.keySosFixLat);
      final double? lon = p.getDouble(PreferencesService.keySosFixLon);
      final int fixMs = p.getInt(PreferencesService.keySosFixMs) ?? 0;
      final SmsFix? fix = (lat == null || lon == null || fixMs == 0)
          ? null
          : SmsFix(lat: lat, lon: lon,
              accuracyM: p.getDouble(PreferencesService.keySosFixAcc) ?? 0,
              altitudeM: p.getDouble(PreferencesService.keySosFixAlt),
              at: DateTime.fromMillisecondsSinceEpoch(fixMs));
      _sosFix = fix;
      _emergencyNumber = await _emergencyNumberFor(fix);
      // Who is still waiting, and when the next try is, for the sent screen.
      _retryNumbers = queued
          ? List<String>.from(p.getStringList(PreferencesService.keySosRetryNumbers) ?? const [])
          : const [];
      final int nextMs = queued ? (p.getInt(PreferencesService.keySosRetryNext) ?? 0) : 0;
      _retryNextAt = nextMs > 0 ? DateTime.fromMillisecondsSinceEpoch(nextMs) : null;
      if (total != _sentTotal || sent != _sentCount ||
          pending != _retryPendingCount || beacon != _beaconActive) {
        _sentTotal = total;
        _sentCount = sent;
        _retryPendingCount = pending;
        _beaconActive = beacon;
      }
      notifyListeners();
    } catch (_) {}
  }

  // ── The exit plan (step 7, lib/logic/exit_plan.dart) ─────────────────────
  // Sylvia keeps it (the reminder, the alarm at the deadline, the SMS queue);
  // the UI sends it, and "I'm back" and "I'll be late" from the card. Both
  // read it from prefs, so the UI reloads it with the rest of Sylvia's state.
  bool _planActive = false;
  bool get planActive => _planActive;
  DateTime? _planBack;
  DateTime? get planBack => _planBack;
  DateTime? _planDeadline;
  DateTime? get planDeadline => _planDeadline;
  bool _planReminded = false;
  bool get planReminded => _planReminded;
  bool _planSnoozed = false;
  bool get planSnoozed => _planSnoozed;
  List<String> _planRecipients = const [];
  List<String> get planRecipients => _planRecipients;
  List<String> _planReached = const [];
  List<String> get planReached => _planReached;
  List<String> _planQueued = const [];
  List<String> get planQueued => _planQueued;
  String _planQueuedKind = '';
  String get planQueuedKind => _planQueuedKind;
  DateTime? _planRetryNextAt;
  DateTime? get planRetryNextAt => _planRetryNextAt;
  bool _planSending = false;
  bool get planSending => _planSending;

  void _readPlan(SharedPreferences p) {
    DateTime? at(String k) {
      final int ms = p.getInt(k) ?? 0;
      return ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
    }

    _planActive = p.getBool(PreferencesService.keyPlanActive) ?? false;
    _planBack = _planActive ? at(PreferencesService.keyPlanReturnMs) : null;
    _planDeadline = _planActive ? at(PreferencesService.keyPlanDeadlineMs) : null;
    _planReminded = _planActive && (p.getBool(PreferencesService.keyPlanReminded) ?? false);
    _planSnoozed = _planActive && (p.getBool(PreferencesService.keyPlanSnoozed) ?? false);
    _planRecipients = List<String>.from(p.getStringList(PreferencesService.keyPlanRecipients) ?? const []);
    _planReached = List<String>.from(p.getStringList(PreferencesService.keyPlanReached) ?? const []);
    final bool queued = p.getBool(PreferencesService.keyPlanSmsRetryActive) ?? false;
    _planQueued = queued
        ? List<String>.from(p.getStringList(PreferencesService.keyPlanSmsRetryNumbers) ?? const [])
        : const [];
    _planQueuedKind = queued ? (p.getString(PreferencesService.keyPlanSmsRetryKind) ?? '') : '';
    _planRetryNextAt = queued ? at(PreferencesService.keyPlanSmsRetryNext) : null;
  }

  Future<void> refreshPlan() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      _readPlan(p);
      notifyListeners();
    } catch (_) {}
  }

  PlanSmsTexts _planSmsTexts(AppLocalizations l) => PlanSmsTexts(
        start: l.smsPlanStart('{start}', '{back}', '{deadline}', '{number}'),
        route: l.smsPlanRoute('{note}'),
        startPoint: l.smsPlanStartPoint,
        noFix: l.smsPlanNoFix,
        back: l.smsPlanBack,
        late: l.smsPlanLate('{back}', '{deadline}', '{number}'),
      );

  SmsFix _fixOf(Position pos, {bool stale = false}) => SmsFix(
      lat: pos.latitude,
      lon: pos.longitude,
      accuracyM: pos.accuracy,
      altitudeM: pos.altitude,
      at: pos.timestamp,
      stale: stale);

  // The last known position if it is under 10 min old: an older one would
  // point to wherever the person was before driving to the start.
  Future<SmsFix?> _recentKnownFix() async {
    try {
      final Position? last = await Geolocator.getLastKnownPosition();
      if (last != null && DateTime.now().difference(last.timestamp).inMinutes < 10) {
        return _fixOf(last, stale: true);
      }
    } catch (_) {}
    return null;
  }

  // Where the plan starts: a fix taken now if the GPS gives one within 10 s,
  // else a recent known one, else none (the SMS says so).
  Future<SmsFix?> _planFix() async {
    try {
      final Position pos = await Geolocator.getCurrentPosition(
          locationSettings: AndroidSettings(
              accuracy: LocationAccuracy.high,
              forceLocationManager: true,
              timeLimit: const Duration(seconds: 10)));
      return _fixOf(pos);
    } catch (_) {
      return _recentKnownFix();
    }
  }

  /// The plan's SMS as it would leave now, and how many SMS it takes (the
  /// count after gsmSafe, which is what goes out). For the plan screen.
  Future<(String, int)> planPreview({
    required DateTime back,
    required int marginMin,
    required String note,
  }) async {
    final t = await _l10nNow();
    final DateTime now = DateTime.now();
    final SmsFix? fix = await _recentKnownFix();
    final String body = composePlanStartSmsFitting(
        t: _planSmsTexts(t),
        start: now,
        back: back,
        deadline: back.add(Duration(minutes: marginMin)),
        number: await _emergencyNumberFor(fix),
        now: now,
        note: note,
        fix: fix);
    return (body, splitSmsSafely(gsmSafe(body)).length);
  }

  Future<void> _sendPlanTo(
      SharedPreferences p, List<String> numbers, String body, String kind, List<String> reached) async {
    final missed = <String>[];
    for (final n in numbers) {
      if (await _sendSmsChunked(normalizePhoneE164(n), body)) {
        reached.add(n);
      } else {
        missed.add(n);
      }
    }
    if (missed.isEmpty) {
      await PreferencesService.clearPlanSmsQueue(p);
    } else {
      await PreferencesService.queuePlanSms(p, missed, body, kind);
    }
    _logSmsDiag("UI plan '$kind' SMS reached ${reached.length} of ${numbers.length}");
  }

  /// Sends the plan to [recipients] and starts it; returns how many got it.
  /// The plan counts on the phone from now whatever the SMS does: one that
  /// did not leave (no signal at the trailhead) is queued, and Sylvia tries
  /// again every 2 min.
  Future<int> startPlan({
    required DateTime back,
    required int marginMin,
    required String note,
    required List<String> recipients,
  }) async {
    _planSending = true;
    notifyListeners();
    final reached = <String>[];
    try {
      final t = await _l10nNow();
      final DateTime start = DateTime.now();
      final DateTime deadline = back.add(Duration(minutes: marginMin));
      final SmsFix? fix = await _planFix();
      final String number = await _emergencyNumberFor(fix);
      final String body = composePlanStartSmsFitting(
          t: _planSmsTexts(t),
          start: start,
          back: back,
          deadline: deadline,
          number: number,
          now: DateTime.now(),
          note: note,
          fix: fix);
      final p = await SharedPreferences.getInstance();
      await p.setInt(PreferencesService.keyPlanStartMs, start.millisecondsSinceEpoch);
      await p.setInt(PreferencesService.keyPlanReturnMs, back.millisecondsSinceEpoch);
      await p.setInt(PreferencesService.keyPlanDeadlineMs, deadline.millisecondsSinceEpoch);
      await p.setInt(PreferencesService.keyPlanMarginMin, marginMin);
      await p.setString(PreferencesService.keyPlanNote, note.trim());
      await p.setString(PreferencesService.keyPlanNumber, number);
      await p.setStringList(PreferencesService.keyPlanRecipients, recipients);
      await p.setStringList(PreferencesService.keyPlanReached, const []);
      await p.setBool(PreferencesService.keyPlanReminded, false);
      await p.remove(PreferencesService.keyPlanActionRequested);
      await p.setBool(PreferencesService.keyPlanActive, true);
      // Sylvia keeps the plan: running already, or started for it.
      try {
        final service = FlutterBackgroundService();
        if (!await service.isRunning()) await service.startService();
      } catch (_) {}
      await _sendPlanTo(p, recipients, body, 'start', reached);
      await p.setStringList(PreferencesService.keyPlanReached, reached);
      _readPlan(p);
    } catch (e) {
      _logSmsDiag("UI plan: could not start: $e");
    }
    _planSending = false;
    notifyListeners();
    _updateSylviaStatus();
    return reached.length;
  }

  /// "I'm back": the contacts who got the plan are told, and it ends.
  /// Returns how many were told and how many wait for signal (queued).
  Future<(int, int)> planImBack() async {
    int told = 0, waiting = 0;
    try {
      final t = await _l10nNow();
      final p = await SharedPreferences.getInstance();
      await p.reload();
      final List<String> reachedBefore = p.getStringList(PreferencesService.keyPlanReached) ?? [];
      for (final k in PreferencesService.planKeys) {
        await p.remove(k);
      }
      await PreferencesService.clearPlanSmsQueue(p);
      _readPlan(p);
      notifyListeners();
      final told0 = <String>[];
      if (reachedBefore.isNotEmpty) {
        await _sendPlanTo(p, reachedBefore, composePlanBackSms(_planSmsTexts(t)), 'back', told0);
      }
      told = told0.length;
      waiting = reachedBefore.length - told;
      _readPlan(p);
    } catch (_) {}
    notifyListeners();
    _updateSylviaStatus();
    return (told, waiting);
  }

  /// "I'll be late" by [minutes]: both times move, the margin stays, and
  /// every contact of the plan gets the new times.
  Future<void> planLate(int minutes) async {
    try {
      final t = await _l10nNow();
      final p = await SharedPreferences.getInstance();
      await p.reload();
      if (!(p.getBool(PreferencesService.keyPlanActive) ?? false)) return;
      final DateTime back = DateTime.fromMillisecondsSinceEpoch(
          p.getInt(PreferencesService.keyPlanReturnMs) ?? DateTime.now().millisecondsSinceEpoch);
      final (DateTime newBack, DateTime newDeadline) = planLateTimes(
          back: back,
          now: DateTime.now(),
          minutes: minutes,
          marginMin: p.getInt(PreferencesService.keyPlanMarginMin) ?? defaultPlanMarginMin);
      await p.setInt(PreferencesService.keyPlanReturnMs, newBack.millisecondsSinceEpoch);
      await p.setInt(PreferencesService.keyPlanDeadlineMs, newDeadline.millisecondsSinceEpoch);
      await p.setBool(PreferencesService.keyPlanReminded, false);
      await p.setBool(PreferencesService.keyPlanSnoozed, false);
      _readPlan(p);
      notifyListeners();
      final String body = composePlanLateSms(
          t: _planSmsTexts(t),
          back: newBack,
          deadline: newDeadline,
          number: p.getString(PreferencesService.keyPlanNumber) ?? defaultEmergencyNumber);
      final got = <String>[];
      await _sendPlanTo(p, p.getStringList(PreferencesService.keyPlanRecipients) ?? [], body, 'late', got);
      final Set<String> reached = {...(p.getStringList(PreferencesService.keyPlanReached) ?? []), ...got};
      await p.setStringList(PreferencesService.keyPlanReached, reached.toList());
      _readPlan(p);
    } catch (_) {}
    notifyListeners();
    _updateSylviaStatus();
  }

  // An SOS left (not a test): it supersedes the plan (Sylvia does the same
  // for hers, endPlanAfterSos).
  Future<void> _endPlanBySos(SharedPreferences p) async {
    if (!(p.getBool(PreferencesService.keyPlanActive) ?? false)) return;
    for (final k in PreferencesService.planKeys) {
      await p.remove(k);
    }
    await PreferencesService.clearPlanSmsQueue(p);
    _readPlan(p);
  }

  Future<void> refreshConfig() async {
    await Future.delayed(const Duration(milliseconds: 200)); 
    await _loadSettings();
    _updateSylviaStatus();
    _syncConfigWithService();
  }

  // On screen only: the accuracy icon is all it feeds. Sylvia keeps its own
  // positions for the SOS. Every caller may run off screen (an alarm ended from
  // the notification, a profile change), so the check is here, also after the
  // await, in case the app went to the background in between.
  void _startPassiveGPS() async {
    if (!_appResumed) return;
    await _gpsSubscription?.cancel();
    _gpsSubscription = null;
    if (!_appResumed) return;
    final cfg = activityProfileConfigs[PreferencesService().getActivityProfile()]!;
    final LocationSettings locationSettings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: cfg.gpsDistanceFilterMeters,
        forceLocationManager: true,
        intervalDuration: Duration(seconds: cfg.gpsIntervalSeconds)
    );

    try {
      _gpsSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
          .listen((Position? position) {
            if (position != null) {
               _gpsAccuracy = position.accuracy; 
               if (_status == SOSStatus.ready) _setStatus(SOSStatus.locationFixed); 
               notifyListeners();
            }
          }, onError: (_) {
             if (_status == SOSStatus.locationFixed) _setStatus(SOSStatus.ready);
          });
    } catch (e) { debugPrint("Passive GPS Error: $e"); }
  }

  // Repaint request for the G gauge: at most 10 a second, none in the
  // background (the stream itself stops there too); every state change still
  // notifies on its own.
  void _notifyGauge() {
    if (!_appResumed) return;
    final DateTime now = DateTime.now();
    if (now.difference(_lastGaugeNotify).inMilliseconds < 100) return;
    _lastGaugeNotify = now;
    notifyListeners();
  }

  void _startGForceMonitoring() {
    _accelerometerSubscription?.cancel();
    _accelerometerSubscription = null;
    // On screen only, like the GPS above: resuming starts it again.
    if (!_appResumed) return;
    _isWarmingUp = true;
    _visualGForce = 1.0;
    final DateTime streamStart = DateTime.now();
    int samplesSeen = 0;
    // Z-only bias tracker (matches service-side rationale). Pixel 8 has a stuck z axis
    // (~197 m/s²); X and Y on healthy sensors don't need filtering and removing them
    // avoids transient amplification when the phone reorients quickly (e.g. taking off
    // a backpack after sustained walking).
    double zBias = 0.0;
    const double biasAlpha = 0.998; // ~5s time constant at 50Hz
    Future.delayed(const Duration(seconds: 3), () {
      _isWarmingUp = false;
      notifyListeners();
    });
    double lastG = 1.0;

    try {
      _accelerometerSubscription = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen((UserAccelerometerEvent event) {

          if (_ignoreSensors) {
            return;
          }

          _lastSensorPacket = DateTime.now();

          samplesSeen++;
          if (samplesSeen == 1) {
            zBias = event.z;
          } else {
            zBias = biasAlpha * zBias + (1 - biasAlpha) * event.z;
          }
          final double effX = event.x;
          final double effY = event.y;
          final double effZ = event.z - zBias;
          final double userMagnitude = sqrt(effX * effX + effY * effY + effZ * effZ);
          final double instantG = 1.0 + userMagnitude / 9.81;

          final bool sensorWarmup = samplesSeen < 100 ||
              DateTime.now().difference(streamStart).inMilliseconds < 4000;
          if (_isWarmingUp || sensorWarmup) {
            _visualGForce = 1.0;
            _notifyGauge();
            return;
          }

          if (instantG > _visualGForce) {
            _visualGForce = instantG;
          } else {
            _visualGForce = (_visualGForce * 0.90) + (instantG * 0.10);
          }

          _notifyGauge();

          if (_uiCooldown) return;
          if (_status == SOSStatus.sent) return;

          double delta = (instantG - lastG).abs();
          lastG = instantG;

          if (delta > 0.15 || instantG > 1.15 || instantG < 0.85) {
             _lastMovementTime = DateTime.now();
          }

          if (DateTime.now().difference(_lastCancellationTime).inSeconds < 3) {
             return;
          }

          // Impact detection lives in Sylvia (background_service.dart) so every fall
          // goes through Smart Sentinel observation. UI sensor here only powers the
          // visual gauge and tracks _lastMovementTime for inactivity logic.
        }, onError: (e) => debugPrint("Sensor Error: $e"));
    } catch (e) { debugPrint("Error acelerómetro: $e"); }
  }

  Future<void> _checkPermissions() async {
    await [
      Permission.location,
      Permission.sms,
      Permission.notification,
      Permission.activityRecognition,
    ].request();
  }

  void openSettings(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()))
      .then((_) => refreshConfig());
  }
  
  void openPrivacy(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx)!.privacyTitle),
        content: SingleChildScrollView(child: Text(AppLocalizations.of(ctx)!.privacyPolicyContent)),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
    ));
  }

  void openDonation(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text(l10n.donateDialogTitle),
      content: Text(l10n.donateDialogBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.donateClose)),
        ElevatedButton(
          onPressed: () {
            launchURL("https://www.paypal.com/donate/?business=paypal@oksigenia.cc&currency_code=EUR");
            Navigator.pop(ctx);
          }, 
          child: Text(l10n.donateBtn)
        )
      ],
    ));
  }

  void launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void toggleFallDetection(bool value) async {
    if (value && emergencyContact == null) {
      _setStatus(SOSStatus.error, "NO_CONTACT"); 
      _isFallDetectionActive = false;
      notifyListeners();
      _updateSylviaStatus(); 
      return;
    }
    _isFallDetectionActive = value;
    if (value && _errorMessage == "NO_CONTACT") _setStatus(SOSStatus.ready); 
    
    if (value) {
      _uiCooldown = true;
      Future.delayed(const Duration(seconds: 2), () => _uiCooldown = false);

      _isWarmingUp = true;
      _lastSensorPacket = DateTime.now(); 
      _sensorsPermissionOk = true; 
      
      Future.delayed(const Duration(seconds: 3), () {
        _isWarmingUp = false;
        notifyListeners();
      });

      final service = FlutterBackgroundService();
      if (!(await service.isRunning())) service.startService();
    }

    final service = FlutterBackgroundService();
    service.invoke("setMonitoring", {
      "active": value,
      "inactivity_limit": _currentInactivityLimit,
      "inactivity_enabled": _isInactivityMonitorActive,
      "profile": PreferencesService().getActivityProfile().name,
    });
    _syncConfigWithService();

    PreferencesService().saveFallDetectionState(value);
    _updateSylviaStatus(); 
    notifyListeners();
  }

  Future<void> toggleInactivityMonitor(bool value) async {
    if (value && emergencyContact == null) {
      _setStatus(SOSStatus.error, "NO_CONTACT");
      _isInactivityMonitorActive = false;
      notifyListeners();
      _updateSylviaStatus(); 
      return;
    }
    _isInactivityMonitorActive = value;
    if (value && _errorMessage == "NO_CONTACT") _setStatus(SOSStatus.ready); 
    
    final service = FlutterBackgroundService();
    if (value) {
      if (!(await service.isRunning())) service.startService();
    }
    
    PreferencesService().saveInactivityState(value);
    _updateSylviaStatus(); 
    
    service.invoke("setMonitoring", {
      "active": _isFallDetectionActive,
      "inactivity_limit": _currentInactivityLimit,
      "inactivity_enabled": value,
      "profile": PreferencesService().getActivityProfile().name,
    });
    _syncConfigWithService();

    if (value) {
      _isWarmingUp = true;
      _lastSensorPacket = DateTime.now(); 
      _sensorsPermissionOk = true;
      _lastMovementTime = DateTime.now();

      Future.delayed(const Duration(seconds: 3), () {
        _isWarmingUp = false;
        notifyListeners();
      });
      
      _inactivityTimer?.cancel(); 
      _inactivityTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
        if (!_isInactivityMonitorActive) {
           timer.cancel();
           return;
        }
        // Off screen its accelerometer is stopped, so this clock knows nothing:
        // Sylvia's clock decides, and this one resumes from it on return.
        if (!_appResumed) return;
        if (isMonitoringPaused) return;
        // A pause that just ended counts as movement, as in Sylvia. Without it
        // this clock, frozen during the pause, could fire a false inactivity
        // alarm the moment a 1 h pause ends with a 1 h limit.
        if (_pausedUntil != null) {
          _pausedUntil = null;
          _lastMovementTime = DateTime.now();
          return;
        }
        if (_status != SOSStatus.ready && _status != SOSStatus.locationFixed) return;

        if (DateTime.now().difference(_lastMovementTime).inSeconds > _currentInactivityLimit) {
          debugPrint("💤 ALERTA: Inactividad detectada");
          _triggerPreAlert(AlertCause.inactivity);
        }
      });
    } else {
      _inactivityTimer?.cancel();
      // Sylvia clears its backstop when it gets the message. If it is not
      // running, nobody would, and the next Sylvia to start with inactivity
      // back on could take the old mark for a backstop that fired.
      try {
        (await SharedPreferences.getInstance())
            .setInt(PreferencesService.keyInactivityBackstopDue, 0);
      } catch (_) {}
      if (_status == SOSStatus.preAlert && _lastTrigger == AlertCause.inactivity) {
        cancelAlert(); 
      }
    }
    notifyListeners();
  }

  // countdown: seconds left, when the alarm is already counting down in Sylvia
  // and the UI joins it late (_adoptServiceAlarm).
  void _triggerPreAlert(AlertCause cause,
      {bool startedByService = false, int countdown = 30}) async {
    if (_status == SOSStatus.preAlert || _status == SOSStatus.sent) return;

    // State first, before any await: two triggers at once (Sylvia's event and
    // the UI's own timer, or the alarm picked up from prefs) both passed the
    // check above, and the second restarted the countdown under another cause.
    debugPrint("SYLVIA: 🚨 ALARMA ACTIVADA");
    _lastTrigger = cause;
    _status = SOSStatus.preAlert;
    _countdownSeconds = countdown;

    // alarm_start_timestamp es de Sylvia (lo escribe _lanzarAlarma) y de él
    // dependen las dos recuperaciones tras kill de proceso — no se borra aquí.
    // La causa sí se persiste: sin ella, una restauración zombie volvía a
    // 'manual' y la UI enviaba su propio SMS además del de Sylvia.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PreferencesService.keyAlarmCause, cause.name);

    _updateSylviaStatus();
    notifyListeners();

    _gpsSubscription?.pause();

    if (!startedByService) {
      try {
         final service = FlutterBackgroundService();
         // With the cause, so Sylvia's notification does not call a manual
         // SOS or an inactivity alarm "impact detected".
         service.invoke("startAlarm", {"cause": cause.name});
         Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 1);
      } catch (e) { debugPrint("Error servicio: $e"); }
    }

    _preAlertTimer?.cancel();
    _preAlertTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _countdownSeconds--;
      notifyListeners();
      if (_countdownSeconds <= 0) {
        timer.cancel();
        if (_lastTrigger == AlertCause.manual) {
           // En manual la UI es el emisor: abortar el zombie de Sylvia ANTES
           // de adquirir GPS y enviar. Su timer corre en paralelo y llegaba a
           // 0 a la vez → SMS duplicado a cada contacto.
           try { FlutterBackgroundService().invoke("stopAlarm"); } catch (_) {}
           sendSOS();
        } else {
           _onAutoAlertSent();
        }
      }
    });

    try { await platform.invokeMethod('bringToFront'); } catch(_) {}

    await Future.delayed(const Duration(milliseconds: 500));
    await _showAlarmScreen();
  }

  // Puts the alarm screen on top as soon as there is a navigator to push it
  // on. When the alarm itself opens the app (cold start) the first frame can
  // come later than the single 500 ms wait there used to be; the push was then
  // skipped for good and the siren sounded with no screen to cancel it from.
  // Gives up after about 10 s, or as soon as the alarm is no longer pending.
  Future<void> _showAlarmScreen() async {
    for (int attempt = 0; attempt < 50; attempt++) {
      if (_status != SOSStatus.preAlert) return;
      final NavigatorState? navigator = oksigeniaNavigatorKey.currentState;
      if (navigator != null) {
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AlarmScreen()),
          (route) => route.isFirst,
        );
        return;
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  // C2 (extendido a la UI): el envío manual sólo hacía debugPrint → el motivo
  // real de un fallo de SMS quedaba en logcat, invisible en el sentinel.log que
  // revisa el usuario (bug #12: "no vi nada en el log"). Escribe el motivo en el
  // MISMO archivo que Sylvia (mismo path externo), SIN PII: nunca el número del
  // contacto (el usuario puede pegar el log en público); scrubLogLine lo
  // garantiza aunque el texto de una excepción lo traiga. Diagnóstico
  // esporádico → append con flush, con la misma rotación que Sylvia.
  Future<void> _logSmsDiag(String line) async {
    try {
      Directory? dir = await getExternalStorageDirectory();
      dir ??= await getApplicationDocumentsDirectory();
      final ts = DateTime.now().toIso8601String();
      await appendToRotatingLog(
          File('${dir.path}/sentinel.log'), '$ts ${scrubLogLine(line)}');
    } catch (_) {}
  }

  // Every SMS from the UI goes through sendSosSms (lib/utils/sos_sms.dart),
  // like Sylvia's: it says honestly whether the radio took it.
  Future<SosSmsOutcome> _sendSmsOutcomeUi(String to, String message,
      {bool overLimit = false}) {
    return sendSosSms(to, message,
        overLimit: overLimit,
        telephony: _telephony,
        log: (m) => _logSmsDiag("UI $m"));
  }

  /// The SMS that tells a new contact what they will get and what to do
  /// (step 4). Only when the person confirms it after adding the number.
  Future<bool> sendWelcomeSms(String number) async {
    final t = await _l10nNow();
    try {
      return await _sendSmsChunked(normalizePhoneE164(number), t.smsWelcome);
    } catch (_) {
      return false;
    }
  }

  Future<bool> _sendSmsChunked(String to, String message,
          {bool overLimit = false}) async =>
      sosSmsDelivered(await _sendSmsOutcomeUi(to, message, overLimit: overLimit));

  // Contacts the UI's SOS could not reach are handed to Sylvia's retry queue
  // (same prefs keys), and Sylvia is started if it is not running.
  Future<void> _queueSosRetryForService(List<String> numbers) async {
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      await p.setStringList(PreferencesService.keySosRetryNumbers, numbers);
      await p.setInt(PreferencesService.keySosRetryAttempt, 0);
      await p.setInt(PreferencesService.keySosRetryNext, now + 60 * 1000);
      await p.setInt(PreferencesService.keySosRetryUntil, now + 4 * 60 * 60 * 1000);
      await p.setBool(PreferencesService.keySosRetryActive, true);
      _logSmsDiag("UI SOS: ${numbers.length} contact(s) queued for automatic retry");
      final service = FlutterBackgroundService();
      if (!await service.isRunning()) await service.startService();
    } catch (e) {
      _logSmsDiag("UI SOS: could not queue the retry: $e");
    }
  }

  Future<void> _clearSosRetryQueue() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(PreferencesService.keySosRetryActive, false);
      await p.remove(PreferencesService.keySosRetryNumbers);
    } catch (_) {}
  }

  void cancelAlert() => cancelSOS();

  /// [wayOut]: "I'm OK" in an inactivity alarm opens the screen with the way
  /// out (AfterOkScreen), still over the lock screen; it lets the screen sleep
  /// when it closes (afterOkClosed).
  /// [imOk]: "I'm OK" held on the alarm screen. An SOS that could not leave
  /// (no coverage) waits in the retry queue for up to 4 h: the person has just
  /// said they are fine, so it must not reach anyone when coverage comes back
  /// (Pixel, 18-12-2026). Not for the sent screen closing by itself, whose
  /// queue holds the contacts a real SOS has not reached yet.
  void cancelSOS({bool wayOut = false, bool imOk = false}) async {
    debugPrint("LOGIC: 🛑 Cancelado por usuario.");
    if (imOk) {
      try {
        final p = await SharedPreferences.getInstance();
        await p.reload();
        if (p.getBool(PreferencesService.keySosRetryActive) ?? false) {
          await _clearSosRetryQueue();
          _logSmsDiag("UI SOS: «I'm OK» on the alarm screen: retry queue cleared");
        }
      } catch (_) {}
    }
    if (!wayOut) {
      try { await platform.invokeMethod('sleepScreen'); } catch (_) {}
    }
    
    _uiCooldown = true;
    Future.delayed(const Duration(seconds: 10), () => _uiCooldown = false);

    _lastCancellationTime = DateTime.now(); 

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_alarm_active', false);
    await prefs.remove('alarm_start_timestamp');
    await prefs.setBool('sos_sent_recently', false);

    // _stopAllAlerts también cancela _periodicUpdateTimer: sin esto, tras un
    // SOS con seguimiento activo, cancelar seguía enviando "Sigo en ruta"
    // cada N minutos indefinidamente.
    _stopAllAlerts();
    _preAlertTimer = null;
    _awaitingServiceSend = false;
    _serviceSendTimeout?.cancel();
    try {
      final service = FlutterBackgroundService();
      service.invoke("stopAlarm");
      Vibration.cancel(); 
    } catch (e) { debugPrint("Error servicio: $e"); }

    if (_gpsSubscription != null && _gpsSubscription!.isPaused) _gpsSubscription!.resume();
    _lastMovementTime = DateTime.now();
    _setStatus(SOSStatus.ready);
    _countdownSeconds = 30; 
    
    if (_isInactivityMonitorActive) {
      _lastMovementTime = DateTime.now();
    }
    _updateSylviaStatus(); 
    
    final NavigatorState? nav = oksigeniaNavigatorKey.currentState;
    if (nav != null) {
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false
      );
      if (wayOut) nav.push(MaterialPageRoute(builder: (context) => const AfterOkScreen()));
    } else if (wayOut) {
      try { await platform.invokeMethod('sleepScreen'); } catch (_) {}
    }
    
    notifyListeners();
  }

  /// What was chosen after "I'm OK", for the log that "Share log" sends.
  void logAfterOk(String what) => _logSmsDiag("UI AFTER OK: $what");

  /// A screen reader that explores by touch (TalkBack) is on. Not Flutter's
  /// accessibleNavigation, which any service reading the screen turns on.
  Future<bool> touchExplorationEnabled() async {
    try {
      return await platform.invokeMethod<bool>('touchExplorationEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The way out after "I'm OK" has closed: the screen may sleep and the lock
  /// screen come back, unless another alarm is up by now.
  Future<void> afterOkClosed() async {
    if (_status != SOSStatus.ready && _status != SOSStatus.locationFixed) return;
    try { await platform.invokeMethod('sleepScreen'); } catch (_) {}
  }

  /// "Switch to…" after "I'm OK": the new inactivity time from now on, saved
  /// as if chosen in settings. Sylvia restarts its clock with it.
  Future<void> setInactivityLimit(int seconds) async {
    _currentInactivityLimit = seconds;
    await PreferencesService().setInactivityTime(seconds);
    _lastMovementTime = DateTime.now();
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke("setMonitoring", {
        "active": _isFallDetectionActive,
        "inactivity_limit": _currentInactivityLimit,
        "inactivity_enabled": _isInactivityMonitorActive,
        "profile": PreferencesService().getActivityProfile().name,
      });
    }
    _updateSylviaStatus();
    notifyListeners();
  }

  /// "I'm safe" after an SOS (B3-3; Enrique, 29-11-2026: always, when it is
  /// held): the contacts who got the SOS are told it is over and no help is
  /// needed, then the beacon and the retries stop. Not after a test SOS, whose
  /// SMS already said it was no emergency; and a contact still waiting for a
  /// retry never got the SOS, so hears nothing. Returns how many were told.
  Future<int> imSafe() async {
    int told = 0;
    final t = await _l10nNow();
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      final bool test = p.getBool(PreferencesService.keySosEventTest) ?? false;
      final int reached = p.getInt(PreferencesService.keySosLastSent) ?? 0;
      if (!test && reached > 0) {
        final int ms = p.getInt(PreferencesService.keySosEventMs) ?? 0;
        final DateTime eventAt = ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : DateTime.now();
        final bool queued = p.getBool(PreferencesService.keySosRetryActive) ?? false;
        final Set<String> waiting = {
          for (final n in queued ? (p.getStringList(PreferencesService.keySosRetryNumbers) ?? const <String>[]) : const <String>[])
            normalizePhoneE164(n),
        };
        final String body = t.smsAllClear(smsClock(eventAt));
        for (final c in PreferencesService().getContacts()) {
          final String n = normalizePhoneE164(c);
          if (waiting.contains(n)) continue;
          if (await _sendSmsChunked(n, body)) told++;
        }
        _logSmsDiag("UI all clear sent to $told contact(s)");
      }
    } catch (_) {}
    resetSystem();
    final ctx = oksigeniaNavigatorKey.currentContext;
    if (told > 0 && ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(t.welcomeSent)));
    }
    return told;
  }

  // "REINICIAR SISTEMA" de SentScreen lo llama: cierre explícito tras un SOS
  // enviado ("estoy bien"). Apaga el beacon — antes el botón llamaba a
  // cancelAlert(), que NO lo tocaba, así que el beacon seguía enviando avisos
  // de movimiento sin forma de pararlo (bug reportado en campo 2026-06-13).
  void resetSystem() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sos_sent_recently', false);
    await prefs.setBool('is_alarm_active', false);
    await prefs.setBool('beacon_active', false);
    await PreferencesService.clearBeaconPosition(prefs);
    await prefs.remove('alarm_start_timestamp');
    await _clearSosRetryQueue();
    _beaconActive = false;

    _uiCooldown = true;
    Future.delayed(const Duration(seconds: 10), () => _uiCooldown = false);

    _stopAllAlerts();
    _awaitingServiceSend = false;
    _serviceSendTimeout?.cancel();
    try { FlutterBackgroundService().invoke("stopAlarm"); } catch (_) {}
    _setStatus(SOSStatus.ready);
    _countdownSeconds = 30;
    _lastMovementTime = DateTime.now();
    // Reactivar el GPS pasivo: el camino de SOS lo pausó (auto) o lo canceló
    // (manual), y sin esto el indicador de precisión en Home queda congelado
    // tras "REINICIAR SISTEMA". cancelSOS lo hacía; resetSystem debe también.
    _startPassiveGPS();
    _updateSylviaStatus();

    if (oksigeniaNavigatorKey.currentState != null) {
      oksigeniaNavigatorKey.currentState!.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false
      );
    }
    notifyListeners();
  }

  // Para SOLO el Smart Beacon (avisos de movimiento post-SOS), dejando la
  // monitorización activa. Lo llama el banner de Home — el usuario puede no
  // querer apagar toda la app, solo dejar de enviar su posición.
  Future<void> stopBeacon() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('beacon_active', false);
    await PreferencesService.clearBeaconPosition(prefs);
    _beaconActive = false;
    notifyListeners();
  }

  Future<void> stopSystem() async {
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke("stopService");
      await Future.delayed(const Duration(milliseconds: 600));
    }

    final prefs = PreferencesService();
    prefs.saveFallDetectionState(false);
    prefs.saveInactivityState(false);
    prefs.setLiveTrackingEnabled(false);
    // The exit plan goes too (Home asks first and sends "I'm back"): left
    // armed, the watchdog would bring Sylvia back after "stop everything".
    try {
      final raw = await SharedPreferences.getInstance();
      for (final k in PreferencesService.planKeys) {
        await raw.remove(k);
      }
      await PreferencesService.clearPlanSmsQueue(raw);
    } catch (_) {}

    // Parar el sistema para TODO, incluido el beacon: si no se limpia el flag,
    // al reabrir la app el servicio revive y reanuda los avisos de movimiento.
    try {
      final raw = await SharedPreferences.getInstance();
      await raw.setBool('beacon_active', false);
      await PreferencesService.clearBeaconPosition(raw);
    } catch (_) {}
    await _clearSosRetryQueue();
    _beaconActive = false;

    _isFallDetectionActive = false;
    _isInactivityMonitorActive = false;
    _isLiveTrackingActive = false;
    _liveTrackingNextSend = null;
    _setStatus(SOSStatus.ready);

    notifyListeners();
  }

  void _stopAllAlerts() {
    _preAlertTimer?.cancel();
    _periodicUpdateTimer?.cancel();
    try { _audioPlayer?.stop(); _audioPlayer?.dispose(); _audioPlayer = null; } catch(_) {}
    try { Vibration.cancel(); } catch(_) {}
  }

  // Nota del SOS cuando el usuario no ha escrito la suya: el mensaje de ayuda en
  // el idioma de la app.
  // The SMS sentences in the app's language, with "{time}" and "{pct}" left
  // for composeSosSms to fill. Sylvia gets them through _serviceTexts.
  SmsTexts _smsTexts(AppLocalizations l) => SmsTexts(
        causeFall: l.smsCauseFall('{time}'),
        causeInactivity: l.smsCauseInactivity('{time}'),
        causeManual: l.smsCauseManual('{time}'),
        causeLanding: l.smsCauseLanding('{time}'),
        causeOverdue: l.smsCauseOverdue('{time}'),
        oldFix: l.smsOldFix('{time}'),
        noFix: l.smsNoFix,
        whatToDo: l.smsWhatToDo,
        whatToDoNoFix: l.smsWhatToDoNoFix,
        testHeader: l.smsTestHeader,
        batteryLow: l.smsBatteryLow('{pct}'),
        lastPosition: l.smsLastPosition('{time}'),
        noPosition: l.smsNoPosition,
      );

  /// #13: recalcula si el SOS cabe en el límite de SMS de Android (contactos ×
  /// partes del peor SOS posible). Barato, pero se espacia 15 s salvo [force].
  Future<void> refreshSmsBudget({bool force = false}) async {
    if (!force && DateTime.now().difference(_smsBudgetCheckedAt).inSeconds < 15) return;
    _smsBudgetCheckedAt = DateTime.now();
    final prefs = PreferencesService();
    final String custom = prefs.getSosMessage();
    // Only the person's own note: the cause line and what to do replaced the
    // old default "HELP!" note (decision 4).
    final String note = custom;
    _smsBudget = await sosSmsBudget(
        contacts: prefs.getContacts().length, note: note, texts: _smsTexts(await _l10nNow()));
  }

  // ---- "Did you land safely?" (issue #14) ----
  DateTime? _landingAskUntil;
  int _landingWindowS = PreferencesService.defaultLandingWindowS;
  Timer? _landingTick;

  /// The landing question is open (and no alarm has taken over).
  bool get landingAskActive => _landingAskUntil != null && _status != SOSStatus.preAlert;
  int get landingAskSecondsLeft => _landingAskUntil == null
      ? 0
      : max(0, _landingAskUntil!.difference(DateTime.now()).inSeconds);
  int get landingWindowS => _landingWindowS;

  void _startLandingAsk(DateTime until, int windowS) {
    _landingAskUntil = until;
    _landingWindowS = windowS;
    _landingTick?.cancel();
    _landingTick = Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());
    try { platform.invokeMethod('wakeScreen'); } catch (_) {}
    _showLandingScreen();
    notifyListeners();
  }

  void _clearLandingAsk() {
    if (_landingAskUntil == null) return;
    _landingAskUntil = null;
    _landingTick?.cancel();
    _landingTick = null;
    notifyListeners();
  }

  Future<void> _showLandingScreen() async {
    for (int attempt = 0; attempt < 50; attempt++) {
      if (!landingAskActive) return;
      final NavigatorState? navigator = oksigeniaNavigatorKey.currentState;
      if (navigator != null) {
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AlarmScreen()),
          (route) => route.isFirst,
        );
        return;
      }
      await Future.delayed(const Duration(milliseconds: 200));
    }
  }

  /// The alarm screen is in front ([shown]) or the app went to the
  /// background: Sylvia quiets its notification, or makes it loud again.
  void alarmScreenShown([bool shown = true]) {
    try { FlutterBackgroundService().invoke('alarmScreenShown', {'shown': shown}); } catch (_) {}
  }

  /// "I'm OK" on the landing question.
  void landingOk() {
    try { FlutterBackgroundService().invoke('landingAnswer', {'sos': false}); } catch (_) {}
    _clearLandingAsk();
  }

  /// "Get help now" on the landing question: the UI sends the SOS, with the
  /// landing as its cause and the time the pilot came to a stop.
  Future<void> landingHelpNow() async {
    try { FlutterBackgroundService().invoke('landingAnswer', {'sos': true}); } catch (_) {}
    _clearLandingAsk();
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      final int at = p.getInt(PreferencesService.keyLandingAtMs) ?? DateTime.now().millisecondsSinceEpoch;
      await p.setInt(PreferencesService.keySosEventMs, at);
      await p.setBool(PreferencesService.keySosEventTest, false);
    } catch (_) {}
    _lastTrigger = AlertCause.landing;
    // sendSOS takes the cause of an alarm being answered.
    _status = SOSStatus.preAlert;
    await sendSOS();
  }

  /// "Get help now" on the alarm screen: no waiting for the countdown. The UI
  /// sends, as when a manual countdown ends; Sylvia's alarm is stopped first,
  /// and Sylvia drops its own send when the alarm is no longer active, so the
  /// SMS never leaves twice.
  Future<void> sendNow() async {
    _preAlertTimer?.cancel();
    try { FlutterBackgroundService().invoke("stopAlarm"); } catch (_) {}
    await sendSOS();
  }

  Future<void> sendSOS() async {
    final prefs = PreferencesService();
    final List<String> recipients = prefs.getContacts();
    final String customNote = prefs.getSosMessage();

    if (recipients.isEmpty) {
      _setStatus(SOSStatus.error, "NO_CONTACT");
      return;
    }

    // The same SMS Sylvia sends (decision 4). Decided here, before the status
    // changes below: an SOS from the alarm screen keeps the alarm's cause and
    // time, a retry after a failed send keeps the cause of that send, one from
    // the button is a manual SOS, now. Decided after the status had changed,
    // every SOS from the UI went out as manual, and a fallback send of a test
    // alarm lost its test mark.
    final AlertCause cause = _status == SOSStatus.preAlert
        ? _lastTrigger
        : _status == SOSStatus.error ? _sendCause : AlertCause.manual;
    _sendCause = cause;

    _setStatus(SOSStatus.scanning);
    _inactivityTimer?.cancel();
    _gpsSubscription?.cancel();
    // This send goes to every contact: an older pending retry is replaced.
    await _clearSosRetryQueue();
    int batteryLevel = 0;
    try { batteryLevel = await _battery.batteryLevel; } catch (_) {}

    Position? sosPos;
    bool posIsStale = false;
    try {
      // 15 s like Sylvia: 5 s from cold almost always ended in lastKnown.
      final LocationSettings locationSettings = AndroidSettings(
          accuracy: LocationAccuracy.high,
          forceLocationManager: true,
          timeLimit: const Duration(seconds: 15));
      sosPos = await Geolocator.getCurrentPosition(locationSettings: locationSettings);
    } catch (_) {
      try { sosPos = await Geolocator.getLastKnownPosition(); } catch (_) {}
      posIsStale = sosPos != null;
    }
    if (sosPos != null) _setStatus(SOSStatus.locationFixed);

    DateTime eventAt = DateTime.now();
    bool isTest = false;
    if (cause != AlertCause.manual) {
      try {
        final raw = await SharedPreferences.getInstance();
        await raw.reload();
        final int ms = raw.getInt(PreferencesService.keySosEventMs) ?? 0;
        if (ms > 0) eventAt = DateTime.fromMillisecondsSinceEpoch(ms);
        isTest = raw.getBool(PreferencesService.keySosEventTest) ?? false;
      } catch (_) {}
    } else {
      // A manual SOS keeps its time too: "I'm safe" names it in its SMS.
      try {
        final raw = await SharedPreferences.getInstance();
        await raw.setInt(PreferencesService.keySosEventMs, eventAt.millisecondsSinceEpoch);
        await raw.setBool(PreferencesService.keySosEventTest, false);
      } catch (_) {}
    }
    final Position? p = sosPos;
    final String msgBody = composeSosSms(
      t: _smsTexts(await _l10nNow()),
      cause: cause,
      eventAt: eventAt,
      now: DateTime.now(),
      note: customNote,
      fix: p == null
          ? null
          : SmsFix(lat: p.latitude, lon: p.longitude, accuracyM: p.accuracy,
              altitudeM: p.altitude, at: p.timestamp, stale: posIsStale),
      batteryPct: batteryLevel,
      test: isTest,
    );

    // #13: qué contactos caen por encima del límite de SMS de Android (ver
    // _enviarSMSZombie en Sylvia).
    OksigeniaSmsRateLimit? smsLimit;
    int partsPerContact = 1; // mínimo una parte (ver Sylvia)
    try { smsLimit = await OksigeniaSms.rateLimit(); } catch (_) {}
    try { partsPerContact = max(1, await OksigeniaSms.partCount(gsmSafe(msgBody))); } catch (_) {}

    int successCount = 0;
    int burstParts = 0;
    final List<String> pending = [];
    for (String number in recipients) {
      burstParts += partsPerContact;
      final bool overLimit = smsLimit != null && !smsLimit.allows(burstParts);
      final SosSmsOutcome outcome = await _sendSmsOutcomeUi(
          normalizePhoneE164(number), msgBody, overLimit: overLimit);
      if (sosSmsDelivered(outcome)) {
        successCount++;
      } else if (sosSmsRetryable(outcome)) {
        pending.add(number);
      }
    }
    if (pending.isNotEmpty) await _queueSosRetryForService(pending);
    if (successCount < recipients.length) {
      _logSmsDiag("UI SOS: sólo $successCount/${recipients.length} contactos recibieron el SOS");
    }

    if (successCount > 0) {
      try {
        final service = FlutterBackgroundService();
        service.invoke("stopAlarm");
        Vibration.cancel();
      } catch (e) {}

      // How it went, for the sent screen (set before the status changes, so
      // its first frame is already the honest one).
      _sentCount = successCount;
      _sentTotal = recipients.length;
      _retryPendingCount = pending.length;
      _setStatus(SOSStatus.sent);

      final sharedPrefs = await SharedPreferences.getInstance();
      await sharedPrefs.setBool('sos_sent_recently', true);
      await sharedPrefs.setBool('is_alarm_active', false);
      await sharedPrefs.setInt(PreferencesService.keySosLastSent, successCount);
      await sharedPrefs.setInt(PreferencesService.keySosLastTotal, recipients.length);

      // Smart Beacon: arm post-SOS position-update protocol. Sylvia (service)
      // polls these flags in _beaconTick from the inactivity checker loop.
      // Not after a test SOS (decision 3), which also ends the test limit.
      if (isTest) {
        _currentInactivityLimit = 3600;
        await PreferencesService().saveInactivityTime(3600);
      }
      if (sosPos != null) {
        await PreferencesService.saveSosFix(sharedPrefs,
            lat: sosPos.latitude, lon: sosPos.longitude, accuracyM: sosPos.accuracy,
            fixMs: sosPos.timestamp.millisecondsSinceEpoch, altitudeM: sosPos.altitude);
      }
      if (!isTest) await _endPlanBySos(sharedPrefs);
      if (sosPos != null && !isTest) {
        final now = DateTime.now().millisecondsSinceEpoch;
        await sharedPrefs.setBool('beacon_active', true);
        await sharedPrefs.setDouble('beacon_origin_lat', sosPos.latitude);
        await sharedPrefs.setDouble('beacon_origin_lon', sosPos.longitude);
        await sharedPrefs.setInt('beacon_origin_ts', now);
        await sharedPrefs.setDouble('beacon_last_lat', sosPos.latitude);
        await sharedPrefs.setDouble('beacon_last_lon', sosPos.longitude);
        await sharedPrefs.setInt('beacon_last_ts', now);
        await sharedPrefs.setInt('beacon_count', 0);
        // The SOS carried a position, so the beacon has its origin. Left
        // pending by an earlier SOS sent with no GPS, Sylvia took this one
        // for that and texted the same position again as a "follow-up" 48 s
        // after the SOS (Pixel, 29-11).
        await sharedPrefs.setBool('beacon_origin_pending', false);
      } else if (!isTest) {
        // No position at all: as Sylvia does for hers (M5), the beacon starts
        // with its origin pending, and the first fix it gets goes to the
        // contacts. Before, an SOS sent from the screen with no GPS armed no
        // beacon, and the contacts never got a position.
        final now = DateTime.now().millisecondsSinceEpoch;
        await sharedPrefs.setBool('beacon_active', true);
        await sharedPrefs.setBool('beacon_origin_pending', true);
        await sharedPrefs.setInt('beacon_origin_ts', now);
        await sharedPrefs.setInt('beacon_last_ts', now);
        await sharedPrefs.setInt('beacon_count', 0);
      }

      try { await platform.invokeMethod('sleepScreen'); } catch (_) {}

      try {
        _audioPlayer = AudioPlayer();
        await _audioPlayer!.setAudioContext(AudioContext(
           android: AudioContextAndroid(
               isSpeakerphoneOn: false, stayAwake: false, contentType: AndroidContentType.sonification, usageType: AndroidUsageType.media, audioFocus: AndroidAudioFocus.gainTransient
           ),
           iOS: AudioContextIOS(category: AVAudioSessionCategory.playback)
        ));
        await _audioPlayer!.setVolume(1.0); 
        await _audioPlayer!.play(AssetSource('sounds/send.mp3'));
      } catch(e) {}

      // The old periodic "still moving" SMS (update_interval, v3.6-v3.8) is
      // gone: its setting was removed but the pref survived in old installs,
      // so after an SOS it texted the first contact forever, in English.
    } else {
      // Nobody has it yet. With no signal the contacts are queued and Sylvia
      // retries: Home says so (and the counts are right if a retry succeeds).
      _sentCount = 0;
      _sentTotal = recipients.length;
      _retryPendingCount = pending.length;
      _setStatus(SOSStatus.error, "SMS_FAILED");
    }
  }


  void _setStatus(SOSStatus s, [String? e]) { 
      _status = s; 
      if (s == SOSStatus.ready || s == SOSStatus.locationFixed) {
        _errorMessage = '';
      } else if (e != null) {
        _errorMessage = e; 
      }
      notifyListeners(); 
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final sub in _serviceSubscriptions) {
      sub.cancel();
    }
    _serviceSubscriptions.clear();
    _accelerometerSubscription?.cancel();
    _gpsSubscription?.cancel();
    _inactivityTimer?.cancel();
    _periodicUpdateTimer?.cancel();
    _healthCheckTimer?.cancel();
    _preAlertTimer?.cancel();
    _serviceSendTimeout?.cancel();
    _audioPlayer?.dispose();

    super.dispose();
  }

  Future<void> pauseMonitoring(Duration duration) async {
    _pauseFrozenElapsed = DateTime.now().difference(_lastMovementTime).inSeconds;
    _pausedUntil = DateTime.now().add(duration);
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke("setPaused", {"until": _pausedUntil!.millisecondsSinceEpoch});
    }
    _updateSylviaStatus();
    notifyListeners();
  }

  /// Re-send the current monitoring configuration to Sylvia. Called when the
  /// activity profile changes mid-session so the new parameters take effect
  /// without requiring the user to toggle monitoring off/on.
  Future<void> reapplyMonitoringConfig() async {
    final service = FlutterBackgroundService();
    if (!(await service.isRunning())) return;
    service.invoke("setMonitoring", {
      "active": _isFallDetectionActive,
      "inactivity_limit": _currentInactivityLimit,
      "inactivity_enabled": _isInactivityMonitorActive,
      "profile": PreferencesService().getActivityProfile().name,
    });
    // Profile may have changed → restart GPS stream with new interval/filter.
    if (_status == SOSStatus.ready || _status == SOSStatus.locationFixed) {
      _startPassiveGPS();
    }
  }

  Future<void> resumeMonitoring() async {
    _pausedUntil = null;
    _lastMovementTime = DateTime.now();
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke("setPaused", {"until": 0});
      service.invoke("setMonitoring", {
        "active": _isFallDetectionActive,
        "inactivity_limit": _currentInactivityLimit,
        "inactivity_enabled": _isInactivityMonitorActive,
        "profile": PreferencesService().getActivityProfile().name,
      });
    }
    _updateSylviaStatus();
    notifyListeners();
  }

  Future<void> enableLiveTracking(int intervalMinutes, int shutdownMinutes) async {
    final prefs = PreferencesService();
    _isLiveTrackingActive = true;
    _liveTrackingIntervalMinutes = intervalMinutes;
    _liveTrackingNextSend = DateTime.now().add(Duration(minutes: intervalMinutes));
    await prefs.setLiveTrackingEnabled(true);
    await prefs.setLiveTrackingIntervalMinutes(intervalMinutes);
    await prefs.setLiveTrackingShutdownMinutes(shutdownMinutes);

    final service = FlutterBackgroundService();
    if (!(await service.isRunning())) await service.startService();
    service.invoke("setLiveTracking", {
      "active": true,
      "interval_seconds": intervalMinutes * 60,
      "shutdown_seconds": shutdownMinutes * 60,
    });
    notifyListeners();
  }

  Future<void> disableLiveTracking() async {
    _isLiveTrackingActive = false;
    _liveTrackingNextSend = null;
    await PreferencesService().setLiveTrackingEnabled(false);
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke("setLiveTracking", {"active": false});
    }
    notifyListeners();
  }

  Future<void> sendLiveCheckin() async {
    final service = FlutterBackgroundService();
    if (await service.isRunning()) {
      service.invoke("sendLiveCheckin");
    }
  }

  void _updateSylviaStatus() async {
    try {
      final service = FlutterBackgroundService();
      if (await service.isRunning()) {
        bool isActive = _isFallDetectionActive || _isInactivityMonitorActive;
        final t = await _l10nNow();

        String title = "";
        String content = "";
        String statusIcon = "active"; 

        if (_status == SOSStatus.preAlert) {
          statusIcon = "alarm";
          title = "🚨 SOS";
          content = alertTitle(t, _lastTrigger) ?? t.holdToCancel;
        } else if (!isActive && _planActive && _planBack != null && _planDeadline != null) {
          // Nothing watching but the exit plan: the plan is the notification.
          String hm(DateTime d) =>
              '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
          statusIcon = "plan";
          // "Back at 17:45" also once due: the question is in Sylvia's own
          // heads-up, with its actions.
          title = t.planCardBack(hm(_planBack!));
          content = t.planCardIfNot(hm(_planDeadline!));
        } else if (!isActive) {
          // The same three states as the band, in its words (DESIGN.md §4).
          statusIcon = "off";
          title = t.bandUnprotected;
          content = t.bandTurnOn;
        } else if (!protectionEffective) {
          // Fall detection on in a profile without it, inactivity off: the
          // notification must not say "protected" while nothing is watching.
          statusIcon = "off";
          title = t.bandUnprotected;
          content = t.homeAlertProfileNoImpact;
        } else if (emergencyContact == null) {
          statusIcon = "off";
          title = t.bandUnprotected;
          content = t.warnNoContactTitle;
        } else if (isMonitoringPaused) {
          statusIcon = "paused";
          final end = DateTime.now().add(Duration(seconds: pauseRemainingSeconds));
          title = t.bandPaused;
          content = t.bandResumesAt(
              "${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}");
        } else {
          title = t.bandProtected;
          content = activeModesText(t);
        }

        service.invoke("updateNotification", {
          "status": statusIcon,
          "title": title,    
          "content": content 
        });
      }
    } catch (_) {
    }
  }
}