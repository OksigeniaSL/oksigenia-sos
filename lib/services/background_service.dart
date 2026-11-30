import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'dart:math';
import 'dart:typed_data';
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
import '../detector/flight_recorder.dart';
import '../detector/flight_tracker.dart';
import '../detector/shadow_recorder.dart';
import '../detector/smart_sentinel.dart';
import '../logic/activity_profile.dart';
import '../logic/alert_cause.dart';
import '../logic/exit_plan.dart';
import '../utils/beacon_fix.dart';
import '../utils/phone_utils.dart';
import '../utils/sentinel_log.dart';
import 'package:oksigenia_sms/oksigenia_sms.dart';
import 'package:oksigenia_device/oksigenia_device.dart';
import '../utils/geo_links.dart';
import '../utils/inactivity_backstop.dart';
import '../utils/sms_splitter.dart';
import '../utils/sms_text.dart';
import '../utils/sos_message.dart';
import '../utils/sos_sms.dart';
import 'preferences_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Canal nuevo (no 'my_foreground'): el viejo se creó CON sonido y los canales
// son inmutables; no se puede borrar mientras el foreground service lo usa. Un
// id nuevo nace silencioso (playSound:false) sin pelear con el existente.
const String channelId = 'oksigenia_service';
const String alarmChannelId = 'oksigenia_alarm';
// The siren while the alarm screen is not in front. Android 17 mutes what an
// app plays in the background when its service was not started from the app in
// front (after a reboot, or revived by the watchdog): checked on a Pixel 7a on
// 30-11-2026, where it already logs "background playback would be muted" for
// the siren. The system plays a notification's sound, so here the siren is
// this channel's sound, looping (FLAG_INSISTENT) until the notification goes.
// A channel of its own: a channel's sound cannot change once it exists.
const String sirenChannelId = 'oksigenia_siren';
const AndroidNotificationChannel sirenChannel = AndroidNotificationChannel(
  sirenChannelId,
  'Oksigenia SOS Siren',
  description: 'The alarm siren while the alarm screen is not in front',
  importance: Importance.max,
  playSound: true,
  sound: RawResourceAndroidNotificationSound('oksigenia_siren'),
  audioAttributesUsage: AudioAttributesUsage.alarm,
  enableVibration: false,
);
// Notification.FLAG_INSISTENT.
const int _flagInsistent = 4;
const int notificationId = 888;
const int alarmNotifId = 890;
// "Did you land safely?" (issue #14).
const int landingNotifId = 891;
// The exit plan (step 7): "Back at 17:45" in the shade, and "Are you back?"
// with its two actions once the return time has come.
const int planNotifId = 893;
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
  'alertSendingIn': 'Alerting your contacts in',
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
    await androidPlugin?.createNotificationChannel(sirenChannel);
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
  // Smart Sentinel (lib/detector/smart_sentinel.dart): the horizontal-G buffer
  // and the measured sample rate live in it. Its clock is monotonic: a change
  // of the wall clock must not move the warm-up or the raw-peak window.
  final Stopwatch _monoClock = Stopwatch()..start();
  int nowMs() => _monoClock.elapsedMilliseconds;
  final ImpactDetector _detector = ImpactDetector(log: _logSentinel);
  bool _sentinelYellow = false;
  // When the impact under observation happened: a fall alarm's SMS says it.
  DateTime _lastImpactAt = DateTime.fromMillisecondsSinceEpoch(0);
  // The post-SOS beacon is following the person, so the inactivity watch waits
  // (decision 7, see the 5 s checker).
  bool _beaconHoldsInactivity = false;
  // Whether the sensors run at the fall-detection rate (see _startSensorListener).
  bool _sensorRateFast = true;
  // Record mode (lib/detector/shadow_recorder.dart): a 4 G detector that never
  // sounds, for the detector study. On when the person turns it on in settings
  // and the profile detects impacts.
  ShadowRecorder? _shadow;
  bool _shadowEnabled = false;
  String _shadowProfile = '';
  // Record mode in Paragliding (lib/detector/flight_recorder.dart): flight
  // phases from the accelerometer, the barometer and the GPS speed.
  FlightRecorder? _flight;
  // The landing check (issue #14, step 6): on only when the person turns it
  // on in Paragliding. While the question is open, its deadline and when the
  // pilot came to a stop.
  bool _landingCheck = false;
  // The app's alarm screen is in front: the alarm's notification moves to the
  // service channel, without the heads-up that covered the top of the screen.
  bool _alarmScreenInFront = false;
  // When the alarm's countdown ends: the siren notification shows it with
  // Android's own timer, since any update to it would stop the siren.
  DateTime? _alarmDeadline;
  // While an alarm lasts its notification takes the status notification's
  // place (Jujol, 30-11): one notification, not two folded together. The
  // status one is the foreground service's, which Android does not let an app
  // remove, so the alarm is posted under its id (888) and nothing else writes
  // there until the alarm ends; any other post there would also stop the
  // siren, since Android stops a notification's sound when it is updated.
  bool _alarmOnStatus = false;
  AlertCause _alarmCause = AlertCause.fall;
  int _landingTicks = 0;
  AudioPlayer? _chimePlayer;
  int _landingWindowS = PreferencesService.defaultLandingWindowS;
  DateTime? _landingAskUntil;
  DateTime? _landingAt;
  StreamSubscription<BarometerEvent>? _baroSub;
  StreamSubscription<Position>? _flightGpsSub;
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
      } else if (details.actionId == 'plan_back' || details.actionId == 'plan_late30') {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(PreferencesService.keyPlanActionRequested,
            details.actionId == 'plan_back' ? 'back' : 'late30');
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
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(sirenChannel);

  // ---------------------------------------------------------------------------
  // 1. GESTIÓN DE AUDIO ROBUSTA (Crear y Destruir)
  // ---------------------------------------------------------------------------

  // Do Not Disturb in total silence (or a mode that does not let alarms
  // through) leaves the siren mute, the phone still and the screen dark
  // (Enrique's decision of 28-11-2026: the alarm has to make itself noticed).
  // On Android 14 and earlier, with the access granted, Do Not Disturb lets
  // alarms through while the alarm lasts and goes back to what it was; from
  // Android 15 no app can change it, so the torch flashes instead. The SOS SMS
  // leaves either way.
  Timer? _strobeTimer;
  bool _torchOn = false;
  int? _dndLiftedFrom;

  Future<void> _alarmBreaksSilence() async {
    final DndState? dnd = await OksigeniaDevice.dndState();
    if (dnd == null || !dnd.blocksAlarm) return;
    _logSentinel("SYLVIA ALARM: Do Not Disturb blocks the siren (filter ${dnd.filter}, Android SDK ${dnd.sdk})");
    if (dnd.canLift) {
      _dndLiftedFrom = await OksigeniaDevice.liftDnd();
      if (_dndLiftedFrom != null) {
        // Also in prefs: a respawn in the middle of the alarm must still put
        // Do Not Disturb back when it ends.
        try {
          (await SharedPreferences.getInstance()).setInt('dnd_lifted_from', _dndLiftedFrom!);
        } catch (_) {}
        _logSentinel("SYLVIA ALARM: Do Not Disturb set to alarms only while the alarm lasts");
        return;
      }
    }
    _strobeTimer?.cancel();
    _strobeTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _torchOn = !_torchOn;
      OksigeniaDevice.torch(_torchOn);
    });
    _logSentinel("SYLVIA ALARM: torch flashing instead of the siren");
  }

  Future<void> _alarmSilenceEnds() async {
    final bool wasStrobing = _strobeTimer != null;
    _strobeTimer?.cancel();
    _strobeTimer = null;
    if (wasStrobing || _torchOn) {
      _torchOn = false;
      await OksigeniaDevice.torch(false);
    }
    int? previous = _dndLiftedFrom;
    _dndLiftedFrom = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      previous ??= prefs.getInt('dnd_lifted_from');
      if (previous != null) await prefs.remove('dnd_lifted_from');
    } catch (_) {}
    if (previous != null) {
      await OksigeniaDevice.restoreDnd(previous);
      _logSentinel("SYLVIA ALARM: Do Not Disturb back as it was");
    }
  }
  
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
            // false: an alarm-usage sound already plays on the speaker, also
            // with headphones plugged in. audioplayers still calls setMode and
            // setSpeakerphoneOn whenever a context is applied, whatever the
            // values, and Android refuses both without MODIFY_AUDIO_SETTINGS:
            // the warning in the log is harmless (the siren sounds; checked on
            // a Pixel 7a, 28-11-2026) and not worth a permission.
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

  // The app's own siren only; the notification's goes with the notification.
  Future<void> _stopAppSiren() async {
    final player = _audioPlayer;
    _audioPlayer = null;
    try { await player?.stop(); } catch (_) {}
    try { await player?.dispose(); } catch (_) {}
  }

  Future<void> _detenerSonido() async {
    // Every end of an alarm passes here: the torch off, Do Not Disturb back.
    try { await _alarmSilenceEnds(); } catch (_) {}
    // While the alarm screen is not in front, the notification is the siren.
    try { await flutterLocalNotificationsPlugin.cancel(id: alarmNotifId); } catch (_) {}
    await _stopAppSiren();
  }

  // The alarm's and the landing question's notification (Jujol, 29-11): the
  // question alone as title, and the text starts with the time left, since
  // with another app in front (the vario after landing) it is all one sees,
  // and the folded heads-up cut "…your contacts in 0…" before the time. No
  // "tap to answer": tapping it already opens the question. The time as its
  // screen shows it: m:ss for the landing question, seconds for the alarm.
  String _mmss(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  String _answerBody(int secondsLeft, {bool minutes = false}) {
    final int s = secondsLeft < 0 ? 0 : secondsLeft;
    return (_texts['notifAnswerWithin'] ?? "Answer within {time} or I'll alert your contacts.")
        .replaceAll('{time}', minutes ? _mmss(s) : '$s s');
  }

  // The alarm's text, fixed: its countdown is Android's own timer (see
  // _alarmNotifDetails).
  String _alarmBody() => _texts['notifAnswerOrAlert'] ?? "Answer or I'll alert your contacts.";

  String _questionFor(AlertCause cause) => cause == AlertCause.landing
      ? (_texts['landingQuestion'] ?? 'Did you land safely?')
      : (_texts['alarmQuestion'] ?? 'Are you OK?');

  // Loud (alarm channel, heads-up, full screen) until the app's screen is in
  // front; then quiet in the service channel: still in the shade, covering
  // nothing. With [siren] (the alarm, not the landing question) the loud one
  // is also the siren: the siren channel's sound, looping. Android stops a
  // notification's sound at any update to it (checked on a Pixel 7a, Android
  // 17, 30-11-2026), so the alarm's notification is never rewritten, loud or
  // quiet (Jujol, 30-11: one notification wherever it is seen): its countdown
  // is Android's own timer, and the countdown ends on the deadline itself, so
  // the timer shows 00:00, never "-00:01", before "Sending alert…" replaces it.
  // The loud post is an update of the status notification (see _alarmOnStatus):
  // it must alert, or it would neither sound nor come up.
  NotificationDetails _alarmNotifDetails({required bool fullScreen, required Color color, bool siren = false}) {
    final DateTime? deadline = siren ? _alarmDeadline : null;
    final int? leftMs = deadline?.difference(DateTime.now()).inMilliseconds;
    final bool timer = deadline != null && leftMs != null && leftMs > 0;
    return _alarmScreenInFront
        ? NotificationDetails(
            android: AndroidNotificationDetails(channelId, 'Oksigenia SOS - Active Monitor',
                icon: 'ic_stat_oksigenia',
                ongoing: true,
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
                category: AndroidNotificationCategory.alarm,
                color: color,
                playSound: false,
                enableVibration: false,
                when: timer ? deadline.millisecondsSinceEpoch : null,
                usesChronometer: timer,
                chronometerCountDown: timer,
                onlyAlertOnce: true))
        : NotificationDetails(
            android: AndroidNotificationDetails(
                siren ? sirenChannelId : alarmChannelId, siren ? sirenChannel.name : 'Oksigenia SOS Alarm',
                icon: 'ic_stat_oksigenia',
                ongoing: true,
                importance: Importance.max,
                priority: Priority.max,
                fullScreenIntent: fullScreen,
                // Without the alarm category, Do Not Disturb intercepts it and
                // suppresses the full-screen alarm (AOSP ZenModeFiltering).
                category: AndroidNotificationCategory.alarm,
                color: color,
                playSound: siren,
                sound: siren ? sirenChannel.sound : null,
                audioAttributesUsage: siren ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
                additionalFlags: siren ? Int32List.fromList(const [_flagInsistent]) : null,
                when: timer ? deadline.millisecondsSinceEpoch : null,
                usesChronometer: timer,
                chronometerCountDown: timer,
                enableVibration: false,
                onlyAlertOnce: !siren));
  }

  // The landing question's chime, every 15 s until it is answered: short, on
  // the alarm stream like the siren, on a player of its own.
  Future<void> _playLandingChime() async {
    try {
      _chimePlayer ??= AudioPlayer();
      await _chimePlayer!.setAudioContext(AudioContext(
        android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: true,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.alarm,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck),
      ));
      await _chimePlayer!.setVolume(1.0);
      await _chimePlayer!.setReleaseMode(ReleaseMode.stop);
      await _chimePlayer!.play(AssetSource('sounds/pre.mp3'));
    } catch (_) {}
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
    // promise a countdown ("hold to cancel"), and it must not claim there was
    // no movement either: nobody was watching (decision 6, 28-11-2026). It
    // says what is true and a tap opens the app; the restarted Sylvia then
    // watches 45 s before any alarm (lastMovementAfterMissedBackstop).
    final String title = "⚠️ ${_texts['backstopTitle'] ?? 'Oksigenia SOS stopped watching'}";
    final String body = _texts['backstopBody'] ?? 'Android closed the app. Open it to be protected again.';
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

  // The last SMS before the battery dies: Sylvia's own, so it leaves also
  // with the app closed (before, only the UI sent it, and only while alive).
  // Once per discharge: the mark clears when the battery is back over 20 %.
  // Not while charging. Checked once a minute from the 5 s checker. At 8 %, not
  // 5: in the cold the last few percent go in minutes (26-11 study, B4-8).
  DateTime lastBatteryCheck = DateTime.fromMillisecondsSinceEpoch(0);
  bool dyingGaspBusy = false;

  Future<void> maybeDyingGasp() async {
    if (dyingGaspBusy) return;
    final DateTime now = DateTime.now();
    if (now.difference(lastBatteryCheck).inSeconds < 60) return;
    lastBatteryCheck = now;
    dyingGaspBusy = true;
    try {
      // As the status bar shows it (the sticky battery intent): battery_plus
      // reads a fuel-gauge property some phones do not report.
      final battery = await OksigeniaDevice.battery();
      final int level = battery?.percent ?? await _battery.batteryLevel;
      final prefs = await SharedPreferences.getInstance();
      final bool sentAlready = prefs.getBool(PreferencesService.keyDyingGaspSent) ?? false;
      if (level > 20) {
        if (sentAlready) await prefs.setBool(PreferencesService.keyDyingGaspSent, false);
        return;
      }
      if (level > 8 || sentAlready) return;
      if (battery != null) {
        if (battery.charging) return;
      } else {
        final BatteryState state = await _battery.batteryState;
        if (state == BatteryState.charging || state == BatteryState.full) return;
      }

      await prefs.reload();
      final List<String> recipients = prefs.getStringList(PreferencesService.keyContacts) ?? [];
      if (recipients.isEmpty) return;
      _logSentinel("SYLVIA BATTERY: 🪫 $level% → last SMS before the battery dies");

      Position? pos;
      bool posIsStale = false;
      try {
        pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)));
      } catch (_) {
        Position? last;
        try { last = await Geolocator.getLastKnownPosition(); } catch (_) {}
        final Position? crumb = _crumbPos;
        pos = (crumb != null && (last == null || crumb.timestamp.isAfter(last.timestamp)))
            ? crumb
            : last;
        posIsStale = pos != null;
      }
      // It says it is not an SOS, and where the phone last was and when.
      final Position? p = pos;
      final String msg = composeBatterySms(
        t: SmsTexts.fromMap(_texts),
        batteryPct: level,
        now: DateTime.now(),
        fix: p == null
            ? null
            : SmsFix(lat: p.latitude, lon: p.longitude, accuracyM: p.accuracy,
                at: p.timestamp, stale: posIsStale),
      );

      int sent = 0;
      for (final String number in recipients) {
        if (await _sendSmsTracked(normalizePhoneE164(number), msg)) sent++;
      }
      _logSentinel("SYLVIA BATTERY: last SMS sent to $sent of ${recipients.length}");
      // Only marked after a real send: without coverage it tries again next
      // minute, while there is battery left.
      if (sent > 0) await prefs.setBool(PreferencesService.keyDyingGaspSent, true);
    } catch (e) {
      _logSentinel("SYLVIA BATTERY: last SMS failed: $e");
    } finally {
      dyingGaspBusy = false;
    }
  }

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
        msgBody += "\n${locationLines(pos.latitude, pos.longitude)}";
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
  // "Falls and 1 h of inactivity", as the band says it.
  String _readyLine() {
    final int l = _inactivityLimitSeconds;
    final String d = l < 60
        ? "$l s"
        : l < 3600
            ? "${l ~/ 60} min"
            : (l % 3600 == 0 ? "${l ~/ 3600} h" : "${l ~/ 3600} h ${(l % 3600) ~/ 60} min");
    // Empty before the armed modes are known (the boot path paints it early):
    // then the title alone, not "Protected Protected" (Pixel, 29-11).
    if (_isMonitoringImpact && _isMonitoringInactivity) {
      return (_texts['modeFallsAndInactivity'] ?? 'Falls and {time} of inactivity').replaceAll('{time}', d);
    }
    if (_isMonitoringImpact) return _texts['modeFalls'] ?? 'Falls';
    if (_isMonitoringInactivity) return (_texts['modeInactivity'] ?? '{time} of inactivity').replaceAll('{time}', d);
    return '';
  }

  // ── The exit plan (step 7, lib/logic/exit_plan.dart) ──────────────────
  // Sylvia's copy of the running plan, refreshed from prefs by _planTick, so
  // the notifications can paint it without reading prefs.
  DateTime? planBackAt;
  DateTime? planDeadlineAt;
  bool planReminded = false;
  String hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // "Back at 17:45" / "If not, I'll alert your contacts at 18:15"; once the
  // return time has come, "Are you back?" / "Answer before 18:15 or I'll
  // alert your contacts." (DESIGN.md §4).
  (String, String) planNotifTexts({bool? asReminder}) {
    final DateTime back = planBackAt ?? DateTime.now();
    final DateTime deadline = planDeadlineAt ?? DateTime.now();
    if (asReminder ?? planReminded) {
      return (
        _texts['planReminderTitle'] ?? 'Are you back?',
        (_texts['planReminderBody'] ?? "Answer before {time} or I'll alert your contacts.")
            .replaceAll('{time}', hm(deadline)),
      );
    }
    return (
      (_texts['planCardBack'] ?? 'Back at {time}').replaceAll('{time}', hm(back)),
      (_texts['planCardIfNot'] ?? "If not, I'll alert your contacts at {time}")
          .replaceAll('{time}', hm(deadline)),
    );
  }

  // The plan's own notification. Quiet in the shade while it runs (only when
  // something else holds the status notification: alone, the plan is the
  // status notification itself, see showReadyNotification); loud once, as a
  // heads-up with "I'm back" and "+30 min", when the return time comes.
  Future<void> showPlanNotification({bool loud = false}) async {
    final (String title, String body) = planNotifTexts();
    try {
      await flutterLocalNotificationsPlugin.show(
        id: planNotifId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            loud ? alarmChannelId : channelId,
            loud ? 'Oksigenia SOS Alarm' : 'Oksigenia SOS - Active Monitor',
            icon: 'ic_stat_oksigenia',
            color: planReminded ? const Color(0xFFFFB21A) : null,
            ongoing: true,
            onlyAlertOnce: !loud,
            importance: loud ? Importance.max : Importance.low,
            priority: loud ? Priority.max : Priority.low,
            playSound: loud,
            enableVibration: loud,
            actions: planReminded
                ? [
                    AndroidNotificationAction('plan_back', _texts['planBack'] ?? "I'm back",
                        showsUserInterface: false, cancelNotification: false),
                    AndroidNotificationAction('plan_late30', _texts['planLate30'] ?? '+30 min',
                        showsUserInterface: false, cancelNotification: false),
                  ]
                : null,
          ),
        ),
      );
    } catch (_) {}
  }

  // An SOS left (any cause, not a test): it supersedes the plan, whose
  // deadline would only send a second one. The beacon carries on from here.
  Future<void> endPlanAfterSos() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      final bool had = (p.getBool(PreferencesService.keyPlanActive) ?? false) ||
          (p.getBool(PreferencesService.keyPlanSmsRetryActive) ?? false);
      if (!had) return;
      for (final k in PreferencesService.planKeys) {
        await p.remove(k);
      }
      await PreferencesService.clearPlanSmsQueue(p);
      planBackAt = null;
      planDeadlineAt = null;
      planReminded = false;
      await flutterLocalNotificationsPlugin.cancel(id: planNotifId);
      _logSentinel("SYLVIA PLAN: ended by the SOS");
    } catch (_) {}
  }

  void showReadyNotification() {
    if (_alarmOnStatus) return;
    // Nothing watching but the plan: the plan is the status notification.
    // Always "Back at 17:45": the question, once due, goes in the plan's own
    // heads-up with its two actions, not twice (Pixel, 29-11).
    if (!_isMonitoringImpact && !_isMonitoringInactivity && planBackAt != null) {
      final (String title, String body) = planNotifTexts(asReminder: false);
      try {
        flutterLocalNotificationsPlugin.show(
            id: notificationId,
            title: title,
            body: body,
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
      return;
    }
    try {
      flutterLocalNotificationsPlugin.show(
          id: notificationId,
          title: _texts['bandProtected'] ?? "Oksigenia SOS",
          body: _readyLine().isEmpty ? null : _readyLine(),
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                  channelId, 'Oksigenia SOS - Active Monitor',
                  icon: 'ic_stat_oksigenia',
                  color: Color(0xFF2FD26B),
                  ongoing: true,
                  importance: Importance.low,
                  priority: Priority.low,
                  onlyAlertOnce: true,
                  playSound: false,
                  enableVibration: false)));
    } catch (_) {}
  }

  void _updatePausedNotification() {
    if (_alarmOnStatus) return;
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
      title: _texts['bandPaused'] ?? pauseLabel,
      body: resumesIn,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId, 'Oksigenia SOS',
          icon: 'ic_stat_oksigenia',
          color: const Color(0xFF7CC6FF),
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
      // The same list the Kotlin watchdog and boot receiver read: stopping
      // while any of these is true would only have Android start it again.
      for (final key in PreferencesService.armedKeys) {
        if (prefs.getBool(key) ?? false) return true;
      }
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
    _baroSub?.cancel(); _baroSub = null; // record mode in Paragliding
    _flightGpsSub?.cancel(); _flightGpsSub = null;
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
    } catch (e) {
      print("SYLVIA ERROR: GPS Falló ($e). Enviando sin loc.");
    }

    // What the contact reads (decision 4): the cause and when it happened, the
    // person's own note, the position in words and links, and what to do. The
    // cause and the time come from prefs, so a retry hours later or a respawn
    // still says the right ones.
    final prefs = await SharedPreferences.getInstance();
    final AlertCause cause = AlertCause.parse(prefs.getString(PreferencesService.keyAlarmCause));
    final int eventMs = prefs.getInt(PreferencesService.keySosEventMs) ?? 0;
    final DateTime now = DateTime.now();
    final Position? p = sosPos;
    final String msgBody = composeSosSms(
      t: SmsTexts.fromMap(_texts),
      cause: cause,
      eventAt: eventMs > 0 ? DateTime.fromMillisecondsSinceEpoch(eventMs) : now,
      now: now,
      note: _customMessage,
      fix: p == null
          ? null
          : SmsFix(
              lat: p.latitude,
              lon: p.longitude,
              accuracyM: p.accuracy,
              altitudeM: p.altitude,
              at: p.timestamp,
              stale: posIsStale),
      batteryPct: batteryLevel,
      test: prefs.getBool(PreferencesService.keySosEventTest) ?? false,
    );
    return (msgBody, sosPos);
  }

  // The 30 s test limit ends with its first SOS (decision 3): back to 1 h, in
  // prefs and in the UI, with the backstop re-armed for it.
  Future<void> _endInactivityTest() async {
    const int normal = 3600;
    _inactivityLimitSeconds = normal;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('inactivity_time', normal);
    } catch (_) {}
    service.invoke('inactivityLimitChanged', {'seconds': normal});
    _logSentinel("SYLVIA SERVICE: test inactivity limit over: back to ${normal ~/ 60} min");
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
    // The position this SOS carries, for the sent screen (large type).
    if (sosPos != null) {
      try {
        await PreferencesService.saveSosFix(await SharedPreferences.getInstance(),
            lat: sosPos.latitude, lon: sosPos.longitude, accuracyM: sosPos.accuracy,
            fixMs: sosPos.timestamp.millisecondsSinceEpoch, altitudeM: sosPos.altitude);
      } catch (_) {}
    }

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

    // A test SOS (decision 3) arms no beacon, and the test limit goes back to
    // 1 h right away, so no real emergency ever leaves marked as a test.
    bool isTest = false;
    try {
      isTest = (await SharedPreferences.getInstance())
              .getBool(PreferencesService.keySosEventTest) ?? false;
    } catch (_) {}
    if (isTest) await _endInactivityTest();

    if (sentCount > 0 && !isTest) {
      await endPlanAfterSos();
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
        if (!_alarmOnStatus) {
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
        }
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
        await endPlanAfterSos();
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
        if (!_alarmOnStatus) {
          flutterLocalNotificationsPlugin.show(
            id: notificationId,
            title: sentTitle(reached, total),
            body: still.isEmpty ? _texts['statusReady'] : _texts['statusSendRetrying'],
            notificationDetails: const NotificationDetails(
                android: AndroidNotificationDetails(channelId, 'Oksigenia SOS',
                    icon: 'ic_stat_oksigenia', importance: Importance.high)),
          );
        }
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
        String msg = "$header\n${locationLines(origin.latitude, origin.longitude)}";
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
      msg += "\n${locationLines(moved.latitude, moved.longitude)}";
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
  // cause (lib/logic/alert_cause.dart): it names the alarm in the notification
  // and travels to the UI by name.
  Future<void> _lanzarAlarma({int? resumeCountdown, AlertCause cause = AlertCause.fall}) async {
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
    _alarmCause = cause;
    _alarmScreenInFront = false;
    // A2: calentar el GPS ya — la cuenta atrás de 30s es la ventana de warmup.
    _startGpsWarmup();
    _writeWidgetState('red');
    // Not awaited: nothing on the way to the countdown may wait for it.
    _cancelInactivityAlarmClock();
    // Pause live tracking during SOS — watchdog checks _isAlarmActive
    if (_isLiveTrackingActive) {
      print("SYLVIA: 📍 Live Tracking paused during SOS");
    }

    // Do Not Disturb first, before the notification: if it can be lifted, the
    // full-screen alarm then gets through and lights the screen. Bounded, so a
    // stuck platform call never holds the countdown back.
    try {
      await _alarmBreaksSilence().timeout(const Duration(milliseconds: 800));
    } catch (_) {}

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
        await prefs.setString(PreferencesService.keyAlarmCause, cause.name);
        // What the SMS will give as the time: the impact (if it was within the
        // last few minutes), the last movement, or now for a manual SOS.
        final DateTime now = DateTime.now();
        final DateTime eventAt = switch (cause) {
          AlertCause.fall => now.difference(_lastImpactAt).inMinutes < 10 ? _lastImpactAt : now,
          AlertCause.inactivity => _lastMovementTime,
          AlertCause.manual => now,
          AlertCause.landing => _landingAt ?? now,
          // "I planned to be back by 18:00": the return time, not the deadline.
          AlertCause.overdue => planBackAt ?? now,
        };
        await prefs.setInt(PreferencesService.keySosEventMs, eventAt.millisecondsSinceEpoch);
        await prefs.setBool(PreferencesService.keySosEventTest,
            cause == AlertCause.inactivity &&
                _inactivityLimitSeconds <= PreferencesService.testInactivitySeconds);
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
      // In the status notification's place (see _alarmOnStatus); the loud post
      // alerts even though it is an update. The old separate one (890) goes,
      // in case an older version left it.
      _alarmDeadline = DateTime.now().add(Duration(seconds: resumeCountdown ?? 30));
      _alarmOnStatus = true;
      await flutterLocalNotificationsPlugin.cancel(id: alarmNotifId);
      await flutterLocalNotificationsPlugin.show(
        id: notificationId,
        title: _questionFor(cause),
        body: _alarmBody(),
        notificationDetails: _alarmNotifDetails(fullScreen: true, color: const Color(0xFFD7261E), siren: true),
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
      service.invoke("onAlarmTriggered", {"cause": cause.name});
    } catch (e) {
      print("SYLVIA: ❌ onAlarmTriggered: $e");
    }

    try {
      // The app plays the siren only while its alarm screen is in front;
      // until then the notification above is the siren (see sirenChannel).
      if (_alarmScreenInFront) await _reproducirSonidoAlarma();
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

      // Counted from the deadline, not tick by tick: it ends on the deadline
      // itself (within the second), as Android's timer in the notification
      // does, however late the ticks come.
      final DateTime? deadline = _alarmDeadline;
      _zombieCountdown = deadline != null
          ? (deadline.difference(DateTime.now()).inMilliseconds / 1000).ceil()
          : _zombieCountdown - 1;
      // The notification is not rewritten: Android's timer counts down.

      if (_zombieCountdown <= 0) {
        timer.cancel();
        try { await _detenerSonido(); } catch (_) {}
        Vibration.cancel();
        // From the alarm to the SOS (Jujol, 30-11): the status notification,
        // which the alarm held, says it is sending (that update also stops the
        // system's siren), until it says how it went.
        _alarmOnStatus = false;
        try {
          await flutterLocalNotificationsPlugin.show(
            id: notificationId,
            title: _texts['alarmSendingNow'] ?? 'Sending alert…',
            body: null,
            notificationDetails: const NotificationDetails(
                android: AndroidNotificationDetails(
                    channelId, 'Oksigenia SOS',
                    icon: 'ic_stat_oksigenia',
                    ongoing: true,
                    importance: Importance.high,
                    color: Color(0xFFD7261E),
                    category: AndroidNotificationCategory.alarm)),
          );
        } catch (_) {}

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
    _detector.clearBuffer();
    _writeWidgetState('green');
    if (wasYellow) service.invoke("sentinelGreen");
  }

  // The observation after an impact: SentinelObservation decides, one step
  // every 2 s; the service paints the widget, tells the UI and raises the alarm.
  void _enterYellowState() {
    if (_sentinelYellow || _isAlarmActive) return;
    _lastImpactAt = DateTime.now();
    final SentinelObservation observation = SentinelObservation(
      totalSeconds: _observationSeconds,
      settlingSeconds: _settlingSeconds,
      log: _logSentinel,
    );
    _logSentinel("SYLVIA SERVICE: 🟡 Impacto detectado. Análisis Smart Sentinel (${observation.countdown} s)...");
    _sentinelYellow = true;
    _writeWidgetState('yellow');
    service.invoke("sentinelYellow");

    _yellowTimer?.cancel();
    _yellowTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      final ObservationStep step = observation.step(() => isRhythmicMovement(
          _detector.gBuffer, _detector.measuredHz, _cvUpperBound, _logSentinel));
      if (observation.orangeNow) {
        _writeWidgetState('orange');
        service.invoke("sentinelOrange");
      }

      switch (step) {
        case ObservationStep.watching:
          return;
        case ObservationStep.walkedAway:
          _returnToGreen();
          timer.cancel();
          return;
        case ObservationStep.expired:
          timer.cancel();
          if (!_isAlarmActive) {
            _logSentinel("SYLVIA SERVICE: 🔴 Sin movimiento sostenido tras ${observation.totalSeconds}s. ACTIVANDO ALARMA.");
            // Limpieza manual en vez de _returnToGreen(): ese método emite
            // sentinelGreen y escribe el widget en verde — UI y widget dirían
            // "todo bien" un instante antes del rojo.
            _isAlarmActive = true;
            _sentinelYellow = false;
            _detector.clearBuffer();
            _lanzarAlarma();
          } else {
            _returnToGreen();
          }
      }
    });
  }

  // Whether fall (impact) detection is armed: the switch on and a profile that
  // detects impacts. The one place that decides it; the sensor rate, the
  // detector and the observation all ask here. The flight phase of
  // Paragliding (step 6 of the work order) will be added here too.
  bool impactDetectionArmed() => _isMonitoringImpact && _impactDetectionEnabled;

  // Record mode in Paragliding: the flight phases need the walking check, so
  // the sensors run at the full rate there too.
  // The landing check needs the same flight phases.
  bool flightRecordWanted() =>
      (_shadowEnabled || _landingCheck) && activeProfileName == 'paragliding';

  void _readLandingSettings(SharedPreferences prefs) {
    _landingCheck = prefs.getBool(PreferencesService.keyLandingCheck) ?? false;
    _landingWindowS =
        prefs.getInt(PreferencesService.keyLandingWindowS) ?? PreferencesService.defaultLandingWindowS;
  }

  void _startSensorListener() {
    if (_accSub != null) return;
    // Fall detection needs ~50 Hz and the raw stream (it confirms impacts).
    // With only inactivity to watch (profiles without impact detection, or
    // falls switched off) movement is all that counts: ~5 Hz and no raw
    // stream, a tenth of the events the service handled before.
    final bool fast = impactDetectionArmed() || flightRecordWanted();
    _sensorRateFast = fast;
    _logSentinel("SYLVIA SERVICE: Iniciando escucha de sensores... (${fast ? '~50 Hz' : '~5 Hz, solo inactividad'})");
    _lastRawSample = DateTime.now();
    _lastUserSample = DateTime.now();
    if (fast) {
      _detector.reset(nowMs());
    } else {
      // The same ~10 s bias filter and ~4 s warm-up at a tenth of the rate.
      _detector.reset(nowMs(), biasAlpha: 0.98, warmupSamples: 20);
    }

    _rawAccSub?.cancel();
    _rawAccSub = null;
    if (fast) {
      _rawAccSub = accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
          .listen((e) {
        _lastRawSample = DateTime.now(); // A1: liveness para el watchdog de 5s
        _detector.onRaw(e.x, e.y, e.z, nowMs());
        _shadow?.onRaw(e.x, e.y, e.z, nowMs());
        _flight?.onRaw(e.x, e.y, e.z, nowMs());
      }, onError: (err) {
        // A1: sin esto, un error de plataforma cancelaba la suscripción en
        // silencio y la corroboración raw quedaba congelada, convirtiendo TODO
        // impacto futuro en "fantasma". El watchdog de 5s detecta el mutismo y
        // resuscribe.
        _logSentinel("SYLVIA SENSOR: ❌ stream RAW error: $err");
      });
    }

    _accSub = userAccelerometerEventStream(
            samplingPeriod: fast ? SensorInterval.gameInterval : SensorInterval.normalInterval)
        .listen((event) {
      _lastUserSample = DateTime.now(); // A1: liveness para el watchdog de 5s

      final bool isPaused = _pausedUntil.isAfter(DateTime.now());
      // Record mode sees the same samples; it stops while an alarm runs, in the
      // 10 s after a cancel and during a pause, as the real detector does.
      final bool recordBlocked = _isAlarmActive ||
          isPaused ||
          DateTime.now().difference(_lastStopTimestamp).inSeconds < 10;
      _shadow?.onLinear(event.x, event.y, event.z, nowMs(), blocked: recordBlocked);
      _flight?.onLinear(event.x, event.y, event.z, nowMs(), blocked: recordBlocked);
      final LinearOutcome? out = _detector.onLinear(
        event.x, event.y, event.z, nowMs(),
        // The 10 s after a cancel, an alarm in course, the 3 s shield.
        blocked: DateTime.now().difference(_lastStopTimestamp).inSeconds < 10 ||
            _isAlarmActive ||
            _sensorCooldown,
        detecting: impactDetectionArmed() && !isPaused,
        observing: _sentinelYellow || _isAlarmActive,
        yellowThreshold: _yellowThreshold,
        orangeThreshold: _orangeThreshold,
      );
      if (out == null) return; // blocked or warming up
      if (out.impact) {
        _activarEscudo(segundos: 3);
        _enterYellowState();
      }
      final double instantG = out.instantG;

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

  // Starts the sensors, or restarts them when what is armed now needs the
  // other rate (falls switched on or off, a profile with or without impact
  // detection).
  void _ensureSensorListener() {
    final bool wantFast = impactDetectionArmed() || flightRecordWanted();
    if (_accSub != null && _sensorRateFast != wantFast) {
      _accSub?.cancel(); _accSub = null;
      _rawAccSub?.cancel(); _rawAccSub = null;
    }
    _startSensorListener();
  }

  // Writes one record-mode file to shadow/ and keeps the folder under ~25 MB,
  // the oldest out first. [what] goes after the time and the profile.
  Future<void> _saveShadowFile(String what, String content, {DateTime? at}) async {
    try {
      Directory? base = await getExternalStorageDirectory();
      base ??= await getApplicationDocumentsDirectory();
      final Directory dir = Directory('${base.path}/shadow');
      await dir.create(recursive: true);
      final DateTime when = at ?? DateTime.now();
      String two(int v) => v.toString().padLeft(2, '0');
      final String stamp = '${when.year}${two(when.month)}${two(when.day)}-'
          '${two(when.hour)}${two(when.minute)}${two(when.second)}';
      final String name = '${stamp}_${activeProfileName}_$what.csv';
      await File('${dir.path}/$name').writeAsString(content);
      final List<File> files = dir.listSync().whereType<File>().toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      int total = files.fold(0, (sum, f) => sum + f.lengthSync());
      while (total > 25 * 1024 * 1024 && files.length > 1) {
        final File oldest = files.removeAt(0);
        total -= oldest.lengthSync();
        oldest.deleteSync();
      }
      _logSentinel("SYLVIA SHADOW: saved shadow/$name");
    } catch (e) {
      _logSentinel("SYLVIA SHADOW: could not save the recording: $e");
    }
  }

  Future<void> _saveShadowRecording(ShadowRecording rec) => _saveShadowFile(
      '${rec.impactG.toStringAsFixed(1)}G_${rec.outcome.name}', rec.toCsv(),
      // Wall-clock time of the impact, for the file name.
      at: DateTime.now().subtract(Duration(milliseconds: nowMs() - rec.impactAtMs)));

  // ---------------------------------------------------------------------------
  // "Did you land safely?" (issue #14, step 6). The pilot has _landingWindowS
  // to answer (5 min by default: 3-4 to reach the phone after landing);
  // walking off answers it, flying again withdraws it, and no answer leads
  // into the normal 30 s alarm, as any other cause.
  // ---------------------------------------------------------------------------
  void _vibrateLandingAsk() {
    try { Vibration.vibrate(pattern: [0, 700, 300, 700, 300, 700]); } catch (_) {}
  }

  Future<void> _showLandingAsk({bool first = false}) async {
    final DateTime? until = _landingAskUntil;
    if (until == null) return;
    try {
      await flutterLocalNotificationsPlugin.show(
        id: landingNotifId,
        title: _questionFor(AlertCause.landing),
        body: _answerBody(until.difference(DateTime.now()).inSeconds, minutes: true),
        notificationDetails: _alarmNotifDetails(fullScreen: first, color: const Color(0xFFFFB21A)),
      );
    } catch (e) {
      _logSentinel("SYLVIA FLIGHT: landing question notification failed: $e");
    }
  }

  void _openLandingAsk(DateTime landedAt, DateTime until) {
    _landingAt = landedAt;
    _landingAskUntil = until;
    SharedPreferences.getInstance().then((p) async {
      await p.setInt(PreferencesService.keyLandingAskUntil, until.millisecondsSinceEpoch);
      await p.setInt(PreferencesService.keyLandingAtMs, landedAt.millisecondsSinceEpoch);
    }).catchError((_) {});
    _alarmScreenInFront = false;
    _landingTicks = 0;
    _showLandingAsk(first: true);
    _vibrateLandingAsk();
    _playLandingChime();
    service.invoke('onLandingAsk', {
      'untilMs': until.millisecondsSinceEpoch,
      'windowS': _landingWindowS,
    });
  }

  void _onLandingAsk(LandingVerdict verdict, int landedAtMs) {
    if (!_landingCheck || _isAlarmActive || _pausedUntil.isAfter(DateTime.now())) {
      _flight?.endAsk(nowMs());
      return;
    }
    final DateTime now = DateTime.now();
    _logSentinel("SYLVIA FLIGHT: asking \"did you land safely?\" (${verdict.name}), "
        "${_landingWindowS}s to answer");
    _openLandingAsk(now.subtract(Duration(milliseconds: nowMs() - landedAtMs)),
        now.add(Duration(seconds: _landingWindowS)));
  }

  void _endLandingAsk(String reason, {bool tellTracker = true}) {
    if (_landingAskUntil == null) return;
    _landingAskUntil = null;
    if (tellTracker) _flight?.endAsk(nowMs());
    _logSentinel("SYLVIA FLIGHT: landing question closed ($reason)");
    try { flutterLocalNotificationsPlugin.cancel(id: landingNotifId); } catch (_) {}
    try { Vibration.cancel(); } catch (_) {}
    SharedPreferences.getInstance()
        .then((p) => p.remove(PreferencesService.keyLandingAskUntil))
        .catchError((_) => false);
    service.invoke('onLandingAskEnded', {'reason': reason});
  }

  void _stopFlightRecord() {
    _baroSub?.cancel();
    _baroSub = null;
    _flightGpsSub?.cancel();
    _flightGpsSub = null;
    if (_flight != null) _logSentinel("SYLVIA FLIGHT: flight phases off");
    _flight = null;
    _endLandingAsk('flight phases off', tellTracker: false);
  }

  void _startFlightRecord() {
    if (_flight != null) {
      _flight!.askEnabled = _landingCheck;
      return;
    }
    final FlightRecorder flight = FlightRecorder(
      log: _logSentinel,
      // Traces only in record mode: the landing check alone keeps no files.
      onTrace: (name, csv) {
        if (_shadowEnabled) _saveShadowFile(name, csv);
      },
      onAsk: _onLandingAsk,
      onAskEnded: (reason) => _endLandingAsk(reason, tellTracker: false),
    )
      ..reset(nowMs())
      ..askEnabled = _landingCheck;
    _flight = flight;
    _logSentinel("SYLVIA FLIGHT: flight phases on (paragliding, "
        "${_landingCheck ? 'landing check on, ${_landingWindowS}s to answer' : 'record only, never sounds'})");
    _baroSub = barometerEventStream(samplingPeriod: SensorInterval.normalInterval).listen(
        (e) => _flight?.onPressure(e.pressure, nowMs()),
        onError: (err) {
      // No barometer: GPS speed alone tells take-off and landing.
      _logSentinel("SYLVIA FLIGHT: no barometer ($err), GPS speed only");
      _baroSub?.cancel();
      _baroSub = null;
    }, cancelOnError: true);
    try {
      _flightGpsSub = Geolocator.getPositionStream(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
          forceLocationManager: true,
          intervalDuration: const Duration(seconds: 2),
        ),
      ).listen((p) => _flight?.onGps(p.speed, p.accuracy, nowMs()), onError: (_) {});
    } catch (_) {}
  }

  // Starts, refreshes or stops record mode for what is armed now. A new
  // profile brings its own observation time and rhythm bound; the shadow
  // threshold stays at 4 G.
  void _configureShadow() {
    // Paragliding: flight phases, while the sensors run (inactivity armed).
    if (flightRecordWanted() && _accSub != null) {
      _startFlightRecord();
    } else {
      _stopFlightRecord();
    }
    final bool want = _shadowEnabled && impactDetectionArmed();
    if (!want) {
      if (_shadow != null) _logSentinel("SYLVIA SHADOW: record mode off");
      _shadow = null;
      _shadowProfile = '';
      return;
    }
    if (_shadow != null && _shadowProfile == activeProfileName) return;
    _shadowProfile = activeProfileName;
    _shadow = ShadowRecorder(
      log: _logSentinel,
      onRecording: (rec) => _saveShadowRecording(rec),
      observationSeconds: _observationSeconds,
      settlingSeconds: _settlingSeconds,
      cvUpperBound: _cvUpperBound,
    )..reset(nowMs());
    _logSentinel("SYLVIA SHADOW: record mode on ($activeProfileName, 4.0G, never sounds)");
  }

  // ── The exit plan, kept by Sylvia (step 7) ──────────────────────────────
  bool planTickBusy = false;
  bool planSmsBusy = false;

  // Sends the plan's [body] to [numbers]; those it does not reach go to the
  // plan's queue, replacing any earlier SMS of the plan. Returns the reached.
  Future<List<String>> sendPlanSms(List<String> numbers, String body, String kind) async {
    final reached = <String>[];
    final missed = <String>[];
    for (final n in numbers) {
      if (await _sendSmsTracked(normalizePhoneE164(n), body)) {
        reached.add(n);
      } else {
        missed.add(n);
      }
    }
    try {
      final p = await SharedPreferences.getInstance();
      if (missed.isEmpty) {
        await PreferencesService.clearPlanSmsQueue(p);
      } else {
        await PreferencesService.queuePlanSms(p, missed, body, kind);
      }
    } catch (_) {}
    _logSentinel("SYLVIA PLAN: '$kind' SMS reached ${reached.length} of ${numbers.length}");
    return reached;
  }

  // The plan's notification after a change, or none once it is over.
  Future<void> repaintPlan() async {
    if (planBackAt == null) {
      try { await flutterLocalNotificationsPlugin.cancel(id: planNotifId); } catch (_) {}
      showReadyNotification();
    } else if (planReminded || _isMonitoringImpact || _isMonitoringInactivity) {
      await showPlanNotification();
    } else {
      try { await flutterLocalNotificationsPlugin.cancel(id: planNotifId); } catch (_) {}
      showReadyNotification();
    }
  }

  // "I'm back" from the reminder: the contacts who got the plan hear it is
  // over (one still waiting for the plan never knew of it), and it ends.
  Future<void> planBackFromNotification(SharedPreferences p) async {
    final List<String> reached = p.getStringList(PreferencesService.keyPlanReached) ?? [];
    for (final k in PreferencesService.planKeys) {
      await p.remove(k);
    }
    await PreferencesService.clearPlanSmsQueue(p);
    planBackAt = null;
    planDeadlineAt = null;
    planReminded = false;
    await repaintPlan();
    _logSentinel("SYLVIA PLAN: I'm back (from the notification)");
    if (reached.isNotEmpty) {
      await sendPlanSms(reached, composePlanBackSms(PlanSmsTexts.fromMap(_texts)), 'back');
    }
    await _stopIfIdle('plan over');
  }

  // "+30 min" from the reminder: both times move, the margin stays, and
  // every contact of the plan gets the new times (the SMS says it all, so it
  // also reaches one the first SMS never did).
  Future<void> planLateFromNotification(SharedPreferences p, int minutes) async {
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
    planBackAt = newBack;
    planDeadlineAt = newDeadline;
    planReminded = false;
    await repaintPlan();
    _logSentinel("SYLVIA PLAN: late +$minutes min → back ${hm(newBack)}, deadline ${hm(newDeadline)}");
    final List<String> to = p.getStringList(PreferencesService.keyPlanRecipients) ?? [];
    final String body = composePlanLateSms(
        t: PlanSmsTexts.fromMap(_texts),
        back: newBack,
        deadline: newDeadline,
        number: p.getString(PreferencesService.keyPlanNumber) ?? '112');
    final List<String> got = await sendPlanSms(to, body, 'late');
    final Set<String> reached = {...(p.getStringList(PreferencesService.keyPlanReached) ?? []), ...got};
    await p.setStringList(PreferencesService.keyPlanReached, reached.toList());
  }

  // The plan's SMS that did not leave, every 2 min for up to 4 h. A plan SMS
  // that reaches a contact late still counts: they have the plan now.
  Future<void> planSmsRetryTick() async {
    if (planSmsBusy || _isAlarmActive) return;
    planSmsBusy = true;
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      if (!(p.getBool(PreferencesService.keyPlanSmsRetryActive) ?? false)) return;
      final List<String> numbers = p.getStringList(PreferencesService.keyPlanSmsRetryNumbers) ?? [];
      final String body = p.getString(PreferencesService.keyPlanSmsRetryBody) ?? '';
      final String kind = p.getString(PreferencesService.keyPlanSmsRetryKind) ?? 'start';
      final int now = DateTime.now().millisecondsSinceEpoch;
      if (numbers.isEmpty || body.isEmpty || now > (p.getInt(PreferencesService.keyPlanSmsRetryUntil) ?? 0)) {
        if (numbers.isNotEmpty) {
          _logSentinel("SYLVIA PLAN: ⌛ '$kind' SMS never reached ${numbers.length} contact(s)");
        }
        await PreferencesService.clearPlanSmsQueue(p);
        if (!(p.getBool(PreferencesService.keyPlanActive) ?? false)) await _stopIfIdle('plan SMS queue over');
        return;
      }
      if (now < (p.getInt(PreferencesService.keyPlanSmsRetryNext) ?? 0)) return;
      final still = <String>[];
      final got = <String>[];
      for (final n in numbers) {
        if (await _sendSmsTracked(normalizePhoneE164(n), body)) {
          got.add(n);
        } else {
          still.add(n);
        }
      }
      if (got.isNotEmpty && kind != 'back') {
        final Set<String> reached = {...(p.getStringList(PreferencesService.keyPlanReached) ?? []), ...got};
        await p.setStringList(PreferencesService.keyPlanReached, reached.toList());
      }
      if (still.isEmpty) {
        await PreferencesService.clearPlanSmsQueue(p);
      } else {
        await p.setStringList(PreferencesService.keyPlanSmsRetryNumbers, still);
        await p.setInt(PreferencesService.keyPlanSmsRetryNext, now + 2 * 60 * 1000);
      }
      _logSentinel("SYLVIA PLAN: 🔁 '$kind' SMS retry reached ${got.length}, ${still.length} still waiting");
      if (still.isEmpty && !(p.getBool(PreferencesService.keyPlanActive) ?? false)) {
        await _stopIfIdle('plan SMS delivered');
      }
    } catch (e) {
      _logSentinel("SYLVIA PLAN: retry error $e");
    } finally {
      planSmsBusy = false;
    }
  }

  // The plan, every 5 s: the actions of its notification, "Are you back?" at
  // the return time, and at the deadline the alarm, with its 30 s before the
  // SOS. Like the beacon, a pause does not hold it back.
  Future<void> planTick() async {
    if (planTickBusy) return;
    planTickBusy = true;
    try {
      final p = await SharedPreferences.getInstance();
      await p.reload();
      final bool active = p.getBool(PreferencesService.keyPlanActive) ?? false;
      final String action = p.getString(PreferencesService.keyPlanActionRequested) ?? '';
      if (action.isNotEmpty) {
        await p.remove(PreferencesService.keyPlanActionRequested);
        if (active && !_isAlarmActive) {
          if (action == 'back') {
            await planBackFromNotification(p);
            return;
          }
          if (action == 'late30') {
            await planLateFromNotification(p, 30);
            return;
          }
        }
      }
      if (!active) {
        // Ended from the UI ("I'm back", an SOS): drop what is painted.
        if (planBackAt != null) {
          planBackAt = null;
          planDeadlineAt = null;
          planReminded = false;
          await repaintPlan();
        }
        return;
      }
      final DateTime back = DateTime.fromMillisecondsSinceEpoch(p.getInt(PreferencesService.keyPlanReturnMs) ?? 0);
      final DateTime deadline =
          DateTime.fromMillisecondsSinceEpoch(p.getInt(PreferencesService.keyPlanDeadlineMs) ?? 0);
      final bool reminded = p.getBool(PreferencesService.keyPlanReminded) ?? false;
      final bool changed = planBackAt != back || planDeadlineAt != deadline || planReminded != reminded;
      planBackAt = back;
      planDeadlineAt = deadline;
      planReminded = reminded;
      if (_isAlarmActive) return;
      switch (planStepAt(now: DateTime.now(), back: back, deadline: deadline, reminded: reminded)) {
        case PlanStep.alarm:
          _logSentinel("SYLVIA PLAN: deadline ${hm(deadline)} passed and not back → alarm");
          _isAlarmActive = true;
          _lanzarAlarma(cause: AlertCause.overdue);
        case PlanStep.remind:
          await p.setBool(PreferencesService.keyPlanReminded, true);
          planReminded = true;
          _logSentinel("SYLVIA PLAN: return time ${hm(back)} → are you back?");
          await showPlanNotification(loud: true);
          showReadyNotification();
        case PlanStep.wait:
          if (changed) await repaintPlan();
      }
    } catch (e) {
      _logSentinel("SYLVIA PLAN: tick error $e");
    } finally {
      planTickBusy = false;
    }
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
      // The exit plan and its SMS queue: also rescue protocol, not held back
      // by a pause.
      planTick();
      planSmsRetryTick();

      // The landing question: buzz until answered; no answer in time leads
      // into the normal alarm, with its 30 s countdown before any SMS.
      if (_landingAskUntil != null && !_isAlarmActive) {
        if (DateTime.now().isAfter(_landingAskUntil!)) {
          _endLandingAsk('no answer');
          _isAlarmActive = true;
          _lanzarAlarma(cause: AlertCause.landing);
        } else {
          // Vibration every 5 s, the chime every 15 s, the time left kept up.
          _landingTicks++;
          _vibrateLandingAsk();
          if (_landingTicks % 3 == 0) _playLandingChime();
          _showLandingAsk();
        }
      }

      // A1: watchdog de streams. Si el monitoreo está activo pero los sensores
      // llevan >8s mudos (stream muerto por error de plataforma/HAL), resuscribir.
      // Sin esto la notificación seguía diciendo "protegido" con la detección
      // caída. _startSensorListener re-inicia los marcadores de liveness.
      if (_accSub != null &&
          (_isMonitoringImpact || _isMonitoringInactivity) &&
          !_isAlarmActive &&
          DateTime.now().difference(_lastStopTimestamp).inSeconds > 10) {
        final int userAge = DateTime.now().difference(_lastUserSample).inSeconds;
        // No raw stream at the inactivity-only rate: nothing to watch there.
        final int rawAge = _rawAccSub == null
            ? 0
            : DateTime.now().difference(_lastRawSample).inSeconds;
        if (userAge > 8 || rawAge > 8) {
          _logSentinel("SYLVIA WATCHDOG: ⚠️ Sensores mudos (user=${userAge}s raw=${rawAge}s) → resuscribiendo streams");
          _accSub?.cancel(); _accSub = null;
          _rawAccSub?.cancel(); _rawAccSub = null;
          _startSensorListener();
        }
      }

      // The last SMS before the battery dies. Sylvia only runs while something
      // is armed (monitoring, live tracking, the beacon, a retry), and all of
      // them count; also during a pause, which is why it goes before it.
      maybeDyingGasp();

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

      // Decision 7 (28-11-2026): after an SOS the beacon follows the person
      // for 4 h. With inactivity armed, someone who stayed still got a full
      // new SOS every hour, siren and countdown included, and each one
      // restarted the beacon. While the beacon runs it is the watch: the
      // inactivity clock stays at zero and the backstop is off; when the
      // beacon ends, normal watching starts over. (The beacon tick above has
      // just reloaded prefs, so this is the current value.)
      bool beaconOn = false;
      try {
        beaconOn = (await SharedPreferences.getInstance()).getBool('beacon_active') ?? false;
      } catch (_) {}
      if (beaconOn) {
        _lastMovementTime = DateTime.now();
        if (!_beaconHoldsInactivity) {
          _beaconHoldsInactivity = true;
          _cancelInactivityAlarmClock();
          _logSentinel("SYLVIA SERVICE: beacon running after the SOS: no new inactivity SOS while it lasts");
        }
        return;
      }
      if (_beaconHoldsInactivity) {
        _beaconHoldsInactivity = false;
        _lastMovementTime = DateTime.now();
        _scheduleInactivityAlarmClock();
        _logSentinel("SYLVIA SERVICE: beacon over: the inactivity watch starts over");
      }

      final secondsInactive = DateTime.now().difference(_lastMovementTime).inSeconds;
      if (secondsInactive > _inactivityLimitSeconds) {
        print("SYLVIA BACKGROUND: 💤 INACTIVIDAD DETECTADA ($secondsInactive s)");
        _isAlarmActive = true;
        _lanzarAlarma(cause: AlertCause.inactivity);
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
      // The same list as the watchdog and _shouldStayAlive: a hand-written one
      // here missed the exit plan, and Sylvia stopped right after the plan
      // started her (Pixel, 29-11).
      final bool bootArmed = PreferencesService.armedKeys.any((k) => prefs.getBool(k) ?? false);
      final bool bootAlarm = prefs.getBool('is_alarm_active') ?? false;
      if (!savedFall && !savedInactivity && !_isLiveTrackingActive && !bootArmed) {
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
        _shadowEnabled = prefs.getBool(PreferencesService.keyShadowMode) ?? false;
        _readLandingSettings(prefs);
        _ensureSensorListener();
        _configureShadow();
        // A landing question open when the service died: still in time, it is
        // asked again; past its deadline (within the last half hour), nobody
        // answered, so the alarm goes on as it would have.
        final int askUntil = prefs.getInt(PreferencesService.keyLandingAskUntil) ?? 0;
        if (askUntil > 0 && _landingCheck) {
          final DateTime until = DateTime.fromMillisecondsSinceEpoch(askUntil);
          final DateTime landedAt = DateTime.fromMillisecondsSinceEpoch(
              prefs.getInt(PreferencesService.keyLandingAtMs) ?? askUntil);
          if (until.isAfter(DateTime.now())) {
            _logSentinel("SYLVIA BOOT: landing question restored "
                "(${until.difference(DateTime.now()).inSeconds}s left)");
            _openLandingAsk(landedAt, until);
          } else {
            await prefs.remove(PreferencesService.keyLandingAskUntil);
            if (DateTime.now().difference(until).inMinutes < 30 && !_isAlarmActive) {
              _logSentinel("SYLVIA BOOT: landing question expired while down → alarm");
              _landingAt = landedAt;
              _isAlarmActive = true;
              _lanzarAlarma(cause: AlertCause.landing);
            }
          }
        }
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
        final AlertCause savedCause = AlertCause.parse(prefs.getString(PreferencesService.keyAlarmCause));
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
      _stopFlightRecord();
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
      if (_sentinelYellow && !impactDetectionArmed()) {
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
        // Record mode is a setting of the UI isolate: read it fresh, before
        // the sensors start (Paragliding record mode needs the full rate).
        try { await prefs.reload(); } catch (_) {}
        _shadowEnabled = prefs.getBool(PreferencesService.keyShadowMode) ?? false;
        _readLandingSettings(prefs);
        _ensureSensorListener();
        _configureShadow();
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
        _configureShadow(); // nothing armed: record mode off too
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
    // timer). Without a cause it is an older caller: a fall, as before.
    service.on('startAlarm').listen(
        (event) => _lanzarAlarma(cause: AlertCause.parse(event?['cause'])));

    // The app's alarm screen is in front: the notification goes quiet so its
    // heads-up stops covering the top of that screen (Jujol, 29-11).
    // And back in the background (another app in front, the vario): loud
    // again, so the question does not sit unseen among the silent ones. A new
    // post each time, not an update, or the heads-up would not come back.
    service.on('alarmScreenShown').listen((event) async {
      final bool shown = event?['shown'] != false;
      if (shown == _alarmScreenInFront) return;
      _alarmScreenInFront = shown;
      if (_isAlarmActive && (_zombieTimer?.isActive ?? false)) {
        // The siren changes hands with the screen: the app's own while its
        // screen is in front (Android lets a visible app sound), the
        // notification's while it is not. The new one starts before the old
        // one stops, so there is no gap.
        if (shown) await _reproducirSonidoAlarma();
        try {
          await flutterLocalNotificationsPlugin.show(
            id: notificationId,
            title: _questionFor(_alarmCause),
            body: _alarmBody(),
            notificationDetails: _alarmNotifDetails(fullScreen: false, color: const Color(0xFFD7261E), siren: true),
          );
        } catch (_) {}
        if (!shown) await _stopAppSiren();
      } else if (_landingAskUntil != null) {
        try { await flutterLocalNotificationsPlugin.cancel(id: landingNotifId); } catch (_) {}
        _showLandingAsk();
      }
    });

    // The landing question answered on the screen: I'm OK, or help now (the
    // UI then sends the SOS itself, as "Get help now" on an alarm does).
    service.on('landingAnswer').listen((event) {
      _endLandingAsk(event?['sos'] == true ? 'help asked' : 'fine');
    });

    // The landing check switched in Settings (Paragliding).
    service.on('landingConfig').listen((event) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
        _readLandingSettings(prefs);
      } catch (_) {}
      _ensureSensorListener();
      _configureShadow();
      if (!_landingCheck) _endLandingAsk('landing check off');
    });

    service.on('stopAlarm').listen((event) async {
      _logSentinel("SYLVIA SERVICE: 🛑 Recibida orden de STOP ALARM");
      // "I'm OK" to the plan's deadline: the contacts still expect news, so
      // the plan stays and asks again in 15 min, unless "I'm back" or "I'll be
      // late" comes first (lib/logic/exit_plan.dart, planSnooze).
      final bool overdueCancelled = _isAlarmActive &&
          _alarmCause == AlertCause.overdue &&
          (_zombieTimer?.isActive ?? false);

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
        if (overdueCancelled && (prefs.getBool(PreferencesService.keyPlanActive) ?? false)) {
          final DateTime again = DateTime.now().add(planSnooze);
          await prefs.setInt(PreferencesService.keyPlanDeadlineMs, again.millisecondsSinceEpoch);
          await prefs.setBool(PreferencesService.keyPlanReminded, true);
          await prefs.setBool(PreferencesService.keyPlanSnoozed, true);
          planDeadlineAt = again;
          planReminded = true;
          _logSentinel("SYLVIA PLAN: overdue alarm cancelled → asks again at ${hm(again)}");
        }
        await _detenerSonido();
        Vibration.cancel();
        await flutterLocalNotificationsPlugin.cancel(id: alarmNotifId);
        if (_isMonitoringInactivity) _scheduleInactivityAlarmClock();
        if (_isLiveTrackingActive) await _scheduleLiveTrackingAlarm();

        // The status notification again (that update also stops the system's
        // siren); the app then puts the band's words on it.
        _alarmOnStatus = false;
        showReadyNotification();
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
      if (event == null || _alarmOnStatus) return;
      String status = event['status'] ?? 'active';
      String title = event['title'] ?? 'Oksigenia SOS';
      String content = event['content'] ?? 'Active Monitor';
      const String iconName = 'ic_stat_oksigenia';
      // The icon in the state's colour, as the band: green protected, blue
      // paused, amber not protected, red only while an alarm sounds.
      final Color stateColor = switch (status) {
        'alarm' => const Color(0xFFD7261E),
        'paused' => const Color(0xFF7CC6FF),
        'off' => const Color(0xFFFFB21A),
        // The exit plan alone: information, neither green nor red (DESIGN.md §4).
        'plan' => const Color(0xFF858E97),
        _ => const Color(0xFF2FD26B),
      };

      try {
        await flutterLocalNotificationsPlugin.show(
          id: notificationId,
          title: title,
          body: content,
          notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                  channelId, 'Oksigenia SOS - Active Monitor',
                  icon: iconName,
                  color: stateColor,
                  // A foreground service's notification may be painted
                  // whole in its colour (Jujol, to try on the Pixel).
                  colorized: true,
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
  } else if (details.actionId == 'plan_back' || details.actionId == 'plan_late30') {
    // The exit plan's reminder: "I'm back" or "+30 min". Sylvia's 5 s checker
    // carries it out (it sends the SMS); this isolate only leaves the mark.
    DartPluginRegistrant.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PreferencesService.keyPlanActionRequested,
        details.actionId == 'plan_back' ? 'back' : 'late30');
  }
}