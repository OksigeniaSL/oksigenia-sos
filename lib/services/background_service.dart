import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:another_telephony/telephony.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../logic/activity_profile.dart';
import '../utils/beacon_fix.dart';
import '../utils/phone_utils.dart';
import '../utils/sentinel_log.dart';
import 'package:oksigenia_sms/oksigenia_sms.dart';
import '../utils/geo_links.dart';
import '../utils/inactivity_backstop.dart';
import '../utils/sms_budget.dart';
import '../utils/sms_splitter.dart';
import '../utils/sms_text.dart';
import '../utils/sos_sms.dart';
import 'preferences_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Canal nuevo (no 'my_foreground'): el viejo se creó CON sonido y los canales
// son inmutables; no se puede borrar mientras el foreground service lo usa. Un
// id nuevo nace silencioso (playSound:false) sin pelear con el existente.
const String channelId = 'oksigenia_service';
const String alarmChannelId = 'oksigenia_alarm';
const int notificationId = 888;
const int alarmNotifId = 890;
const int _liveTrackingAlarmId = 891;
const int _liveTrackingShutdownAlarmId = 892;
// Only Sylvia reads and writes it: when the shutdown reminder is due (epoch ms).
const String _liveTrackingShutdownAtKey = 'live_tracking_shutdown_at_ms';

// 🟢 CAMBIO: AudioPlayer ahora es dinámico, no estático
AudioPlayer? _audioPlayer;
final Telephony _telephony = Telephony.instance;
final Battery _battery = Battery();

// File logger for Smart Sentinel events. Writes to external scoped storage so
// we can pull it without run-as (release APKs block run-as):
//   adb pull /sdcard/Android/data/com.oksigenia.oksigenia_sos/files/sentinel.log
// At about 2 MB it rotates to sentinel.log.1 (one older file is kept).
// On first run after upgrading, migrates any pre-existing internal log.
File? _sentinelLogFile;
bool _sentinelLogMigrated = false;

void _logSentinel(String rawLine) {
  // No contact numbers and no exact positions, in the file or in logcat: the
  // log sits in external storage and users paste it into public issues.
  final String line = scrubLogLine(rawLine);
  print(line);
  // El timestamp se captura AQUÍ (no dentro del append encolado) para que la
  // hora refleje el evento y no el momento en que la cola llegó a escribirlo.
  final ts = DateTime.now().toIso8601String();
  // Escrituras serializadas: dos streams de sensores loguean concurrentemente
  // (FREEFALL + Impacto coinciden por diseño) y los appends async sin orden
  // entrelazaban bytes, mutilando justo las líneas que hay que correlacionar.
  _sentinelLogChain = _sentinelLogChain.then((_) => _sentinelLogAppend('$ts $line'));
}

Future<void> _sentinelLogChain = Future.value();

Future<void> _sentinelLogAppend(String line) async {
  try {
    if (_sentinelLogFile == null) {
      Directory? dir = await getExternalStorageDirectory();
      dir ??= await getApplicationDocumentsDirectory();
      _sentinelLogFile = File('${dir.path}/sentinel.log');

      if (!_sentinelLogMigrated) {
        _sentinelLogMigrated = true;
        try {
          final prefs = await SharedPreferences.getInstance();
          if (!(prefs.getBool('sentinel_migrated_v2') ?? false)) {
            final internalDir = await getApplicationDocumentsDirectory();
            final internalLog = File('${internalDir.path}/sentinel.log');
            final bool internalExists = internalLog.existsSync();
            final int internalSize = internalExists ? internalLog.lengthSync() : 0;
            print("SENTINEL MIGRATE: internal=$internalExists size=$internalSize path=${internalLog.path}");
            if (internalExists &&
                internalLog.absolute.path != _sentinelLogFile!.absolute.path) {
              final bytes = internalLog.readAsBytesSync();
              _sentinelLogFile!.writeAsBytesSync(
                bytes,
                mode: FileMode.append,
                flush: true,
              );
              print("SENTINEL MIGRATE: copied $internalSize bytes to ${_sentinelLogFile!.path}");
            }
            await prefs.setBool('sentinel_migrated_v2', true);
          }
        } catch (e) {
          print("SENTINEL MIGRATE err: $e");
        }
      }
    }
    await appendToRotatingLog(_sentinelLogFile!, line);
  } catch (e) {
    print("SENTINEL LOG err: $e");
  }
}

// Variables de Configuración
List<String> _recipients = [];
String _customMessage = "";
// English until the UI sends its own with setConfig; Sylvia saves those and
// restores them in _loadConfigFromDisk, so a start without the UI (boot,
// watchdog) keeps the user's language. Same wording as app_en.arb, and the SMS
// ones in plain GSM-7 (no emojis, no dashes) like the translations.
Map<String, String> _texts = {
  'alertFallDetected': 'IMPACT DETECTED!',
  'alertInactivityDetected': 'INACTIVITY DETECTED!',
  'alertInactivityBody': 'No movement detected. Are you okay?',
  'holdToCancel': 'Hold to cancel',
  'alertSendingIn': 'Sending alert in...',
  'statusSent': 'Alert sent successfully.',
  'statusSendFailed': '⚠️ SOS NOT SENT',
  'statusSendFailedBody': 'No SMS could be sent. Check signal and contacts, then retry.',
  'statusSendRetrying': 'Not every contact has it yet (no signal?). Retrying automatically.',
  'statusReady': 'Oksigenia System Ready.',
  'smsHelpMessage': 'HELP! I need assistance.',
  'smsDyingGasp': 'BATTERY <5%. System shutting down. Loc:',
  'pauseTitle': 'Monitoring paused',
  'pauseNotifResumesIn': 'Resumes in {time}',
  'resumeNow': 'Resume now',
  'smsBeaconHeader': 'OKSIGENIA SOS - follow-up (NOT a new alarm):',
  'smsBeaconDistance': 'from the SOS point.',
  'sentPartialTitle': 'Alert sent to {sent} of {total} contacts',
  'liveTrackingTitle': 'Live Tracking',
  'liveTrackingCardTitle': 'Live Tracking Active',
  'liveTrackingShutdownReminder': 'Shutdown reminder',
  // Routine messages, casual on purpose: these two keep their emojis.
  'smsLiveTrackingHeader': '📍 LIVE TRACKING — Oksigenia SOS',
  'smsLiveCheckinHeader': "✅ I'M OK — Oksigenia SOS",
};

// Smart Beacon: post-SOS position-update SMS protocol.
// Activates when an SOS SMS is sent (auto via _enviarSMSZombie or manual via
// UI sendSOS). Real outdoor rescues take 2–4 hours to arrive; the victim
// may wander, flee, or be carried during that time. If they move >300 m
// from the last reference point, send an update SMS with the new position
// so rescuers always have fresh coordinates. Throttled to one SMS every
// 5 minutes; capped at 20 updates over a 4-hour window. Stops automatically
// after the window or when the user taps "Restart system" on SentScreen.
const double _beaconDistanceM = 300.0;
const int _beaconMinIntervalSeconds = 300;
const int _beaconMaxUpdates = 20;
const int _beaconWindowSeconds = 14400;

// The alarm causes Sylvia knows. Anything else (a missing or older value)
// counts as a fall, the previous default.
String _alarmCause(Object? raw) =>
    (raw == 'inactivity' || raw == 'manual') ? raw as String : 'fall';

// Variables Globales
Timer? _zombieTimer;
DateTime _lastStopTimestamp = DateTime.fromMillisecondsSinceEpoch(0);

Future<void> initializeService() async {
  final service = FlutterBackgroundService();

  // Canal del servicio: defaultImportance para seguir VISIBLE (fuera del grupo
  // de silenciosas en GrapheneOS), pero SIN sonido ni vibración. Una notif de
  // monitoreo persistente no debe sonar; antes "sonaba sólo la 1ª vez" gracias a
  // ONLY_ALERT_ONCE, pero cualquier re-emisión (cada setAsForeground/cambio de
  // estado) volvía a sonar. Quitando el sonido del canal, no suena jamás.
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    channelId,
    'Oksigenia SOS Service',
    description: 'Running in background monitoring sensors',
    importance: Importance.defaultImportance,
    playSound: false,
    enableVibration: false,
  );

  const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
    'oksigenia_alarm',
    'Oksigenia SOS Alarm',
    description: 'Emergency lock-screen alarms',
    importance: Importance.max,
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  if (Platform.isIOS || Platform.isAndroid) {
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    // Limpiar el canal viejo 'my_foreground' (creado con sonido) que queda
    // huérfano al migrar al nuevo canal silencioso.
    await androidPlugin?.deleteNotificationChannel(channelId: 'my_foreground');
    await androidPlugin?.createNotificationChannel(channel);
    await androidPlugin?.createNotificationChannel(alarmChannel);
  }

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      isForegroundMode: true,
      notificationChannelId: channelId,
      foregroundServiceNotificationId: 888,
      initialNotificationTitle: 'Oksigenia SOS',
      initialNotificationContent: 'System Initializing...',
      autoStart: true,
      // autoStartOnBoot OFF: el autostart del plugin es incondicional y revive
      // el servicio en CADA reinicio (con su wakelock) aunque no haya nada que
      // vigilar → batería drenada en vacío. En su lugar, OksigeniaBootReceiver
      // arranca Sylvia tras el boot SOLO si hay monitoreo/beacon/alarma activos.
      autoStartOnBoot: false,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // First log line of every service-isolate spawn. If we see this between an
  // impact and an alarm, Android killed and respawned the service mid-yellow.
  _logSentinel("SYLVIA SERVICE: 🚀 onStart entered (isolate spawn)");

  // B5: cargar la BD de zonas horarias una sola vez por spawn del isolate, no en
  // cada programación de AlarmClock (hasta 1/min en movimiento).
  tz.initializeTimeZones();

  const MethodChannel platform = MethodChannel('com.oksigenia.sos/sms');
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  int _zombieCountdown = 30;
  StreamSubscription? _accSub;
  StreamSubscription? _rawAccSub;

  bool _isMonitoringImpact = false;
  bool _isMonitoringInactivity = false;
  bool _isAlarmActive = false;

  DateTime _lastMovementTime = DateTime.now();
  int _inactivityLimitSeconds = 3600;
  Timer? _inactivityCheckTimer;

  // AlarmClock anti-Doze
  const int _inactivityAlarmNotifId = 889;
  // The last movement the backstop is armed from (see _scheduleInactivityAlarmClock).
  DateTime _lastAlarmReschedule = DateTime.fromMillisecondsSinceEpoch(0);

  // Profile in force (its name), to tell a real change of setMonitoring from a
  // repeat of what Sylvia already has.
  String activeProfileName = '';
  // Completed once _loadConfigFromDisk has run. setMonitoring and setConfig
  // wait for it: the state saved on disk goes first, live changes after. A UI
  // that starts together with Sylvia used to race it, and whichever came last
  // won (texts, flags and the inactivity backstop among them).
  final Completer<void> diskConfigLoaded = Completer<void>();

  // Timed pause
  DateTime _pausedUntil = DateTime.fromMillisecondsSinceEpoch(0);

  // Live Tracking
  bool _isLiveTrackingActive = false;
  int _liveTrackingIntervalSeconds = 1800;
  DateTime _liveTrackingNextSend = DateTime.fromMillisecondsSinceEpoch(0);

  bool _sensorCooldown = false;
  // Smart Sentinel runtime parameters (mutable — driven by activity profile).
  // Defaults match the Trekking baseline; setMonitoring overrides on demand.
  double _yellowThreshold = 6.0;
  double _orangeThreshold = 12.0;
  int _settlingSeconds = 5;
  int _observationSeconds = 60;
  double _cvUpperBound = 1.30;
  bool _impactDetectionEnabled = true;
  double _lastG = 1.0;
  final List<double> _gBuffer = [];
  // Effective sample rate of the userAccelerometer stream. Android negotiates
  // SensorInterval.gameInterval (~50Hz target) but actually delivers anywhere
  // from 50–200Hz. Updated once per second from inside the listener.
  double _measuredHz = 50.0;
  bool _sentinelYellow = false;
  int _yellowCountdown = 60;
  Timer? _yellowTimer;
  Timer? _shieldTimer;

  // A1: liveness de los dos streams de acelerómetro. El watchdog de 5s los
  // resuscribe si dejan de emitir — si un stream muere en silencio, la
  // detección desaparece mientras la notificación sigue diciendo "protegido".
  DateTime _lastRawSample = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastUserSample = DateTime.fromMillisecondsSinceEpoch(0);
  // A2: GPS calentado durante la cuenta atrás de la alarma (30s de warmup) para
  // no pedir un fix en frío con 5s de margen justo cuando sale el SOS.
  StreamSubscription<Position>? _warmGpsSub;
  Position? _warmPos;
  // Breadcrumb (decision 5, 28-11-2026): a position every ~2 min while something
  // is armed, so the SOS has a recent one even when the fall happens where there
  // is no sky. The UI no longer runs a GPS in the background; this replaces it
  // for a fraction of the cost. Only after the phone moved (a still phone is
  // where its last crumb says), and backing off up to 10 min while no fix comes
  // (indoors), so the GPS is not kept on for nothing.
  Position? _crumbPos;
  DateTime _lastCrumbTry = DateTime.fromMillisecondsSinceEpoch(0);
  int _crumbWaitSeconds = 120;
  bool _crumbBusy = false;
  bool _movedSinceCrumb = true;
  // A3: throttle del sondeo GPS del beacon + guard de tick concurrente.
  DateTime _beaconLastProbe = DateTime.fromMillisecondsSinceEpoch(0);
  bool _beaconTickBusy = false;

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('ic_stat_oksigenia');
  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(
    settings: initializationSettings,
    onDidReceiveNotificationResponse: (details) async {
      if (details.actionId == 'resume_monitoring') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('pause_resume_requested', DateTime.now().millisecondsSinceEpoch);
      }
    },
    onDidReceiveBackgroundNotificationResponse: _handleNotificationAction,
  );
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(const AndroidNotificationChannel(
        'oksigenia_alarm',
        'Oksigenia SOS Alarm',
        description: 'Emergency lock-screen alarms',
        importance: Importance.max,
      ));

  // ---------------------------------------------------------------------------
  // 1. GESTIÓN DE AUDIO ROBUSTA (Crear y Destruir)
  // ---------------------------------------------------------------------------
  
  Future<void> _reproducirSonidoAlarma() async {
    try {
      // Matar anterior si existe
      await _audioPlayer?.stop();
      await _audioPlayer?.dispose();
      _audioPlayer = null;

      // Crear nuevo fresco
      _audioPlayer = AudioPlayer();
      
      await _audioPlayer!.setAudioContext(AudioContext(
        android: AudioContextAndroid(
            // false: forcing the speakerphone needs MODIFY_AUDIO_SETTINGS, which
            // the app does not have, and Android refused it on every alarm. An
            // alarm-usage sound already plays on the speaker, also with
            // headphones plugged in.
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.alarm,
            audioFocus: AndroidAudioFocus.gain),
        iOS: AudioContextIOS(category: AVAudioSessionCategory.playback),
      ));
      
      await _audioPlayer!.setVolume(1.0);
      await _audioPlayer!.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer!.play(AssetSource('sounds/alarm.mp3'));
    } catch (e) {
      print("SYLVIA AUDIO ERROR: $e");
    }
  }

  Future<void> _detenerSonido() async {
    final player = _audioPlayer;
    _audioPlayer = null;
    try { await player?.stop(); } catch (_) {}
    try { await player?.dispose(); } catch (_) {}
  }

  Future<void> _reproducirConfirmacion() async {
    final old = _audioPlayer;
    _audioPlayer = null;
    try { await old?.stop(); } catch (_) {}
    try { await old?.dispose(); } catch (_) {}
    try {
      _audioPlayer = AudioPlayer();
      await _audioPlayer!.setVolume(1.0);
      await _audioPlayer!.play(AssetSource('sounds/send.mp3'));
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // 2. FUNCIONES AUXILIARES
  // ---------------------------------------------------------------------------

  void _activarEscudo({int segundos = 3}) {
    _sensorCooldown = true;
    _shieldTimer?.cancel();
    _shieldTimer = Timer(Duration(seconds: segundos), () => _sensorCooldown = false);
  }

  // Inactivity backstop: notification 889, fired by AlarmManager if the phone
  // stays still and Sylvia did not raise the alarm itself (process killed, or
  // frozen). Rules in lib/utils/inactivity_backstop.dart:
  //  - It is armed from the last movement + limit + 90 s, so it can never come
  //    before Sylvia's own alarm, which cancels it. It used to be armed from
  //    the last re-arm + limit: always ahead of Sylvia, by up to a minute.
  //  - Arming and cancelling run one after the other, in the order they were
  //    asked for: a cancel can no longer be overtaken by a re-arm that started
  //    just before it.
  //  - Never while paused: a pause cancels it and its end arms it again.
  // Callers on the alarm path do not wait for it.
  Future<void> backstopQueue = Future.value();

  Future<void> backstopOp(Future<void> Function() op) {
    return backstopQueue = backstopQueue.then((_) async {
      try {
        // A platform call that never answers must not hold the queue for ever.
        await op().timeout(const Duration(seconds: 10));
      } catch (e) {
        _logSentinel("SYLVIA: ❌ inactivity backstop: $e");
      }
    });
  }

  Future<void> _scheduleInactivityAlarmClock() {
    if (!_isMonitoringInactivity || _pausedUntil.isAfter(DateTime.now())) {
      return Future.value();
    }
    // The movement this arming counts from. The sensor listener re-arms when
    // it sees one more than 60 s newer. Set before any await: while a first
    // call was still in flight, every sample started another.
    _lastAlarmReschedule = _lastMovementTime;
    final DateTime due = backstopDue(
        lastMovement: _lastMovementTime,
        limitSeconds: _inactivityLimitSeconds,
        now: DateTime.now());
    // It shows when Sylvia is not there to raise the alarm, so it must not
    // promise a countdown ("hold to cancel"): it asks, and a tap opens the app.
    final String title = "🚨 ${_texts['alertInactivityDetected'] ?? 'INACTIVITY DETECTED!'}";
    final String body = _texts['alertInactivityBody'] ?? 'No movement detected. Are you okay?';
    return backstopOp(() async {
      final prefs = await SharedPreferences.getInstance();
      try {
        await flutterLocalNotificationsPlugin.cancel(id: _inactivityAlarmNotifId);
        // inexactAllowWhileIdle (no alarmClock): así el plugin NO llama a
        // canScheduleExactAlarms() ni necesita permiso de alarma exacta. El
        // sistema puede retrasarla unos minutos en Doze, nunca adelantarla.
        await flutterLocalNotificationsPlugin.zonedSchedule(
          id: _inactivityAlarmNotifId,
          title: title,
          body: body,
          scheduledDate: tz.TZDateTime.from(due, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              alarmChannelId, 'Oksigenia SOS Alarm',
              icon: 'ic_stat_oksigenia',
              importance: Importance.max,
              priority: Priority.max,
              fullScreenIntent: true,
              color: Color(0xFFFF0000),
              playSound: false,
              enableVibration: false,
              category: AndroidNotificationCategory.alarm,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
        await prefs.setInt(PreferencesService.keyInactivityBackstopDue, due.millisecondsSinceEpoch);
      } catch (e) {
        // Not armed: the pref must not keep an older due time that a later
        // start of Sylvia would take for a backstop that fired.
        await prefs.setInt(PreferencesService.keyInactivityBackstopDue, 0);
        rethrow;
      }
    });
  }

  Future<void> _cancelInactivityAlarmClock() {
    return backstopOp(() async {
      await flutterLocalNotificationsPlugin.cancel(id: _inactivityAlarmNotifId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(PreferencesService.keyInactivityBackstopDue, 0);
    });
  }

  // Notifications 891 and 892 belong to live tracking, a routine feature: they
  // go on the service channel (no sound, no vibration, default importance).
  // They used to name the alarm channel, which is max importance with sound,
  // and a notification's own importance cannot lower its channel's: every
  // tracking interval would have rung like an alarm.
  Future<void> _scheduleLiveTrackingAlarm() async {
    try {
      final scheduledDate = tz.TZDateTime.now(tz.UTC).add(Duration(seconds: _liveTrackingIntervalSeconds));
      _liveTrackingNextSend = scheduledDate;
      await flutterLocalNotificationsPlugin.cancel(id: _liveTrackingAlarmId);
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: _liveTrackingAlarmId,
        title: "📍 ${_texts['liveTrackingCardTitle'] ?? 'Live Tracking Active'}",
        body: null,
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId, 'Oksigenia SOS - Active Monitor',
            icon: 'ic_stat_oksigenia',
            importance: Importance.low,
            priority: Priority.low,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('live_tracking_next_send', scheduledDate.millisecondsSinceEpoch);
      print("SYLVIA: 📍 Live Tracking alarm scheduled in ${_liveTrackingIntervalSeconds}s");
    } catch (e) {
      _logSentinel("SYLVIA: ❌ Live Tracking alarm error: $e");
    }
  }

  Future<void> _cancelLiveTrackingAlarm() async {
    try {
      await flutterLocalNotificationsPlugin.cancel(id: _liveTrackingAlarmId);
      await flutterLocalNotificationsPlugin.cancel(id: _liveTrackingShutdownAlarmId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('live_tracking_next_send', 0);
      await prefs.setInt(_liveTrackingShutdownAtKey, 0);
    } catch (_) {}
  }

  // The reminder to switch live tracking off, at [dueMs] (epoch ms). Its time
  // is kept in prefs so a Sylvia that starts after a reboot arms it again:
  // AlarmManager forgets its alarms when the phone restarts.
  Future<void> scheduleShutdownReminderAt(int dueMs) async {
    try {
      final scheduledDate = tz.TZDateTime.fromMillisecondsSinceEpoch(tz.UTC, dueMs);
      await flutterLocalNotificationsPlugin.cancel(id: _liveTrackingShutdownAlarmId);
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: _liveTrackingShutdownAlarmId,
        title: "⏰ ${_texts['liveTrackingTitle'] ?? 'Live Tracking'}",
        body: _texts['liveTrackingShutdownReminder'] ?? 'Shutdown reminder',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId, 'Oksigenia SOS - Active Monitor',
            icon: 'ic_stat_oksigenia',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            playSound: false,
            enableVibration: false,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_liveTrackingShutdownAtKey, dueMs);
      print("SYLVIA: ⏰ Shutdown reminder scheduled");
    } catch (e) {
      _logSentinel("SYLVIA: ❌ Shutdown reminder error: $e");
    }
  }

  Future<void> _scheduleShutdownReminder(int afterSeconds) => scheduleShutdownReminderAt(
      DateTime.now().millisecondsSinceEpoch + afterSeconds * 1000);

  // Every SMS goes through sendSosSms (lib/utils/sos_sms.dart): it says how
  // the send really ended. Before, a send without coverage fell back to pieces
  // sent with no acknowledgement and counted as sent: «SOS sent» with nothing
  // on the air. Sequential on purpose: the plugin's status receiver is per send,
  // but parallel sends would race for Android's SMS limit.
  Future<SosSmsOutcome> _sendSmsOutcome(String to, String message,
      {bool overLimit = false}) {
    return sendSosSms(to, message,
        overLimit: overLimit,
        telephony: _telephony,
        log: (m) => _logSentinel("SYLVIA $m"));
  }

  Future<bool> _sendSmsTracked(String to, String message,
          {bool overLimit = false}) async =>
      sosSmsDelivered(await _sendSmsOutcome(to, message, overLimit: overLimit));

  // Title of the "sent" notification: it only says "sent" when every contact
  // has the SOS; otherwise it says how many do.
  String sentTitle(int reached, int total) => reached >= total
      ? (_texts['statusSent'] ?? 'Alert sent successfully.')
      : (_texts['sentPartialTitle'] ?? 'Alert sent to {sent} of {total} contacts')
          .replaceAll('{sent}', '$reached')
          .replaceAll('{total}', '$total');

  Future<void> _sendLiveTrackingSMS({bool isCheckin = false}) async {
    if (_recipients.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      _recipients = prefs.getStringList(PreferencesService.keyContacts) ?? [];
      if (_recipients.isEmpty) {
        print("SYLVIA: ❌ Live Tracking sin contactos. Reprogramando siguiente intento.");
        if (_isLiveTrackingActive && !isCheckin) await _scheduleLiveTrackingAlarm();
        return;
      }
    }

    String target = normalizePhoneE164(_recipients.first);
    int batteryLevel = 0;
    try { batteryLevel = await _battery.batteryLevel; } catch (_) {}

    // In the app's language: they were fixed English in all eleven.
    final String header = isCheckin
        ? (_texts['smsLiveCheckinHeader'] ?? "✅ I'M OK — Oksigenia SOS")
        : (_texts['smsLiveTrackingHeader'] ?? "📍 LIVE TRACKING — Oksigenia SOS");

    String msgBody = header;
    if (_customMessage.isNotEmpty && !isCheckin) {
      msgBody += "\n$_customMessage";
    }

    try {
      Position? pos;
      bool posIsStale = false;
      try {
        pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 8)));
      } catch (_) {
        pos = await Geolocator.getLastKnownPosition();
        posIsStale = pos != null;
      }
      if (pos != null) {
        // A last-known position says how old it is, as in the SOS: sent as
        // "live" it could be hours old.
        final int fixAgeSec = DateTime.now().difference(pos.timestamp).inSeconds;
        msgBody += "\n${geoLinks(pos.latitude, pos.longitude)}";
        msgBody += "\n\n🔋Bat: $batteryLevel%$smsFieldSeparator📡Alt: ${pos.altitude.toStringAsFixed(0)}m$smsFieldSeparator🎯${smsFixQuality(pos.accuracy, fixAgeSec, stale: posIsStale)}";
      } else {
        msgBody += "\n(No GPS)\n\n🔋Bat: $batteryLevel%";
      }
    } catch (_) {
      msgBody += "\n(GPS Error)\n\n🔋Bat: $batteryLevel%";
    }

    await _sendSmsTracked(target, msgBody);

    service.invoke("onLiveTrackingSent");

    if (_isLiveTrackingActive && !isCheckin) {
      await _scheduleLiveTrackingAlarm();
    }
  }

  // The plain status notification of an armed Sylvia. When the UI is alive it
  // repaints it with more detail right after (updateNotification); when it is
  // not, this is what replaces a pause or an alarm that ended.
  void showReadyNotification() {
    try {
      flutterLocalNotificationsPlugin.show(
          id: notificationId,
          title: "Oksigenia SOS",
          body: _texts['statusReady'],
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                  channelId, 'Oksigenia SOS - Active Monitor',
                  icon: 'ic_stat_oksigenia',
                  ongoing: true,
                  importance: Importance.low,
                  priority: Priority.low,
                  onlyAlertOnce: true,
                  playSound: false,
                  enableVibration: false)));
    } catch (_) {}
  }

  void _updatePausedNotification() {
    final remaining = _pausedUntil.difference(DateTime.now());
    final totalMin = remaining.inMinutes;
    final secs = remaining.inSeconds % 60;
    final timeStr = totalMin > 0 ? "${totalMin}m ${secs.toString().padLeft(2, '0')}s" : "${remaining.inSeconds}s";
    final pauseLabel = _texts['pauseTitle'] ?? 'Monitoring paused';
    final resumesIn = (_texts['pauseNotifResumesIn'] ?? 'Resumes in {time}')
        .replaceAll('{time}', timeStr);
    final resumeNowLabel = _texts['resumeNow'] ?? 'Resume now';
    flutterLocalNotificationsPlugin.show(
      id: notificationId,
      title: "⏸ Oksigenia SOS — $pauseLabel",
      body: resumesIn,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId, 'Oksigenia SOS',
          icon: 'ic_stat_oksigenia',
          ongoing: true,
          importance: Importance.low,
          priority: Priority.low,
          onlyAlertOnce: true,
          playSound: false,
          enableVibration: false,
          actions: [
            AndroidNotificationAction(
              'resume_monitoring',
              resumeNowLabel,
              showsUserInterface: false,
              cancelNotification: false,
            ),
          ],
        ),
      ),
    );
  }

  // ÚNICA fuente de verdad de si Sylvia tiene algún motivo para seguir viva.
  // El foreground service mantiene un wakelock permanente del plugin mientras
  // exista; si no hay nada activo, ese wakelock drena la batería sin dar
  // protección a cambio. En montaña (sin WiFi → módem activo; con movimiento →
  // sin Doze profundo que enmascare el wakelock) eso son horas de batería
  // perdidas, y sin batería no hay SOS. Conservador a propósito: ante la duda,
  // seguir viva (un falso "parar" tiraría la protección a mitad de rescate).
  Future<bool> _shouldStayAlive() async {
    if (_isMonitoringImpact || _isMonitoringInactivity ||
        _isLiveTrackingActive || _isAlarmActive) {
      return true;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (prefs.getBool('beacon_active') ?? false) return true;
      if (prefs.getBool(PreferencesService.keySosRetryActive) ?? false) return true;
    } catch (_) {
      return true; // si no se pueden leer prefs, pecar de seguir viva
    }
    return false;
  }

  // SOS retry queue. Contacts the SOS could not reach (no coverage, radio
  // error) are kept in prefs and retried by _sosRetryTick from the 5 s checker,
  // with a fresh position each time. In prefs so a respawn or a reboot keeps it
  // (OksigeniaBootReceiver starts the service for it) and the UI can clear it.
  // Spaced out: every try, even a failed one, counts against Android's per-app
  // SMS limit.
  const List<int> sosRetryDelaysSec = [60, 120, 300, 600];
  const int sosRetryWindowMs = 4 * 60 * 60 * 1000; // same window as the beacon
  bool sosRetryBusy = false;

  Future<void> _queueSosRetry(List<String> numbers) async {
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      await p.setStringList(PreferencesService.keySosRetryNumbers, numbers);
      await p.setInt(PreferencesService.keySosRetryAttempt, 0);
      await p.setInt(PreferencesService.keySosRetryNext, now + sosRetryDelaysSec.first * 1000);
      await p.setInt(PreferencesService.keySosRetryUntil, now + sosRetryWindowMs);
      await p.setBool(PreferencesService.keySosRetryActive, true);
      _logSentinel("SYLVIA SMS: 🔁 SOS pending for ${numbers.length} contact(s), first retry in ${sosRetryDelaysSec.first}s");
    } catch (e) {
      _logSentinel("SYLVIA SMS: ❌ could not queue the SOS retry: $e");
    }
  }

  Future<void> _clearSosRetry(String reason) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!(p.getBool(PreferencesService.keySosRetryActive) ?? false)) return;
      await p.setBool(PreferencesService.keySosRetryActive, false);
      await p.remove(PreferencesService.keySosRetryNumbers);
      _logSentinel("SYLVIA SMS: 🔁 SOS retry queue cleared ($reason)");
    } catch (_) {}
  }

  // Detiene el foreground service (liberando el wakelock permanente del plugin)
  // si no queda ningún motivo para seguir vivo. Devuelve true si detuvo.
  Future<bool> _stopIfIdle(String reason) async {
    if (await _shouldStayAlive()) return false;
    _logSentinel("SYLVIA SERVICE: 🌙 Nada activo ($reason) → deteniendo servicio y liberando wakelock");
    _accSub?.cancel(); _accSub = null;
    _rawAccSub?.cancel(); _rawAccSub = null;
    _inactivityCheckTimer?.cancel();
    _zombieTimer?.cancel();
    _yellowTimer?.cancel();
    _shieldTimer?.cancel();
    await _cancelInactivityAlarmClock();
    await _cancelLiveTrackingAlarm();
    try { await flutterLocalNotificationsPlugin.cancelAll(); } catch (_) {}
    // El wakelock del plugin (estático, PARTIAL_WAKE_LOCK) solo se libera cuando
    // el PROCESO muere: el plugin hace acquire() pero nunca release(). Por eso
    // hay que detener el servicio de verdad (stopSelf → isManuallyStopped, sin
    // watchdog que lo reviva), igual que el handler de "cerrar". Con la UI en
    // primer plano el proceso no muere aún (la UI lo sostiene); el wakelock se
    // suelta en cuanto la app pasa a segundo plano / se cierra. NO usar
    // setAsBackgroundService: dejaba config.isForeground=false persistido y al
    // rearrancar tras boot el servicio no llamaba startForeground → crash; y la
    // re-promoción que lo arreglaba reemitía la notif del plugin (hojita + sonido).
    service.stopSelf();
    return true;
  }

  Future<void> _activateBeacon(Position originPos) async {
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      await p.setBool('beacon_active', true);
      await p.setDouble('beacon_origin_lat', originPos.latitude);
      await p.setDouble('beacon_origin_lon', originPos.longitude);
      await p.setInt('beacon_origin_ts', now);
      await p.setDouble('beacon_last_lat', originPos.latitude);
      await p.setDouble('beacon_last_lon', originPos.longitude);
      await p.setInt('beacon_last_ts', now);
      await p.setInt('beacon_count', 0);
      await p.setBool('beacon_origin_pending', false);
      _logSentinel("SYLVIA SERVICE: 📍 Beacon activated at ${logPosition(originPos.latitude, originPos.longitude)}");
    } catch (e) {
      print("SYLVIA: Beacon activate error: $e");
    }
  }

  // M5: beacon armado sin fix de origen. Usa la hora de activación como origin_ts
  // (para que la ventana de 4h cuente desde el SOS) pero sin coordenadas: el
  // primer fix que consiga _beaconTick será el origen y se enviará de inmediato.
  Future<void> _activateBeaconPendingOrigin() async {
    try {
      final p = await SharedPreferences.getInstance();
      final now = DateTime.now().millisecondsSinceEpoch;
      await p.setBool('beacon_active', true);
      await p.setBool('beacon_origin_pending', true);
      await p.setInt('beacon_origin_ts', now);
      await p.setInt('beacon_last_ts', now);
      await p.setInt('beacon_count', 0);
      _beaconLastProbe = DateTime.fromMillisecondsSinceEpoch(0);
      _logSentinel("SYLVIA SERVICE: 📍 Beacon armed (origin pending — SOS sent without GPS)");
    } catch (e) {
      print("SYLVIA: Beacon pending-origin activate error: $e");
    }
  }

  // A2: arranca un stream de GPS al empezar la alarma para tener un fix caliente
  // cuando venza la cuenta atrás. Antes: 60s de amarillo + 30s de cuenta atrás
  // sin pedir GPS y, al final, un getCurrentPosition en frío con 5s → timeout →
  // lastKnown de horas. Ahora la cuenta atrás ES la ventana de calentamiento.
  void _startGpsWarmup() {
    _warmGpsSub?.cancel();
    _warmPos = null;
    try {
      _warmGpsSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, distanceFilter: 0),
      ).listen((p) => _warmPos = p, onError: (_) {});
    } catch (_) {}
  }

  void _stopGpsWarmup() {
    _warmGpsSub?.cancel();
    _warmGpsSub = null;
  }

  Future<void> _maybeTakeCrumb() async {
    if (_crumbBusy || !_movedSinceCrumb || _warmGpsSub != null) return;
    final DateTime now = DateTime.now();
    if (now.difference(_lastCrumbTry).inSeconds < _crumbWaitSeconds) return;
    _crumbBusy = true;
    _lastCrumbTry = now;
    // Movement during this fix counts for the next one.
    _movedSinceCrumb = false;
    try {
      _crumbPos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 30)));
      _crumbWaitSeconds = 120;
    } catch (_) {
      _movedSinceCrumb = true;
      _crumbWaitSeconds = (_crumbWaitSeconds * 2).clamp(120, 600);
    } finally {
      _crumbBusy = false;
    }
  }

  // The SOS text with the best position available now. Shared by the first
  // send and by every retry, so a retry carries a fresh fix, not the old one.
  Future<(String, Position?)> _composeSosBody() async {
    // Nota (personalizada o de ayuda): se compone aquí pero se coloca DESPUÉS
    // del enlace de Maps, para que las coordenadas viajen en el primer SMS.
    final String note = _customMessage.isNotEmpty
        ? _customMessage
        : (_texts['smsHelpMessage'] ?? 'HELP! SOS!');

    // #12: sin emojis en el cuerpo del SMS — fuerzan UCS-2 (67 chars/SMS) y
    // multiplican las piezas; en texto plano el SMS es GSM (152). Ver sms_splitter.
    // Mismo formato que worstCaseSosBody (sms_budget.dart): si cambia, cambiar ambos.
    String msgBody = sosSmsHeader;

    int batteryLevel = 0;
    try {
      batteryLevel = await _battery.batteryLevel;
    } catch (_) {}

    Position? sosPos;
    bool posIsStale = false;
    try {
      // A2: primero el fix caliente del warmup si es reciente; si no, pedir uno
      // nuevo con margen amplio (15s, no 5 en frío); y como último recurso el
      // lastKnown, etiquetando su antigüedad más abajo.
      if (_warmPos != null &&
          DateTime.now().difference(_warmPos!.timestamp).inSeconds < 40) {
        sosPos = _warmPos;
      } else {
        try {
          sosPos = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                  accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)));
        } catch (_) {
          Position? last;
          try { last = await Geolocator.getLastKnownPosition(); } catch (_) {}
          // The breadcrumb is ours and GPS-grade: it wins unless the system
          // holds a newer position. Either way the SMS says how old it is.
          final Position? crumb = _crumbPos;
          sosPos = (crumb != null &&
                  (last == null || crumb.timestamp.isAfter(last.timestamp)))
              ? crumb
              : last;
          posIsStale = sosPos != null;
        }
      }
      if (sosPos != null) {
        final int fixAgeSec = DateTime.now().difference(sosPos.timestamp).inSeconds;
        // La nota del usuario justo bajo la cabecera (se lee primero); después
        // el bloque de ubicación (geo: + Google + OSM) y la línea técnica. Un
        // fix de hace minutos presentado como "posición actual" es peligroso en
        // un rescate: si viene del lastKnown o es viejo, la línea dice de
        // cuándo es.
        msgBody += "\n$note";
        msgBody += "\n${geoLinks(sosPos.latitude, sosPos.longitude)}";
        msgBody += "\n${sosTechLine(batteryPct: batteryLevel, altitudeM: sosPos.altitude, accuracyM: sosPos.accuracy, fixAgeSeconds: fixAgeSec, stale: posIsStale)}";
      } else {
        msgBody += "\n$note";
        msgBody += "\n(GPS Error/Timeout)";
        msgBody += "\nBat: $batteryLevel% (No Loc)";
      }
    } catch (e) {
      print("SYLVIA ERROR: GPS Falló ($e). Enviando sin loc.");
      msgBody += "\n$note";
      msgBody += "\n(GPS Error/Timeout)";
      msgBody += "\nBat: $batteryLevel% (No Loc)";
    }

    return (msgBody, sosPos);
  }

  // Devuelve cuántos SMS salieron de verdad; 0 = el SOS NO se envió y el
  // llamante debe avisar de fallo en vez de fingir éxito.
  Future<int> _enviarSMSZombie() async {
    print("SYLVIA SERVICE: 🧟 TIEMPO AGOTADO. Ejecutando protocolo...");

    if (_recipients.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      _recipients = prefs.getStringList(PreferencesService.keyContacts) ?? [];
      if (_recipients.isEmpty) {
         _logSentinel("SYLVIA FATAL: No hay contactos configurados.");
         return 0;
      }
    }

    final (String msgBody, Position? sosPos) = await _composeSosBody();

    // M3: la adquisición de GPS puede tardar hasta 15s; si el usuario canceló la
    // alarma en esa ventana (hold-to-cancel apurando el último segundo), NO
    // enviar. Devolver -1 para que el llamante distinga "cancelado" de "0 SMS".
    if (!_isAlarmActive) {
      _logSentinel("SYLVIA SERVICE: 🛑 Alarma cancelada durante la adquisición de GPS. Envío abortado.");
      _stopGpsWarmup();
      return -1;
    }

    // #13: Android cuenta cada parte de cada SMS contra su límite por app; las
    // que lo pasan esperan tras un diálogo de confirmación sin timeout. Se
    // calcula aquí qué contactos caen por encima para no darlos por enviados.
    // Todo SMS tiene al menos una parte: con «Confirmar siempre» (límite 0) un
    // recuento fallido no puede dejar pasar el envío como si cupiera.
    OksigeniaSmsRateLimit? smsLimit;
    int partsPerContact = 1;
    try { smsLimit = await OksigeniaSms.rateLimit(); } catch (_) {}
    try { partsPerContact = max(1, await OksigeniaSms.partCount(gsmSafe(msgBody))); } catch (_) {}
    _logSentinel("SYLVIA SMS: $smsLimit · $partsPerContact partes × ${_recipients.length} contactos");

    // A new SOS goes to every contact: an older pending retry is replaced.
    await _clearSosRetry('new SOS');
    int sentCount = 0;
    int burstParts = 0;
    final List<String> pending = [];
    for (String number in _recipients) {
      final target = normalizePhoneE164(number);
      burstParts += partsPerContact;
      final bool overLimit = smsLimit != null && !smsLimit.allows(burstParts);
      final SosSmsOutcome outcome =
          await _sendSmsOutcome(target, msgBody, overLimit: overLimit);
      if (sosSmsDelivered(outcome)) {
        sentCount++;
      } else if (sosSmsRetryable(outcome)) {
        pending.add(number);
      }
    }
    if (pending.isNotEmpty) await _queueSosRetry(pending);

    if (sentCount > 0) {
      if (sosPos != null) {
        await _activateBeacon(sosPos);
      } else {
        // M5: el SOS salió sin fix (montaña, GPS frío). Armar el beacon con
        // origen pendiente: en cuanto _beaconTick consiga un fix, lo fija como
        // origen y lo manda — es cuando más vale saber dónde está la víctima.
        await _activateBeaconPendingOrigin();
      }
    }

    _stopGpsWarmup();
    if (sentCount > 0) await _reproducirConfirmacion();
    return sentCount;
  }

  // Retries the queued SOS (see _queueSosRetry) when its time comes: fresh
  // position, only the contacts not reached yet, within Android's SMS limit.
  Future<void> _sosRetryTick() async {
    if (sosRetryBusy || _isAlarmActive) return;
    sosRetryBusy = true;
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      if (!(p.getBool(PreferencesService.keySosRetryActive) ?? false)) return;
      final List<String> numbers =
          p.getStringList(PreferencesService.keySosRetryNumbers) ?? [];
      if (numbers.isEmpty) {
        await _clearSosRetry('nothing left');
        return;
      }
      if (DateTime.now().millisecondsSinceEpoch >
          (p.getInt(PreferencesService.keySosRetryUntil) ?? 0)) {
        _logSentinel("SYLVIA SMS: ⌛ SOS retry window over, ${numbers.length} contact(s) never reached");
        await _clearSosRetry('window over');
        flutterLocalNotificationsPlugin.show(
          id: notificationId,
          title: _texts['statusSendFailed'],
          body: _texts['statusSendFailedBody'],
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(channelId, 'Oksigenia SOS',
                  icon: 'ic_stat_oksigenia',
                  ongoing: true,
                  importance: Importance.max,
                  priority: Priority.max)),
        );
        return;
      }
      if (DateTime.now().millisecondsSinceEpoch <
          (p.getInt(PreferencesService.keySosRetryNext) ?? 0)) {
        return;
      }

      final int attempt = (p.getInt(PreferencesService.keySosRetryAttempt) ?? 0) + 1;
      _logSentinel("SYLVIA SMS: 🔁 SOS retry #$attempt to ${numbers.length} contact(s)");
      final (String body, Position? pos) = await _composeSosBody();
      // A new alarm started meanwhile: it sends to every contact itself.
      if (_isAlarmActive) return;

      OksigeniaSmsRateLimit? smsLimit;
      int parts = 1;
      try { smsLimit = await OksigeniaSms.rateLimit(); } catch (_) {}
      try { parts = max(1, await OksigeniaSms.partCount(gsmSafe(body))); } catch (_) {}
      final List<String> still = [];
      int delivered = 0;
      int burst = 0;
      for (final n in numbers) {
        burst += parts;
        // Past the limit the SMS would wait behind a system dialog: keep the
        // contact for a later round, when the limit window has moved on.
        if (smsLimit != null && !smsLimit.allows(burst)) {
          still.add(n);
          continue;
        }
        if (sosSmsDelivered(await _sendSmsOutcome(normalizePhoneE164(n), body))) {
          delivered++;
        } else {
          still.add(n);
        }
      }

      // The UI may have cleared the queue meanwhile («Restart system»).
      await p.reload();
      final bool stillQueued = p.getBool(PreferencesService.keySosRetryActive) ?? false;
      if (still.isEmpty || !stillQueued) {
        await _clearSosRetry(still.isEmpty ? 'every contact reached' : 'cleared during the retry');
      } else {
        final int delay = sosRetryDelaysSec[min(attempt, sosRetryDelaysSec.length - 1)];
        await p.setStringList(PreferencesService.keySosRetryNumbers, still);
        await p.setInt(PreferencesService.keySosRetryAttempt, attempt);
        await p.setInt(PreferencesService.keySosRetryNext,
            DateTime.now().millisecondsSinceEpoch + delay * 1000);
        _logSentinel("SYLVIA SMS: 🔁 ${still.length} contact(s) still pending, next retry in ${delay}s");
      }

      if (delivered > 0) {
        await p.setBool('sos_sent_recently', true);
        // The running count of this SOS, for the sent screen and this notice.
        final int reached = (p.getInt(PreferencesService.keySosLastSent) ?? 0) + delivered;
        final int total = max(p.getInt(PreferencesService.keySosLastTotal) ?? 0,
            reached + (stillQueued ? still.length : 0));
        await p.setInt(PreferencesService.keySosLastSent, reached);
        await p.setInt(PreferencesService.keySosLastTotal, total);
        if (!(p.getBool('beacon_active') ?? false)) {
          if (pos != null) {
            await _activateBeacon(pos);
          } else {
            await _activateBeaconPendingOrigin();
          }
        }
        flutterLocalNotificationsPlugin.show(
          id: notificationId,
          title: sentTitle(reached, total),
          body: still.isEmpty ? _texts['statusReady'] : _texts['statusSendRetrying'],
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(channelId, 'Oksigenia SOS',
                  icon: 'ic_stat_oksigenia', importance: Importance.high)),
        );
        await _reproducirConfirmacion();
        service.invoke("onSosSent", {
          "sent": delivered,
          "reached": reached,
          "total": total,
          "pending": stillQueued ? still.length : 0,
        });
      }
    } catch (e) {
      _logSentinel("SYLVIA SMS: ❌ SOS retry error: $e");
    } finally {
      sosRetryBusy = false;
    }
  }

  // Fresh fixes for the beacon, from a short-lived position stream (one fix
  // about every 2 s). [onFix] sees each one and returns true when it has what
  // it needs; the stream is closed then, on an error, or after [window].
  Future<void> beaconFixes(Duration window, bool Function(Position) onFix) async {
    final Completer<void> done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    StreamSubscription<Position>? sub;
    final Timer timer = Timer(window, finish);
    try {
      sub = Geolocator.getPositionStream(
        locationSettings: AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 0,
            intervalDuration: const Duration(seconds: 2)),
      ).listen((fix) {
        if (!done.isCompleted && onFix(fix)) finish();
      }, onError: (_) => finish());
      await done.future;
    } catch (_) {
      // No location service or no permission: this probe finds nothing.
    } finally {
      timer.cancel();
      try { await sub?.cancel(); } catch (_) {}
    }
  }

  Future<void> _beaconTick() async {
    // A3: el checker de 5s invoca esto sin await; dos ticks podían solaparse
    // (ambos pasar el check de intervalo antes de escribir beacon_last_ts) y
    // gastar el presupuesto de 20 updates con envíos duplicados.
    if (_beaconTickBusy) return;
    _beaconTickBusy = true;
    try {
      final p = await SharedPreferences.getInstance();
      // beacon_active lo apaga la UI ("Reiniciar sistema") desde otro isolate;
      // sin reload este isolate seguiría viendo la copia cacheada.
      await p.reload();
      if (!(p.getBool('beacon_active') ?? false)) {
        // Stopped from the UI: drop the position it left behind.
        if (p.containsKey('beacon_last_lat') || p.containsKey('beacon_origin_lat')) {
          await PreferencesService.clearBeaconPosition(p);
        }
        return;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final originTs = p.getInt('beacon_origin_ts') ?? 0;
      final count = p.getInt('beacon_count') ?? 0;

      if (now - originTs > _beaconWindowSeconds * 1000 || count >= _beaconMaxUpdates) {
        await p.setBool('beacon_active', false);
        await PreferencesService.clearBeaconPosition(p);
        _logSentinel("SYLVIA SERVICE: 📍 Beacon stopped (window/count reached)");
        // El beacon era lo único que mantenía viva a Sylvia → soltar el wakelock.
        await _stopIfIdle('beacon window ended');
        return;
      }

      // A new alarm is counting down or sending: its SOS carries a fresh
      // position and re-arms the beacon, so this round would only compete with
      // it for the GPS and the SMS limit.
      if (_isAlarmActive) return;

      // M5: origen pendiente (el SOS salió sin GPS). Establecerlo con el primer
      // fix disponible y enviarlo — sin esperar al umbral de 300 m ni al de 5 min.
      if (p.getBool('beacon_origin_pending') ?? false) {
        if (DateTime.now().difference(_beaconLastProbe).inSeconds < 60) return;
        _beaconLastProbe = DateTime.now();
        // Best: an accurate, recent fix. Failing that, the most accurate recent
        // one of the window. Last resort, the last known position: the SOS
        // left with no position at all, so even an old one tells the contacts
        // more than nothing, as long as the SMS says how old and how accurate.
        Position? fp;
        bool fpIsStale = false;
        await beaconFixes(const Duration(seconds: 25), (fix) {
          final int age = DateTime.now().difference(fix.timestamp).inSeconds;
          if (age >= beaconMaxFixAgeSeconds) return false;
          // An accuracy of 0 is "unknown": the worst there is.
          double radius(Position x) => x.accuracy > 0 ? x.accuracy : double.infinity;
          if (fp == null || radius(fix) < radius(fp!)) fp = fix;
          return beaconFixUsable(accuracyM: fix.accuracy, ageSeconds: age);
        });
        if (fp == null) {
          try { fp = await Geolocator.getLastKnownPosition(); } catch (_) {}
          fpIsStale = fp != null;
        }
        final Position? origin = fp;
        if (origin == null) return;
        // The UI may have stopped the beacon, or an alarm started, meanwhile.
        await p.reload();
        if (!(p.getBool('beacon_active') ?? false) || _isAlarmActive) return;
        await p.setDouble('beacon_origin_lat', origin.latitude);
        await p.setDouble('beacon_origin_lon', origin.longitude);
        await p.setDouble('beacon_last_lat', origin.latitude);
        await p.setDouble('beacon_last_lon', origin.longitude);
        await p.setInt('beacon_last_ts', DateTime.now().millisecondsSinceEpoch);
        await p.setInt('beacon_count', count + 1);
        await p.setBool('beacon_origin_pending', false);
        final header = _texts['smsBeaconHeader'] ??
            'OKSIGENIA SOS - follow-up (NOT a new alarm):';
        final int originAge = DateTime.now().difference(origin.timestamp).inSeconds;
        String msg = "$header\n${geoLinks(origin.latitude, origin.longitude)}";
        msg += "\n${smsFixQuality(origin.accuracy, originAge, stale: fpIsStale)}";
        if (_recipients.isEmpty) {
          _recipients = p.getStringList(PreferencesService.keyContacts) ?? [];
          if (_recipients.isEmpty) return;
        }
        for (final number in _recipients) {
          await _sendSmsTracked(normalizePhoneE164(number), msg);
        }
        _logSentinel("SYLVIA SERVICE: 📍 Beacon origin established from first post-SOS fix "
            "(acc ${origin.accuracy.toStringAsFixed(0)}m, ${fpIsStale ? 'last known, ' : ''}${originAge}s old)");
        return;
      }

      final lastTs = p.getInt('beacon_last_ts') ?? originTs;
      if (now - lastTs < _beaconMinIntervalSeconds * 1000) return;

      // A3: pasado el intervalo de envío (5 min), sin esto se sondeaba el GPS en
      // cada tick de 5s durante horas si la víctima no se movía >300 m. Limitar
      // el sondeo a 1/min recorta el consumo sin retrasar de forma apreciable un
      // aviso de movimiento (el intervalo mínimo entre envíos ya es de 5 min).
      if (DateTime.now().difference(_beaconLastProbe).inSeconds < 60) return;
      _beaconLastProbe = DateTime.now();

      // A move is only real when two fixes in a row say so, each accurate to
      // 100 m and under a minute old (BeaconMoveCheck). Before, one fix of any
      // accuracy or age decided, and when the GPS timed out the last known
      // position did: a first network fix hundreds of metres off sent a wrong
      // "new location", became the reference, and the next good fix "moved"
      // back, up to twenty times.
      final lastLat = p.getDouble('beacon_last_lat') ?? 0;
      final lastLon = p.getDouble('beacon_last_lon') ?? 0;
      final BeaconMoveCheck move = BeaconMoveCheck(
          refLat: lastLat, refLon: lastLon, thresholdM: _beaconDistanceM);
      Position? pos;
      await beaconFixes(const Duration(seconds: 25), (fix) {
        final BeaconMove verdict = move.add(
            lat: fix.latitude,
            lon: fix.longitude,
            accuracyM: fix.accuracy,
            time: fix.timestamp,
            now: DateTime.now());
        if (verdict == BeaconMove.moved) pos = fix;
        return verdict != BeaconMove.undecided;
      });
      final Position? moved = pos;
      if (move.result != BeaconMove.moved || moved == null) {
        if (move.result == BeaconMove.undecided && move.candidateDistanceM > 0) {
          _logSentinel("SYLVIA SERVICE: 📍 Beacon: a fix ${move.candidateDistanceM.toStringAsFixed(0)}m away, not confirmed by a second one. No update.");
        }
        return;
      }
      final double delta = move.distanceM;

      // The probe took up to 25 s: the UI may have stopped the beacon, or a new
      // alarm may have started (its SOS carries the position).
      await p.reload();
      if (!(p.getBool('beacon_active') ?? false) || _isAlarmActive) return;

      final originLat = p.getDouble('beacon_origin_lat') ?? 0;
      final originLon = p.getDouble('beacon_origin_lon') ?? 0;
      final totalDist = metersBetween(originLat, originLon, moved.latitude, moved.longitude);

      // Mensaje autoexplicativo para quien lo recibe: el destinatario no debe
      // confundir un aviso de movimiento con una nueva alarma SOS (feedback
      // real de campo 2026-06-13: la contacto no sabía si los "moved" eran SOS).
      final header = _texts['smsBeaconHeader'] ??
          'OKSIGENIA SOS - follow-up (NOT a new alarm):';
      final distSuffix = _texts['smsBeaconDistance'] ?? 'from the SOS point.';
      String msg = "$header\n${totalDist.toStringAsFixed(0)} m $distSuffix";
      msg += "\n${geoLinks(moved.latitude, moved.longitude)}";
      // How far to trust it. Plain text and "/" as in the SOS: GSM-7 only.
      msg += "\n${smsFixQuality(moved.accuracy, DateTime.now().difference(moved.timestamp).inSeconds)}";

      if (_recipients.isEmpty) {
        _recipients = p.getStringList(PreferencesService.keyContacts) ?? [];
        if (_recipients.isEmpty) return;
      }
      for (final number in _recipients) {
        await _sendSmsTracked(normalizePhoneE164(number), msg);
      }

      await p.setDouble('beacon_last_lat', moved.latitude);
      await p.setDouble('beacon_last_lon', moved.longitude);
      await p.setInt('beacon_last_ts', DateTime.now().millisecondsSinceEpoch);
      await p.setInt('beacon_count', count + 1);
      _logSentinel("SYLVIA SERVICE: 📍 Beacon update #${count + 1} sent (delta ${delta.toStringAsFixed(0)}m, total ${totalDist.toStringAsFixed(0)}m, acc ${moved.accuracy.toStringAsFixed(0)}m)");
    } catch (e) {
      print("SYLVIA: Beacon tick error: $e");
    } finally {
      _beaconTickBusy = false;
    }
  }

  Future<void> _writeWidgetState(String state) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('widget_sentinel_state', state);
    } catch (_) {}
  }

  // resumeCountdown: segundos restantes al reanudar una alarma que sobrevivió
  // a un respawn del servicio (Android mató el isolate a mitad de cuenta atrás).
  //
  // cause: 'fall', 'inactivity' or 'manual' (an SOS the user started from the
  // UI). It names the alarm in the notification and travels to the UI.
  Future<void> _lanzarAlarma({int? resumeCountdown, String cause = 'fall'}) async {
    // B6: guard de reentrada. Un segundo startAlarm con la cuenta atrás ya en
    // curso la reiniciaba a 30s. Me apoyo en el timer (no en _isAlarmActive, que
    // los llamantes internos fijan ANTES de llamar aquí). Se permite reentrar
    // sólo para REANUDAR tras un respawn (resumeCountdown != null).
    if ((_zombieTimer?.isActive ?? false) && resumeCountdown == null) {
      _logSentinel("SYLVIA SERVICE: startAlarm ignorado (cuenta atrás ya en curso)");
      return;
    }
    _logSentinel("SYLVIA SERVICE: 🚨 EJECUTANDO PROTOCOLO DE ALARMA"
        "${resumeCountdown != null ? ' (reanudada, ${resumeCountdown}s restantes)' : ''}");
    _isAlarmActive = true;
    // What the notification says about this alarm. It used to say "impact
    // detected" for an inactivity alarm and for a manual SOS too.
    final String causeText = switch (cause) {
      'inactivity' => _texts['alertInactivityDetected'] ?? 'INACTIVITY DETECTED!',
      'manual' => 'SOS',
      _ => _texts['alertFallDetected'] ?? 'IMPACT DETECTED!',
    };
    final String holdText = _texts['holdToCancel'] ?? 'Hold to cancel';
    // A2: calentar el GPS ya — la cuenta atrás de 30s es la ventana de warmup.
    _startGpsWarmup();
    _writeWidgetState('red');
    // Not awaited: nothing on the way to the countdown may wait for it.
    _cancelInactivityAlarmClock();
    // Pause live tracking during SOS — watchdog checks _isAlarmActive
    if (_isLiveTrackingActive) {
      print("SYLVIA: 📍 Live Tracking paused during SOS");
    }

    // Cada paso va en su propio try: un fallo en prefs, notificación, audio o
    // vibración no puede impedir que el zombie timer (el que acaba enviando el
    // SMS) llegue a crearse. Antes todo iba en un único try y una excepción
    // temprana dejaba _isAlarmActive=true sin timer: ni SMS ni sensores.
    SharedPreferences? prefs;
    try {
      prefs = await SharedPreferences.getInstance();
      // Start time and cause first, the flag last: the UI reads all three from
      // another isolate, and a flag seen with the start time of an older alarm
      // made it take this one for expired.
      if (resumeCountdown == null) {
        await prefs.setInt('alarm_start_timestamp', DateTime.now().millisecondsSinceEpoch);
        // With the UI closed nobody else writes it, and a respawn (or the UI,
        // when it opens) would name the alarm after the previous one.
        await prefs.setString(PreferencesService.keyAlarmCause, cause);
      }
      await prefs.setBool('is_alarm_active', true);
    } catch (e) {
      print("SYLVIA: ❌ prefs en alarma: $e");
    }

    try {
      // fullScreenIntent: Android launches the Activity over the lock screen automatically.
      // This is the only reliable mechanism from the service isolate — MethodChannel calls
      // to 'com.oksigenia.sos/sms' fail silently here because that channel is registered
      // on the UI engine, not the background engine.
      await flutterLocalNotificationsPlugin.show(
        id: alarmNotifId,
        title: "🚨 $causeText",
        body: holdText,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            alarmChannelId, 'Oksigenia SOS Alarm',
            icon: 'ic_stat_oksigenia',
            ongoing: true,
            importance: Importance.max,
            priority: Priority.max,
            fullScreenIntent: true,
            // Without the alarm category, Do Not Disturb intercepts it and
            // suppresses the full-screen alarm (AOSP ZenModeFiltering).
            category: AndroidNotificationCategory.alarm,
            color: Color(0xFFFF0000),
            playSound: false,
            enableVibration: false,
          ),
        ),
      );
    } catch (e) {
      print("SYLVIA: ❌ notificación de alarma: $e");
    }

    try {
      // NO llamar setAsForegroundService aquí: re-emite la notificación por
      // defecto del plugin (icono hoja de Flutter) junto a la nuestra → doble
      // icono. El servicio YA está en foreground (config.isForeground=true, solo
      // se degrada al parar), así que es redundante.
      // M7: la causa acompaña al evento; sin ella la UI mostraba SIEMPRE "caída"
      // aunque la alarma fuese por inactividad.
      service.invoke("onAlarmTriggered", {"cause": cause});
    } catch (e) {
      print("SYLVIA: ❌ onAlarmTriggered: $e");
    }

    try {
      await _reproducirSonidoAlarma();
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 0);
      }
    } catch (e) {
      print("SYLVIA: ❌ audio/vibración: $e");
    }

    _zombieCountdown = resumeCountdown ?? 30;
    _zombieTimer?.cancel();
    _zombieTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_isAlarmActive) {
         print("SYLVIA SERVICE: 🛑 Alarma cancelada detectada dentro del timer. Abortando.");
         timer.cancel();
         _stopGpsWarmup(); // A2: no dejar el stream de GPS del warmup colgado
         await _detenerSonido();
         Vibration.cancel();
         return;
      }

      _zombieCountdown--;

      try {
        flutterLocalNotificationsPlugin.show(
          id: alarmNotifId,
          title: "${_texts['alertSendingIn']} $_zombieCountdown s",
          // The countdown replaces the title one second in: the cause stays
          // readable here for the rest of the pre-alert.
          body: cause == 'manual' ? holdText : "$causeText · $holdText",
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                  alarmChannelId, 'Oksigenia SOS Alarm',
                  icon: 'ic_stat_oksigenia',
                  ongoing: true,
                  importance: Importance.max,
                  priority: Priority.max,
                  category: AndroidNotificationCategory.alarm,
                  color: Color(0xFFFF0000),
                  playSound: false,
                  enableVibration: false,
                  onlyAlertOnce: true)),
        );
      } catch (_) {}

      if (_zombieCountdown <= 0) {
        timer.cancel();
        try { await _detenerSonido(); } catch (_) {}
        Vibration.cancel();

        int sentCount = 0;
        try {
          sentCount = await _enviarSMSZombie();

          // M3: -1 = cancelada durante la adquisición de GPS. stopAlarm ya limpió
          // (sonido, notificación, flags); no pintar fallo ni confirmar envío.
          // El finally se ejecuta igual con el return.
          if (sentCount < 0) return;

          final p = prefs ?? await SharedPreferences.getInstance();
          await p.setBool('sos_sent_recently', sentCount > 0);
          final bool retryPending =
              p.getBool(PreferencesService.keySosRetryActive) ?? false;
          // How it went, for the sent screen: it must not say "sent" when the
          // SOS reached one contact of three.
          final int totalContacts = _recipients.length;
          final int pendingCount = retryPending
              ? (p.getStringList(PreferencesService.keySosRetryNumbers) ?? const []).length
              : 0;
          await p.setInt(PreferencesService.keySosLastSent, sentCount);
          await p.setInt(PreferencesService.keySosLastTotal, totalContacts);

          _lastMovementTime = DateTime.now().add(const Duration(seconds: 60));
          // The alarm cancelled the backstop; monitoring goes on after the SOS.
          _scheduleInactivityAlarmClock();

          await flutterLocalNotificationsPlugin.cancel(id: alarmNotifId);
          if (sentCount > 0) {
            flutterLocalNotificationsPlugin.show(
              id: notificationId,
              title: sentTitle(sentCount, totalContacts),
              body: retryPending ? _texts['statusSendRetrying'] : _texts['statusReady'],
              notificationDetails: const NotificationDetails(
                  android: AndroidNotificationDetails(
                      channelId, 'Oksigenia SOS',
                      icon: 'ic_stat_oksigenia',
                      importance: Importance.high)),
            );
          } else {
            // 0 SMS salieron: decirle "Alert sent successfully" a una víctima
            // sería mentirle. Notificación de fallo bien visible.
            _logSentinel("SYLVIA SERVICE: ❌ SOS NO ENVIADO (0 SMS, ${_recipients.length} contactos)");
            flutterLocalNotificationsPlugin.show(
              id: notificationId,
              title: _texts['statusSendFailed'],
              body: retryPending ? _texts['statusSendRetrying'] : _texts['statusSendFailedBody'],
              notificationDetails: const NotificationDetails(
                  android: AndroidNotificationDetails(
                      channelId, 'Oksigenia SOS',
                      icon: 'ic_stat_oksigenia',
                      ongoing: true,
                      importance: Importance.max,
                      priority: Priority.max)),
            );
          }
          service.invoke("onSosSent", {
            "sent": sentCount,
            "reached": sentCount,
            "total": totalContacts,
            "pending": pendingCount,
          });
        } catch (e) {
          _logSentinel("SYLVIA SERVICE: ❌ Error en protocolo de envío: $e");
        } finally {
          // Pase lo que pase, el flag no puede quedarse colgado: con
          // _isAlarmActive=true los sensores y el inactivity check quedan
          // muertos sin vía de recuperación.
          try {
            final p = prefs ?? await SharedPreferences.getInstance();
            await p.setBool('is_alarm_active', false);
          } catch (_) {}
          _isAlarmActive = false;
        }

        if (sentCount > 0) {
          try { await platform.invokeMethod('sleepScreen'); } catch (_) {}
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Smart Sentinel — ordered after _lanzarAlarma (Dart requires declaration before use)
  // ---------------------------------------------------------------------------

  void _returnToGreen() {
    final bool wasYellow = _sentinelYellow;
    _sentinelYellow = false;
    _yellowTimer?.cancel();
    _yellowCountdown = _observationSeconds;
    _gBuffer.clear();
    _writeWidgetState('green');
    if (wasYellow) service.invoke("sentinelGreen");
  }

  // Cadence-CV "is the user alive and walking" check.
  // Operates on horizontal-G buffer (effX² + effY², Z removed). Resting value
  // ~1.0; walking peaks oscillate above. Z is excluded because the Pixel 8
  // bias filter distorts vertical signal during gait — see _startSensorListener.
  // 2-second analysis window for stable cadence stats:
  //   - >= 4 crossings of 1.12 (above hand-tremor noise; real walking peaks ~1.3-1.5G)
  //   - frequency >= 1.0 Hz (slow walking with heavy load is ~1-1.3Hz; pendulum still <1Hz)
  //   - CV of inter-crossing intervals in [0.05, 1.30]
  //       <0.05 = too regular = mechanical/pendulum
  //       >1.30 = chaotic/random (pure vibration, vehicle on rough road)
  //   Empirical CV from real-life logs (Pixel 7+8, phone in back pocket, walking
  //   + stairs): median ~1.1, range 0.81–1.71. Original 0.85 cap was tuned for
  //   trunk-mounted wearables (Bourke 2007). Smartphones in pockets see fabric
  //   damping + secondary microimpacts that legitimately raise CV.
  // Window length is fixed at ~2s of *real* samples — uses _measuredHz updated
  // by the sensor listener so timing math doesn't depend on Android delivering
  // exactly 50Hz on every device.
  List<int> _crossingsOver(List<double> samples, double threshold) {
    final List<int> idx = [];
    bool above = samples[0] > threshold;
    for (int i = 1; i < samples.length; i++) {
      final bool curr = samples[i] > threshold;
      if (curr != above) {
        idx.add(i);
        above = curr;
      }
    }
    return idx;
  }

  bool _isRhythmicMovement() {
    final int targetWindowSamples = (_measuredHz * 2).round().clamp(50, 400);
    if (_gBuffer.length < targetWindowSamples) return false;
    final recent = _gBuffer.length > targetWindowSamples
        ? _gBuffer.sublist(_gBuffer.length - targetWindowSamples)
        : List<double>.from(_gBuffer);

    // Window stats. Mean is also the adaptive crossing threshold below.
    final double meanH = recent.reduce((a, b) => a + b) / recent.length;
    final double varH = recent
            .map((v) => (v - meanH) * (v - meanH))
            .reduce((a, b) => a + b) /
        recent.length;
    final double stdH = sqrt(varH);
    double minH = recent[0];
    double maxH = recent[0];
    for (final v in recent) {
      if (v < minH) minH = v;
      if (v > maxH) maxH = v;
    }
    final String stats =
        "mean=${meanH.toStringAsFixed(2)} std=${stdH.toStringAsFixed(2)} min=${minH.toStringAsFixed(2)} max=${maxH.toStringAsFixed(2)}";

    // Primary detector: crossings over fixed 1.12 — walking baseline.
    // Adaptive fallback: when running keeps horizontalG persistently above
    // 1.12 (mean >1.5 = clearly elevated regime), recompute crossings over
    // the moving mean to catch the cadence still embedded in the high-G
    // oscillation. Validated against P8 logs 2026-04-30 and 2026-05-15.
    const double rhythmThreshold = 1.12;
    List<int> crossingIdx = _crossingsOver(recent, rhythmThreshold);
    bool usingAdaptive = false;

    if (crossingIdx.length < 4 && meanH > 1.5) {
      final adaptiveIdx = _crossingsOver(recent, meanH);
      if (adaptiveIdx.length >= 4) {
        crossingIdx = adaptiveIdx;
        usingAdaptive = true;
      }
    }
    final String mode = usingAdaptive ? "[adapt]" : "[fixed]";

    final int crossings = crossingIdx.length;
    if (crossings < 4) {
      _logSentinel("SYLVIA RHYTHM: $mode crossings=$crossings (< 4) $stats → NO");
      return false;
    }

    final double timeWindowSec = recent.length / _measuredHz;
    final double cycles = crossings / 2.0;
    final double freqHz = cycles / timeWindowSec;

    final List<double> intervals = [];
    for (int i = 1; i < crossingIdx.length; i++) {
      intervals.add((crossingIdx[i] - crossingIdx[i - 1]).toDouble());
    }
    final double mean = intervals.reduce((a, b) => a + b) / intervals.length;
    final double variance = intervals
            .map((v) => (v - mean) * (v - mean))
            .reduce((a, b) => a + b) /
        intervals.length;
    final double cv = mean > 0 ? sqrt(variance) / mean : 0;

    if (freqHz < 1.0) {
      _logSentinel("SYLVIA RHYTHM: $mode cross=$crossings f=${freqHz.toStringAsFixed(2)}Hz cv=${cv.toStringAsFixed(2)} $stats → NO (freq<1.0)");
      return false;
    }
    if (cv < 0.05 || cv > _cvUpperBound) {
      _logSentinel("SYLVIA RHYTHM: $mode cross=$crossings f=${freqHz.toStringAsFixed(2)}Hz cv=${cv.toStringAsFixed(2)} $stats → NO (cv out of range)");
      return false;
    }

    _logSentinel("SYLVIA RHYTHM: $mode cross=$crossings f=${freqHz.toStringAsFixed(2)}Hz cv=${cv.toStringAsFixed(2)} $stats → YES");
    return true;
  }

  void _enterYellowState() {
    if (_sentinelYellow || _isAlarmActive) return;
    _yellowCountdown = _observationSeconds;
    _logSentinel("SYLVIA SERVICE: 🟡 Impacto detectado. Análisis Smart Sentinel ($_yellowCountdown s)...");
    _sentinelYellow = true;
    _writeWidgetState('yellow');
    service.invoke("sentinelYellow");

    // Phased post-impact analysis (Bourke/Kangas/Musci-style):
    // 1. Settling window (per Musci 2021): movement ignored — could be tumbling,
    //    rolling, failed recovery attempts, secondary impacts.
    // 2. Sustained rhythm check (post-settling): cancellation requires 3 consecutive
    //    2s checks of rhythmic movement (= 6s of cadence-CV-validated gait).
    // 3. Imminent-alert (last 10s): emit sentinelOrange so UI can warn the user.
    final int totalObservation = _observationSeconds;
    final int settlingSeconds = _settlingSeconds;
    const int sustainedRhythmChecks = 3;
    const int orangeWarningSeconds = 10;
    int rhythmStreak = 0;
    bool orangeEmitted = false;

    _yellowTimer?.cancel();
    _yellowTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _yellowCountdown -= 2;
      final int elapsed = totalObservation - _yellowCountdown;

      if (!orangeEmitted && _yellowCountdown <= orangeWarningSeconds && _yellowCountdown > 0) {
        orangeEmitted = true;
        _logSentinel("SYLVIA SERVICE: 🟠 Alerta inminente (${_yellowCountdown}s restantes)");
        _writeWidgetState('orange');
        service.invoke("sentinelOrange");
      }

      if (elapsed >= settlingSeconds) {
        if (_isRhythmicMovement()) {
          rhythmStreak++;
          _logSentinel("SYLVIA SERVICE: 🟡 Ritmo detectado ($rhythmStreak/$sustainedRhythmChecks)");
          if (rhythmStreak >= sustainedRhythmChecks) {
            _logSentinel("SYLVIA SERVICE: ✅ Movimiento rítmico sostenido (${sustainedRhythmChecks * 2}s). Falso positivo.");
            _returnToGreen();
            timer.cancel();
            return;
          }
        } else {
          rhythmStreak = 0;
        }
      }

      if (_yellowCountdown <= 0) {
        timer.cancel();
        if (!_isAlarmActive) {
          _logSentinel("SYLVIA SERVICE: 🔴 Sin movimiento sostenido tras ${totalObservation}s. ACTIVANDO ALARMA.");
          // Limpieza manual en vez de _returnToGreen(): ese método emite
          // sentinelGreen y escribe el widget en verde — UI y widget dirían
          // "todo bien" un instante antes del rojo.
          _isAlarmActive = true;
          _sentinelYellow = false;
          _yellowCountdown = _observationSeconds;
          _gBuffer.clear();
          _lanzarAlarma();
        } else {
          _returnToGreen();
        }
      }
    });
  }

  void _startSensorListener() {
    if (_accSub != null) return;
    _logSentinel("SYLVIA SERVICE: Iniciando escucha de sensores...");
    _lastRawSample = DateTime.now();
    _lastUserSample = DateTime.now();

    // Z-only bias tracker. The Pixel 8 z-axis reports a stuck constant (~197 m/s²) that
    // would otherwise dominate magnitude. X and Y on healthy sensors oscillate around 0
    // during rest, so EMA bias on those axes contributes nothing in steady state — but
    // it amplifies transients (e.g. backpack reorientation after sustained walking) by
    // mismatching baseline. Keep filter only where the hardware bug demands it.
    double zBias = 0.0;
    int sensorSamples = 0;
    const double biasAlpha = 0.998;
    final DateTime sensorStreamStart = DateTime.now();
    // Peak watcher state — throttled to one log per 2s.
    DateTime lastPeakLog = DateTime.fromMillisecondsSinceEpoch(0);
    double currentPeakG = 0;
    double currentPeakX = 0, currentPeakY = 0, currentPeakZ = 0;
    // Sample-rate measurement: count packets per 1s window, then publish to
    // _measuredHz so _isRhythmicMovement() can compute frequency correctly
    // regardless of what Android negotiated.
    DateTime hzWindowStart = DateTime.now();
    int hzWindowSamples = 0;
    DateTime lastHzLog = DateTime.fromMillisecondsSinceEpoch(0);

    // --- Instrumentación de caída libre (SOLO logging — no gatea nada) ---
    // Una caída real lleva ~0.3-0.5s de G≈0 antes del impacto (Bourke 2007);
    // apoyar una mochila en un mueble es un descenso controlado sin caída
    // libre (falsas alarmas documentadas 2026-06-09 y 2026-06-10). La firma
    // se mide en el acelerómetro RAW (con gravedad: |a|≈9.81 en reposo, →0
    // cayendo) — el stream lineal del detector no la ve. Si los datos de
    // campo confirman la separación, se calibrará un gate del amarillo.
    DateTime lastFreefallEnd = DateTime.fromMillisecondsSinceEpoch(0);
    int lastFreefallMs = 0;
    DateTime freefallStart = DateTime.fromMillisecondsSinceEpoch(0);
    double freefallMinA = 99;
    bool inFreefall = false;
    // Salud del stream raw: si el bug de z-atascado del P8 afecta también al
    // raw, rawMag se clava en ~197 y la instrumentación quedaría muerta en
    // silencio. Se publica en el log HZ cada 30s para verificarlo en campo.
    double lastRawMag = 0;
    // Throttle: el running tiene fase aérea por zancada (~100ms, 3/s) — sin
    // esto, una carrera generaría miles de escrituras con flush.
    DateTime lastFfLogTime = DateTime.fromMillisecondsSinceEpoch(0);
    int ffSuppressed = 0;
    int ffSupMaxMs = 0;
    double ffSupMinA = 99;

    // Pico raw reciente (~400ms): corrobora la magnitud de los impactos del
    // stream lineal. Sospecha empírica 2026-06-10: dos caídas casi idénticas
    // al cojín dieron effZ=49 y effZ=164 — el bias EMA del Z atascado tarda
    // ~7s en converger tras un volteo y puede fabricar G fantasma. El raw del
    // P8 está sano y no tiene ese problema: si lineal dice 21G y raw dice
    // ~60 m/s², el impacto es artefacto del filtro.
    double recentRawMax = 0;
    // An impact the raw stream has not confirmed yet. The linear sample is
    // processed before the raw one of the same instant (seen on a Pixel 7a), so
    // judging it at once discarded real impacts as "phantoms": in the field
    // logs both such discards were real, and one (6.30 G) was lost. It waits
    // up to 300 ms for the raw peak instead.
    double pendingImpactG = 0;
    DateTime pendingImpactAt = DateTime.fromMillisecondsSinceEpoch(0);
    DateTime recentRawMaxAt = DateTime.fromMillisecondsSinceEpoch(0);

    String freefallInfo() {
      final String raw = "rawPk=${recentRawMax.toStringAsFixed(0)}";
      // Un dip EN CURSO es el caso de la caída real (el impacto interrumpe la
      // caída libre, y el cierre llega por otro stream sin orden garantizado):
      // hay que reportarlo, no decir "none".
      if (inFreefall) {
        final int ms = DateTime.now().difference(freefallStart).inMilliseconds;
        return "freefall=ONGOING ${ms}ms minA=${freefallMinA.toStringAsFixed(1)} $raw";
      }
      final int agoMs = DateTime.now().difference(lastFreefallEnd).inMilliseconds;
      return (lastFreefallMs > 0 && agoMs < 3000)
          ? "freefall=${lastFreefallMs}ms@-${agoMs}ms $raw"
          : "freefall=none $raw";
    }

    _rawAccSub?.cancel();
    _rawAccSub = accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen((e) {
      _lastRawSample = DateTime.now(); // A1: liveness para el watchdog de 5s
      final double rawMag = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
      lastRawMag = rawMag;
      if (rawMag >= recentRawMax ||
          DateTime.now().difference(recentRawMaxAt).inMilliseconds > 400) {
        recentRawMax = rawMag;
        recentRawMaxAt = DateTime.now();
      }
      if (rawMag < 4.0) {
        if (!inFreefall) {
          inFreefall = true;
          freefallStart = DateTime.now();
          freefallMinA = rawMag;
        } else if (rawMag < freefallMinA) {
          freefallMinA = rawMag;
        }
      } else if (inFreefall) {
        inFreefall = false;
        final int ms = DateTime.now().difference(freefallStart).inMilliseconds;
        if (ms >= 60) {
          final DateTime now = DateTime.now();
          lastFreefallEnd = now;
          lastFreefallMs = ms;
          if (now.difference(lastFfLogTime).inSeconds >= 2) {
            final String extra = ffSuppressed > 0
                ? " (+$ffSuppressed dips, max=${ffSupMaxMs}ms, minA=${ffSupMinA.toStringAsFixed(1)})"
                : "";
            _logSentinel("SYLVIA FREEFALL: ${ms}ms minA=${freefallMinA.toStringAsFixed(1)} m/s²$extra");
            lastFfLogTime = now;
            ffSuppressed = 0;
            ffSupMaxMs = 0;
            ffSupMinA = 99;
          } else {
            ffSuppressed++;
            if (ms > ffSupMaxMs) ffSupMaxMs = ms;
            if (freefallMinA < ffSupMinA) ffSupMinA = freefallMinA;
          }
        }
      }
    }, onError: (err) {
      // A1: sin esto, un error de plataforma cancelaba la suscripción en
      // silencio y la corroboración raw (recentRawMax) quedaba congelada,
      // convirtiendo TODO impacto futuro en "fantasma". El watchdog de 5s
      // detecta el mutismo y resuscribe.
      _logSentinel("SYLVIA SENSOR: ❌ stream RAW error: $err");
    });

    _accSub = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen((event) {
      _lastUserSample = DateTime.now(); // A1: liveness para el watchdog de 5s

      if (DateTime.now().difference(_lastStopTimestamp).inSeconds < 10 ||
          _isAlarmActive ||
          _sensorCooldown) {
        // Reinicia la ventana de medición de Hz: si no, la primera ventana al
        // salir del bloqueo abarca el hueco y publica un Hz absurdamente bajo
        // que distorsiona la frecuencia del detector de ritmo.
        hzWindowStart = DateTime.now();
        hzWindowSamples = 0;
        return;
      }

      sensorSamples++;
      if (sensorSamples == 1) {
        zBias = event.z;
      } else {
        zBias = biasAlpha * zBias + (1 - biasAlpha) * event.z;
      }

      hzWindowSamples++;
      final int hzWindowElapsedMs =
          DateTime.now().difference(hzWindowStart).inMilliseconds;
      if (hzWindowElapsedMs >= 1000) {
        _measuredHz = hzWindowSamples * 1000.0 / hzWindowElapsedMs;
        hzWindowStart = DateTime.now();
        hzWindowSamples = 0;
        if (DateTime.now().difference(lastHzLog).inSeconds >= 30) {
          // raw≈9.8 en reposo = stream raw sano; raw≈197 = bug z-atascado del
          // P8 también en el raw → la instrumentación freefall no puede operar.
          _logSentinel("SYLVIA HZ: ${_measuredHz.toStringAsFixed(1)} Hz raw=${lastRawMag.toStringAsFixed(1)}");
          lastHzLog = DateTime.now();
        }
      }

      // Need 100 samples (~2s) AND 4s elapsed before trusting bias-removed signal.
      if (sensorSamples < 100 ||
          DateTime.now().difference(sensorStreamStart).inMilliseconds < 4000) {
        return;
      }

      final double effX = event.x;
      final double effY = event.y;
      final double effZ = event.z - zBias;
      // Full magnitude (with bias-corrected Z) drives impact detection.
      final double userMagnitude = sqrt(effX * effX + effY * effY + effZ * effZ);
      final double instantG = 1.0 + userMagnitude / 9.81;
      // Horizontal-only magnitude drives cadence detection. The Pixel 8 z-axis
      // bias filter introduces asymmetric damping when Z varies during real
      // walking (steps), distorting magnitude and inflating the inter-crossing
      // CV. Walking-in-pocket signal is dominated by lateral sway + fore/aft
      // pitch (XY plane); Z amplitude is heavily damped by fabric anyway.
      // Removing Z from cadence yields a much more uniform CV across devices.
      final double horizontalMagnitude = sqrt(effX * effX + effY * effY);
      final double horizontalG = 1.0 + horizontalMagnitude / 9.81;

      final bool isPaused = _pausedUntil.isAfter(DateTime.now());

      // Peak watcher: track significant motion peaks (above 2.5G) and log the highest
      // every 2s so we can see what "normal use" looks like vs. what triggers the alarm.
      if (instantG > 2.5 && !_sentinelYellow) {
        if (instantG > currentPeakG) {
          currentPeakG = instantG;
          currentPeakX = effX;
          currentPeakY = effY;
          currentPeakZ = effZ;
        }
        if (DateTime.now().difference(lastPeakLog).inSeconds >= 2) {
          _logSentinel("SYLVIA PEAK: ${currentPeakG.toStringAsFixed(2)}G (effX=${currentPeakX.toStringAsFixed(1)} effY=${currentPeakY.toStringAsFixed(1)} effZ=${currentPeakZ.toStringAsFixed(1)}) rawPk=${recentRawMax.toStringAsFixed(0)}");
          lastPeakLog = DateTime.now();
          currentPeakG = 0;
        }
      }

      if (_isMonitoringImpact && _impactDetectionEnabled && !isPaused) {
        // Buffer holds horizontal G for the cadence detector; impact still uses
        // full instantG (line below). Decoupling the two signals fixes Pixel 8.
        _gBuffer.add(horizontalG);
        // Keep ~3s of margin even at 200Hz (some Pixels deliver that with
        // gameInterval); _isRhythmicMovement only uses last 2s of real samples.
        if (_gBuffer.length > 600) _gBuffer.removeAt(0);

        if (pendingImpactG > 0) {
          final int waitedMs = DateTime.now().difference(pendingImpactAt).inMilliseconds;
          if (_sentinelYellow || _isAlarmActive) {
            pendingImpactG = 0;
          } else if (recentRawMax >= 25.0) {
            _logSentinel("SYLVIA BACKGROUND: ⚡ Impacto ${pendingImpactG.toStringAsFixed(2)}G corroborado ${waitedMs}ms después (rawPk=${recentRawMax.toStringAsFixed(0)}) → Smart Sentinel ${freefallInfo()}");
            pendingImpactG = 0;
            _activarEscudo(segundos: 3);
            _enterYellowState();
          } else if (waitedMs > 300) {
            _logSentinel("SYLVIA BACKGROUND: 👻 Impacto ${pendingImpactG.toStringAsFixed(2)}G DESCARTADO — rawPk=${recentRawMax.toStringAsFixed(0)} < 25 m/s² tras ${waitedMs}ms, fantasma del stream lineal ${freefallInfo()}");
            pendingImpactG = 0;
          }
        }

        if (instantG > _yellowThreshold && !_sentinelYellow && !_isAlarmActive) {
          // Corroboración física: el stream lineal fabrica impactos fantasma
          // durante volteos/caída libre — medido 2026-06-10: "17.5G" con
          // rawPk=2, el móvil aún EN EL AIRE. Un impacto real tiene que
          // haberse visto también en el acelerómetro raw (impactos reales
          // contra colchón midieron rawPk=119-167; reposo=9.8; caída libre≈0).
          final bool rawCorroborated = recentRawMax >= 25.0;
          final bool isOrange = _orangeThreshold > 0 && instantG >= _orangeThreshold;

          if (!rawCorroborated) {
            // Not yet: give the raw stream up to 300 ms (see pendingImpactG).
            if (pendingImpactG == 0) pendingImpactAt = DateTime.now();
            if (instantG > pendingImpactG) pendingImpactG = instantG;
          } else {
            pendingImpactG = 0;
            // Decisión de diseño 2026-06-10: NINGÚN impacto dispara la alarma
            // directamente — siempre vigilancia primero. El antiguo
            // orange-direct saltaba el amarillo; ahora un impacto crítico
            // entra en la misma ventana de observación (se conserva el log
            // 🟠 para el análisis de campo). La pre-alerta de 30s y el
            // monitor de inactividad siguen siendo las redes de seguridad.
            if (isOrange) {
              _logSentinel("SYLVIA BACKGROUND: 🟠 Impacto crítico ${instantG.toStringAsFixed(2)}G ≥ ${_orangeThreshold}G → VIGILANCIA (effX=${effX.toStringAsFixed(1)} effY=${effY.toStringAsFixed(1)} effZ=${effZ.toStringAsFixed(1)}) ${freefallInfo()}");
            } else {
              _logSentinel("SYLVIA BACKGROUND: ⚡ Impacto ${instantG.toStringAsFixed(2)}G → Smart Sentinel (effX=${effX.toStringAsFixed(1)} effY=${effY.toStringAsFixed(1)} effZ=${effZ.toStringAsFixed(1)}) ${freefallInfo()}");
            }
            _activarEscudo(segundos: 3);
            _enterYellowState();
          }
        }
      }

      // Movement, as the inactivity monitor has always measured it. It also
      // tells the breadcrumb that the phone may be somewhere new.
      final bool moved =
          (instantG - _lastG).abs() > 0.15 || instantG > 1.15 || instantG < 0.85;
      _lastG = instantG;
      if (moved) _movedSinceCrumb = true;

      if (_isMonitoringInactivity && moved) {
        _lastMovementTime = DateTime.now(); // always update, even while paused
        if (!isPaused && DateTime.now().difference(_lastAlarmReschedule).inSeconds > backstopRescheduleSeconds) {
          _scheduleInactivityAlarmClock();
        }
      }
    }, onError: (err) {
      _logSentinel("SYLVIA SENSOR: ❌ stream USER error: $err");
    });
  }

  void _startInactivityChecker() {
    _inactivityCheckTimer?.cancel();
    _inactivityCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final bool isPaused = _pausedUntil.isAfter(DateTime.now());

      // Auto-resume when timed pause expires
      if (_pausedUntil.millisecondsSinceEpoch > 0 && !isPaused) {
        print("SYLVIA: ▶ Pausa temporizada finalizada. Reanudando.");
        _pausedUntil = DateTime.fromMillisecondsSinceEpoch(0);
        _lastMovementTime = DateTime.now();
        try { (await SharedPreferences.getInstance()).setInt('paused_until', 0); } catch (_) {} // M1
        if (_isMonitoringInactivity) _scheduleInactivityAlarmClock();
        // With the UI closed nobody repainted the notification: it stayed on
        // "paused" with the countdown frozen.
        showReadyNotification();
        service.invoke("onPauseResumed");
      }

      // Check "Resume now" action tapped on notification
      try {
        final prefs = await SharedPreferences.getInstance();
        // Este flag lo escribe OTRO isolate (la acción "Resume now" de la
        // notificación). Sin reload, esta copia cacheada no lo vería jamás.
        await prefs.reload();
        final int resumeReq = prefs.getInt('pause_resume_requested') ?? 0;
        if (resumeReq > 0) {
          await prefs.setInt('pause_resume_requested', 0);
          await prefs.setInt('paused_until', 0); // M1
          _pausedUntil = DateTime.fromMillisecondsSinceEpoch(0);
          _lastMovementTime = DateTime.now();
          if (_isMonitoringInactivity) _scheduleInactivityAlarmClock();
          _logSentinel("SYLVIA: ▶ Pause ended from the notification (Resume now)");
          showReadyNotification();
          service.invoke("onPauseResumed");
        }
      } catch (_) {}

      // Smart Beacon: post-SOS position-update protocol. Corre ANTES del
      // return de pausa: es protocolo de rescate, no monitorización — una
      // pausa no debe dejar a los rescatadores sin actualizaciones.
      _beaconTick();
      // The SOS retry queue, like the beacon, is rescue protocol: a pause does
      // not hold it back.
      _sosRetryTick();

      // A1: watchdog de streams. Si el monitoreo está activo pero los sensores
      // llevan >8s mudos (stream muerto por error de plataforma/HAL), resuscribir.
      // Sin esto la notificación seguía diciendo "protegido" con la detección
      // caída. _startSensorListener re-inicia los marcadores de liveness.
      if (_accSub != null &&
          (_isMonitoringImpact || _isMonitoringInactivity) &&
          !_isAlarmActive &&
          DateTime.now().difference(_lastStopTimestamp).inSeconds > 10) {
        final int userAge = DateTime.now().difference(_lastUserSample).inSeconds;
        final int rawAge = DateTime.now().difference(_lastRawSample).inSeconds;
        if (userAge > 8 || rawAge > 8) {
          _logSentinel("SYLVIA WATCHDOG: ⚠️ Sensores mudos (user=${userAge}s raw=${rawAge}s) → resuscribiendo streams");
          _accSub?.cancel(); _accSub = null;
          _rawAccSub?.cancel(); _rawAccSub = null;
          _startSensorListener();
        }
      }

      // M4: barrido de inactividad. Si no queda NADA activo (p. ej. la UI apagó
      // el beacon o el live-tracking en otro isolate, o terminó su ventana),
      // parar y soltar el wakelock permanente. _stopIfIdle revalida contra prefs
      // (beacon_active) antes de parar, así que no corta un beacon vivo.
      if (!_isMonitoringImpact && !_isMonitoringInactivity &&
          !_isLiveTrackingActive && !_isAlarmActive) {
        if (await _stopIfIdle('idle sweep')) return;
      }

      // Update pause countdown in notification
      if (_pausedUntil.isAfter(DateTime.now())) {
        _updatePausedNotification();
        return;
      }

      // Breadcrumb position (decision 5). Not awaited: a fix can take up to
      // 30 s and this tick must keep its 5 s rhythm.
      if ((_isMonitoringImpact || _isMonitoringInactivity) && !_isAlarmActive) {
        _maybeTakeCrumb();
      }

      // Live Tracking watchdog: fire when AlarmClock-scheduled time is reached
      if (_isLiveTrackingActive && !_isAlarmActive) {
        final int nextSendMs = _liveTrackingNextSend.millisecondsSinceEpoch;
        if (nextSendMs > 0 && nextSendMs <= DateTime.now().millisecondsSinceEpoch) {
          _liveTrackingNextSend = DateTime.fromMillisecondsSinceEpoch(0);
          _sendLiveTrackingSMS();
        }
      }

      if (DateTime.now().difference(_lastStopTimestamp).inSeconds < 10) return;
      if (!_isMonitoringInactivity || _isAlarmActive) return;

      final secondsInactive = DateTime.now().difference(_lastMovementTime).inSeconds;
      if (secondsInactive > _inactivityLimitSeconds) {
        print("SYLVIA BACKGROUND: 💤 INACTIVIDAD DETECTADA ($secondsInactive s)");
        _isAlarmActive = true;
        _lanzarAlarma(cause: 'inactivity');
      }
    });
  }

  // ---------------------------------------------------------------------------
  // 3. CARGA DE CONFIGURACIÓN
  // ---------------------------------------------------------------------------

  // Aplica los parámetros del Smart Sentinel del perfil. Único punto de
  // verdad: lo usan setMonitoring (toggle desde la UI) y _loadConfigFromDisk
  // (respawn del servicio) — antes el respawn volvía a los defaults de
  // Trekking aunque el usuario corriera con yellow=10G.
  void _applyProfileConfig(String profileName) {
    final ActivityProfile profile = activityProfileFromName(profileName);
    final ActivityProfileConfig cfg = activityProfileConfigs[profile]!;
    activeProfileName = profile.name;
    _impactDetectionEnabled = cfg.impactDetectionEnabled;
    if (cfg.impactDetectionEnabled) {
      _yellowThreshold = cfg.yellowThreshold;
      _orangeThreshold = cfg.orangeThreshold;
      _settlingSeconds = cfg.settlingSeconds;
      _observationSeconds = cfg.observationSeconds;
      _cvUpperBound = cfg.cvUpperBound;
    }
    _logSentinel("SYLVIA SERVICE: 🎯 Profile=${profile.name} yellow=${_yellowThreshold}G orange=${_orangeThreshold}G obs=${_observationSeconds}s cv=$_cvUpperBound impactOn=$_impactDetectionEnabled");
  }

  Future<void> _loadConfigFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      _recipients = prefs.getStringList(PreferencesService.keyContacts) ?? [];
      _customMessage = prefs.getString(PreferencesService.keySosMessage) ?? "";

      // The texts the UI gave Sylvia last time. Without them a Sylvia started
      // by the boot receiver or the watchdog notified and texted in English
      // until someone opened the app.
      try {
        final String? savedTexts = prefs.getString(PreferencesService.keyServiceTexts);
        if (savedTexts != null && savedTexts.isNotEmpty) {
          (jsonDecode(savedTexts) as Map).forEach((key, value) {
            _texts[key.toString()] = value.toString();
          });
        }
      } catch (e) {
        _logSentinel("SYLVIA BOOT: saved texts unreadable ($e), using English");
      }

      // Restaurar el perfil de actividad: un respawn a mitad de ruta debe
      // volver con los umbrales del usuario, no con los defaults.
      _applyProfileConfig(prefs.getString(PreferencesService.keyActivityProfile) ?? 'trekking');

      bool savedFall = prefs.getBool('fall_detection_enabled') ?? false;
      bool savedInactivity = prefs.getBool('inactivity_monitor_enabled') ?? false;
      _inactivityLimitSeconds = prefs.getInt('inactivity_time') ?? 3600;

      // The inactivity backstop the previous Sylvia left armed, read before
      // anything here arms a new one. If it came due while no Sylvia was
      // running, the alarm is raised below.
      final int backstopDueMs = prefs.getInt(PreferencesService.keyInactivityBackstopDue) ?? 0;
      // Left over from versions whose UI started its own silent alarm from it.
      if (prefs.containsKey('inactivity_alarm_scheduled_for')) {
        await prefs.remove('inactivity_alarm_scheduled_for');
      }
      if (!savedInactivity && backstopDueMs != 0) {
        await prefs.setInt(PreferencesService.keyInactivityBackstopDue, 0);
      }

      // M1: restaurar una pausa en curso que sobreviva a un respawn del servicio.
      final int pausedUntilMs = prefs.getInt('paused_until') ?? 0;
      if (pausedUntilMs > DateTime.now().millisecondsSinceEpoch) {
        _pausedUntil = DateTime.fromMillisecondsSinceEpoch(pausedUntilMs);
        _logSentinel("SYLVIA BOOT: ⏸ Pausa restaurada (${_pausedUntil.difference(DateTime.now()).inMinutes} min restantes)");
      }

      _isLiveTrackingActive = prefs.getBool('live_tracking_enabled') ?? false;
      _liveTrackingIntervalSeconds = (prefs.getInt('live_tracking_interval_minutes') ?? 30) * 60;
      if (_isLiveTrackingActive) {
        final int nextMs = prefs.getInt('live_tracking_next_send') ?? 0;
        _liveTrackingNextSend = DateTime.fromMillisecondsSinceEpoch(nextMs);
        if (nextMs == 0 || nextMs <= DateTime.now().millisecondsSinceEpoch) {
          await _scheduleLiveTrackingAlarm();
        }
        final int shutdownAtMs = prefs.getInt(_liveTrackingShutdownAtKey) ?? 0;
        if (shutdownAtMs > DateTime.now().millisecondsSinceEpoch + 5000) {
          await scheduleShutdownReminderAt(shutdownAtMs);
        }
        _startInactivityChecker();
        print("SYLVIA BOOT: 📍 Live Tracking restaurado.");
      }

      print("SYLVIA BOOT: Contactos: ${_recipients.length}, Fall: $savedFall, Inactivity: $savedInactivity, LiveTracking: $_isLiveTrackingActive");

      // Red de seguridad: si el servicio arranca por cualquier vía sin nada que
      // vigilar (OksigeniaBootReceiver ya gatea el boot, pero el watchdog u otro
      // camino podrían levantarlo), parar ANTES de mostrar "System Ready" para
      // no mantener el wakelock permanente del plugin drenando batería en vacío.
      final bool bootBeacon = prefs.getBool('beacon_active') ?? false;
      final bool bootAlarm = prefs.getBool('is_alarm_active') ?? false;
      final bool bootRetry = prefs.getBool(PreferencesService.keySosRetryActive) ?? false;
      if (!savedFall && !savedInactivity && !_isLiveTrackingActive &&
          !bootBeacon && !bootAlarm && !bootRetry) {
        _logSentinel("SYLVIA BOOT: 🌙 Nada activo al arrancar → deteniendo (no revivir en vacío)");
        try { await flutterLocalNotificationsPlugin.cancelAll(); } catch (_) {}
        service.stopSelf();
        return;
      }

      showReadyNotification();

      // The backstop came due with the service down (killed, and brought back
      // now by the watchdog, by the backstop's own notification opening the
      // app, or by a reboot): the phone was still when the previous Sylvia was
      // last alive, and nobody has been watching since. Starting the clock
      // from zero would give an unconscious user another full limit of
      // waiting. Instead the clock starts almost run out: the sensors get 45 s
      // to see movement, and if they see none the normal inactivity alarm
      // fires, with siren and countdown. The UI used to turn the same kind of
      // mark into an alarm of its own, in silence. Not during a pause, not on
      // top of an alarm being resumed, and not for a mark older than 15
      // minutes (the phone was switched off for hours).
      final bool backstopMissed = savedInactivity &&
          !bootAlarm &&
          !_pausedUntil.isAfter(DateTime.now()) &&
          backstopCameDue(
              dueMs: backstopDueMs, nowMs: DateTime.now().millisecondsSinceEpoch);
      if (backstopMissed) {
        _lastMovementTime = lastMovementAfterMissedBackstop(
            now: DateTime.now(), limitSeconds: _inactivityLimitSeconds);
        _logSentinel("SYLVIA BOOT: ⏰ Inactivity backstop came due "
            "${(DateTime.now().millisecondsSinceEpoch - backstopDueMs) ~/ 1000}s ago with the service down "
            "→ alarm in ${backstopGraceSeconds}s unless the phone moves");
      }

      if (savedFall || savedInactivity) {
        _isMonitoringImpact = savedFall;
        _isMonitoringInactivity = savedInactivity;
        _startSensorListener();
        if (_isMonitoringInactivity) {
          _scheduleInactivityAlarmClock();
        }
      }
      // Always run the inactivity checker so the panic-widget poll fires even
      // when monitoring is off. Internal guards skip inactivity-specific logic.
      _startInactivityChecker();

      // Recuperación de alarma: si Android mató el servicio durante la cuenta
      // atrás, is_alarm_active sobrevive en prefs. La recuperación de la UI no
      // basta — exige que alguien abra la app, y la víctima puede estar
      // inconsciente. Reanudamos la cuenta atrás restante (mínimo 2s para que
      // el isolate termine de arrancar; si ya expiró, envía casi de inmediato).
      if (prefs.getBool('is_alarm_active') ?? false) {
        final int startMs = prefs.getInt('alarm_start_timestamp') ?? 0;
        final int elapsed = startMs > 0
            ? (DateTime.now().millisecondsSinceEpoch - startMs) ~/ 1000
            : 9999;
        _logSentinel("SYLVIA BOOT: 🚨 Alarma activa detectada tras respawn (${elapsed}s transcurridos)");
        final String savedCause = _alarmCause(prefs.getString(PreferencesService.keyAlarmCause));
        // A reboot since the alarm started means someone switched the phone
        // off and on: they are at it, and sending 2 s after the PIN would give
        // them no chance to cancel. Only a service killed by Android resumes.
        final int bootMs = prefs.getInt(PreferencesService.keyLastBootWallMs) ?? 0;
        final bool rebootedSince = startMs > 0 && bootMs > startMs;
        if (rebootedSince) {
          _logSentinel("SYLVIA BOOT: reboot since the alarm started → full countdown");
        }
        if (elapsed <= 120 && !rebootedSince) {
          _lanzarAlarma(resumeCountdown: (30 - elapsed).clamp(2, 30), cause: savedCause);
        } else {
          // The countdown was interrupted long ago or by a reboot (phone
          // switched off, battery gone): sending 2 s after power-on would give
          // nobody a chance to cancel a false alarm. Start a full, audible 30 s
          // countdown instead;
          // _lanzarAlarma rewrites alarm_start_timestamp so the UI shows it too.
          _lanzarAlarma(cause: savedCause);
        }
      }
    } catch (e) {
      _logSentinel("SYLVIA BOOT ERROR: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // 4. LISTENERS DEL SERVICIO
  // ---------------------------------------------------------------------------

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) => service.setAsForegroundService());
    service.on('setAsBackground').listen((event) => service.setAsBackgroundService());

    service.on('stopService').listen((event) async {
      print("SYLVIA: 💀 Recibida orden de apagado.");
      await _clearSosRetry('system stopped');
      _accSub?.cancel();
      _rawAccSub?.cancel();
      _inactivityCheckTimer?.cancel();
      _zombieTimer?.cancel();
      _yellowTimer?.cancel();
      _shieldTimer?.cancel();
      await _cancelInactivityAlarmClock();
      await _cancelLiveTrackingAlarm();
      try { await _detenerSonido(); } catch (_) {}
      try { await flutterLocalNotificationsPlugin.cancelAll(); } catch (_) {}
      if (service is AndroidServiceInstance) {
        try { await service.setAsBackgroundService(); } catch (_) {}
      }
      service.stopSelf();
    });

    service.on('setConfig').listen((event) async {
      if (event == null) return;
      // After the texts saved on disk, or they would overwrite these newer ones.
      await diskConfigLoaded.future.timeout(const Duration(seconds: 5), onTimeout: () {});
      print("SYLVIA SERVICE: Recibiendo configuración...");
      
      if (event.containsKey('recipients')) {
        _recipients = List<String>.from(event['recipients']);
      }
      if (event.containsKey('customMessage')) {
        _customMessage = event['customMessage'] as String;
      }
      if (event.containsKey('texts')) {
        final Map<dynamic, dynamic> rawTexts = event['texts'];
        rawTexts.forEach((key, value) {
          _texts[key.toString()] = value.toString();
        });
        // Kept for the next start without the UI (see _loadConfigFromDisk).
        if (rawTexts.isNotEmpty) {
          SharedPreferences.getInstance()
              .then((p) => p.setString(
                  PreferencesService.keyServiceTexts, jsonEncode(_texts)))
              .catchError((_) => false);
        }
      }
    });

    service.on('setMonitoring').listen((event) async {
      // First what Sylvia restored from disk (see diskConfigLoaded).
      await diskConfigLoaded.future.timeout(const Duration(seconds: 5), onTimeout: () {});
      _logSentinel("SYLVIA SERVICE: 📥 setMonitoring received: active=${event?['active']} profile=${event?['profile']}");
      final prefs = await SharedPreferences.getInstance();
      // What was in force, to know below whether this message changes anything.
      final bool wasImpact = _isMonitoringImpact;
      final bool wasInactivity = _isMonitoringInactivity;
      final int wasLimit = _inactivityLimitSeconds;
      final String wasProfile = activeProfileName;
      _isMonitoringImpact = event?['active'] ?? false;

      if (event != null && event.containsKey('inactivity_limit')) {
         _inactivityLimitSeconds = event['inactivity_limit'];
      } else {
         _inactivityLimitSeconds = prefs.getInt('inactivity_time') ?? 3600;
      }

      if (event != null && event.containsKey('inactivity_enabled')) {
         _isMonitoringInactivity = event['inactivity_enabled'];
      } else {
         _isMonitoringInactivity = prefs.getBool('inactivity_monitor_enabled') ?? false;
      }

      // Activity profile drives Smart Sentinel parameters at runtime. Read from
      // event when present (UI just toggled), fall back to persisted setting.
      final String profileName = (event != null && event.containsKey('profile'))
          ? event['profile'] as String
          : (prefs.getString(PreferencesService.keyActivityProfile) ?? 'trekking');
      _applyProfileConfig(profileName);
      // Fall detection switched off (or a profile without it) in the middle of
      // a yellow observation: the buffer stops filling, so the observation
      // could only end in a full alarm with detection off.
      if (_sentinelYellow && (!_isMonitoringImpact || !_impactDetectionEnabled)) {
        _returnToGreen();
      }

      print("SYLVIA SERVICE: Monitor - Impact: $_isMonitoringImpact, Inactivity: $_isMonitoringInactivity (Limit: $_inactivityLimitSeconds s)");

      // The UI sends this on every start and every return to the foreground,
      // almost always repeating what Sylvia already has. Only a real change
      // restarts the inactivity clock and raises the 4 s shield: before, just
      // opening the app gave the user a fresh hour and blinded detection for
      // four seconds each time.
      final bool changed = wasImpact != _isMonitoringImpact ||
          wasInactivity != _isMonitoringInactivity ||
          wasLimit != _inactivityLimitSeconds ||
          wasProfile != activeProfileName;

      if (_isMonitoringImpact || _isMonitoringInactivity) {
        if (changed) {
          _activarEscudo(segundos: 4);
          _lastMovementTime = DateTime.now();
        }
        _startSensorListener();
        if (changed) {
          if (_isMonitoringInactivity) {
            _scheduleInactivityAlarmClock();
          } else {
            _cancelInactivityAlarmClock();
          }
        }
      } else {
        _accSub?.cancel();
        _accSub = null;
        _rawAccSub?.cancel();
        _rawAccSub = null;
        _cancelInactivityAlarmClock();
        // Sensor apagado: si tampoco hay live-tracking/beacon/alarma, Sylvia no
        // tiene nada que vigilar → parar y liberar el wakelock permanente
        // (antes seguía viva drenando batería con el monitoreo desactivado).
        if (await _stopIfIdle('monitoring toggles off')) return;
      }
      // El checker de 5s NUNCA se cancela aquí: atiende el Smart Beacon, el
      // watchdog de live tracking y el auto-resume de pausas. La lógica de
      // inactividad ya está gateada internamente por _isMonitoringInactivity.
      _startInactivityChecker();
    });

    service.on('setPaused').listen((event) async {
      final int until = event?['until'] ?? 0;
      _pausedUntil = DateTime.fromMillisecondsSinceEpoch(until);
      if (until == 0) {
        // The end of a pause counts as movement, as when it runs out by itself.
        // Done here, before any await, so the 5 s checker never sees "not
        // paused" together with the clock of before the pause. The UI sends
        // setMonitoring right after, but an unchanged setMonitoring no longer
        // restarts the clock: without this, a phone that lay still through the
        // pause would alarm the moment it ended.
        _activarEscudo(segundos: 4);
        _lastMovementTime = DateTime.now();
      }
      // M1: persistir la pausa. Sin esto, si Android mata a Sylvia durante la
      // pausa (p. ej. 1h en coche), el respawn rearmaba los sensores a mitad de
      // pausa y un bache disparaba un falso positivo.
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('paused_until', until);
      } catch (_) {}
      if (until > 0) {
        // Un amarillo en curso no puede sobrevivir a la pausa: con isPaused el
        // buffer se congela, la cancelación por ritmo es imposible y la alarma
        // dispararía en mitad de la pausa que el usuario pidió explícitamente.
        if (_sentinelYellow) _returnToGreen();
        await _cancelInactivityAlarmClock();
        _updatePausedNotification();
        print("SYLVIA: ⏸ Monitorización pausada por ${_pausedUntil.difference(DateTime.now()).inMinutes} min");
      } else {
        _scheduleInactivityAlarmClock();
        print("SYLVIA: ▶ Pausa cancelada desde UI");
      }
    });

    // The UI says why it starts the alarm (a manual SOS, or its own inactivity
    // timer). Without a cause it is an older caller: 'fall', as before.
    service.on('startAlarm').listen(
        (event) => _lanzarAlarma(cause: _alarmCause(event?['cause'])));

    service.on('stopAlarm').listen((event) async {
      _logSentinel("SYLVIA SERVICE: 🛑 Recibida orden de STOP ALARM");

      _lastStopTimestamp = DateTime.now();

      _isAlarmActive = false;
      _returnToGreen();
      _activarEscudo(segundos: 4);
      _zombieTimer?.cancel();
      _stopGpsWarmup(); // A2: cerrar el warmup de GPS al cancelar la alarma
      // Not awaited: the siren below must not wait for the notification plugin.
      _cancelInactivityAlarmClock();

      _lastMovementTime = DateTime.now().add(const Duration(seconds: 15));

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_alarm_active', false);
        await _detenerSonido();
        Vibration.cancel();
        await flutterLocalNotificationsPlugin.cancel(id: alarmNotifId);
        if (_isMonitoringInactivity) _scheduleInactivityAlarmClock();
        if (_isLiveTrackingActive) await _scheduleLiveTrackingAlarm();

        flutterLocalNotificationsPlugin.show(
            id: notificationId,
            title: "Oksigenia SOS",
            body: _texts['statusReady'],
            notificationDetails: const NotificationDetails(
                android: AndroidNotificationDetails(
                    channelId, 'Oksigenia SOS - Active Monitor',
                    icon: 'ic_stat_oksigenia',
                    ongoing: true,
                    importance: Importance.low,
                    priority: Priority.low,
                    onlyAlertOnce: true,
                    playSound: false,
                    enableVibration: false)));
      } catch (e) {
        print("Error stop: $e");
      }
    });

    service.on('setLiveTracking').listen((event) async {
      final bool active = event?['active'] ?? false;
      final int intervalSec = event?['interval_seconds'] ?? 1800;
      final int shutdownSec = event?['shutdown_seconds'] ?? 0;
      _isLiveTrackingActive = active;
      _liveTrackingIntervalSeconds = intervalSec;
      if (active) {
        await _scheduleLiveTrackingAlarm();
        if (shutdownSec > 0) await _scheduleShutdownReminder(shutdownSec);
        _startInactivityChecker(); // ensures the 5s watchdog is running
        print("SYLVIA: 📍 Live Tracking activado. Intervalo: ${intervalSec}s");
      } else {
        await _cancelLiveTrackingAlarm();
        print("SYLVIA: 📍 Live Tracking desactivado.");
        // M4: si el live-tracking era lo único que mantenía viva a Sylvia,
        // soltar el wakelock permanente ya (no esperar al barrido de 5s).
        if (await _stopIfIdle('live tracking off')) return;
      }
    });

    service.on('sendLiveCheckin').listen((event) async {
      await _sendLiveTrackingSMS(isCheckin: true);
    });

    // The UI stops its own accelerometer while it is not on screen, so its
    // inactivity counter knows nothing of that time. When it comes back it
    // asks here; Sylvia's clock is the one that decides the alarm anyway.
    service.on('getInactivityState').listen((event) {
      service.invoke('inactivityState', {
        'elapsedSeconds': DateTime.now().difference(_lastMovementTime).inSeconds,
      });
    });

    service.on('updateNotification').listen((event) async {
      if (event == null) return;
      String status = event['status'] ?? 'active';
      String title = event['title'] ?? 'Oksigenia SOS';
      String content = event['content'] ?? 'Active Monitor';
      const String iconName = 'ic_stat_oksigenia';

      try {
        await flutterLocalNotificationsPlugin.show(
          id: notificationId,
          title: title,
          body: content,
          notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                  channelId, 'Oksigenia SOS - Active Monitor',
                  icon: iconName,
                  ongoing: true,
                  importance: Importance.high,
                  priority: Priority.high,
                  onlyAlertOnce: true,
                  playSound: false,
                  enableVibration: false)),
        );
      } catch (e) {}
    });
  }
  
  try {
    await _loadConfigFromDisk();
  } finally {
    if (!diskConfigLoaded.isCompleted) diskConfigLoaded.complete();
  }
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

// "Resume now" on the pause notification. It runs in an isolate of its own,
// started by the notifications plugin's ActionBroadcastReceiver (declared in
// the manifest; without it the button did nothing). It only leaves a mark in
// prefs: Sylvia's 5 s checker picks it up and ends the pause.
@pragma('vm:entry-point')
void _handleNotificationAction(NotificationResponse details) async {
  if (details.actionId == 'resume_monitoring') {
    // This isolate did not go through main(): make sure the plugins (prefs
    // among them) are registered in it.
    DartPluginRegistrant.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('pause_resume_requested', DateTime.now().millisecondsSinceEpoch);
  }
}