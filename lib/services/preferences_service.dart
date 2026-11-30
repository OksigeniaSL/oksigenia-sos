import 'package:shared_preferences/shared_preferences.dart';
import '../logic/activity_profile.dart';

class PreferencesService {
  static final PreferencesService _instance = PreferencesService._internal();
  factory PreferencesService() => _instance;
  PreferencesService._internal();

  SharedPreferences? _prefs;

  // Claves. Las que también lee Sylvia (background_service.dart) son públicas:
  // el isolate del servicio debe usar SIEMPRE estas constantes, nunca strings
  // a mano (un typo aquí = SOS zombie sin contactos).
  static const String keyContacts = 'emergency_contacts';
  static const String keySosMessage = 'custom_message';
  static const String _keyInactivityTime = 'inactivity_time';
  static const String _keyUpdateInterval = 'update_interval';
  
  // NUEVAS CLAVES (Antiamnesia)
  static const String _keyFallDetection = 'fall_detection_enabled';
  static const String _keyInactivityMonitor = 'inactivity_monitor_enabled';
  
  // CLAVES RECUPERADAS (Idioma y Tema)
  static const String _keyLanguage = 'language_code';
  static const String _keyDarkMode = 'dark_mode';

  // LIVE TRACKING
  static const String _keyLiveTrackingEnabled = 'live_tracking_enabled';
  static const String _keyLiveTrackingInterval = 'live_tracking_interval_minutes';
  static const String _keyLiveTrackingShutdown = 'live_tracking_shutdown_minutes';

  // ACTIVITY PROFILE (v4.0.0)
  static const String keyActivityProfile = 'activity_profile';

  // Why the alarm in course started: 'fall', 'inactivity' or 'manual'. Written
  // by whoever starts it, read by both isolates after a respawn.
  static const String keyAlarmCause = 'alarm_cause';

  // When what the alarm is about happened (epoch ms): the impact of a fall,
  // the last movement before an inactivity alarm, the press of a manual SOS.
  // The SMS says it ("Possible fall at 14:32"); kept in prefs so a respawn or
  // a retry hours later still says the right time.
  static const String keySosEventMs = 'sos_event_ms';

  // The alarm in course came from the 30 s test inactivity limit (decision 3):
  // its SMS says it is a test and arms no beacon. Kept with the alarm, not
  // worked out from the limit, which goes back to 1 h right after the send: a
  // retry of a test must never become a real SOS.
  static const String keySosEventTest = 'sos_event_test';

  // The landing check of Paragliding (issue #14, step 6): on/off and the time
  // to answer, set in the UI; while a question is open, its deadline and when
  // the pilot came to a stop (Sylvia writes them, so a respawn or the UI
  // opening later resume it, and the SMS gives that time).
  static const String keyLandingCheck = 'landing_check';
  // The landing check (issue #14) ships hidden and off until the pilot's
  // flights tune its thresholds (Enrique, 30-11-2026): no switch in Settings,
  // and a saved "on" from a test build counts as off.
  static const bool landingCheckReleased = false;
  static const String keyLandingWindowS = 'landing_window_s';
  static const int defaultLandingWindowS = 300;
  static const String keyLandingAskUntil = 'landing_ask_until_ms';
  static const String keyLandingAtMs = 'landing_at_ms';

  /// The 30 s test limit of the inactivity monitor.
  static const int testInactivitySeconds = 30;

  // Wall-clock time of the last boot, written by OksigeniaBootReceiver (Kotlin,
  // as "flutter.last_boot_wall_ms"). Tells a reboot from a service killed by
  // Android when an interrupted alarm comes back.
  static const String keyLastBootWallMs = 'last_boot_wall_ms';

  // The texts Sylvia shows and sends (notifications, SMS), as JSON, in the
  // language the UI last gave it. Sylvia saves them on setConfig and reads them
  // back when it starts alone (boot, watchdog): without them it spoke English.
  static const String keyServiceTexts = 'service_texts';

  // Language the UI was last shown in. Unlike 'language_code' (only set when
  // the user picks a language by hand, and then it rules the whole app), this
  // one just remembers: it is what code without a widget falls back to.
  static const String keyLastUiLanguage = 'last_ui_language';

  // Where the Smart Beacon started and last reported. Removed as soon as the
  // beacon ends (expiry, "I'm safe", stop, reset), so the phone doesn't keep
  // the last known position around once it no longer serves anybody.
  static const List<String> beaconPositionKeys = [
    'beacon_origin_lat',
    'beacon_origin_lon',
    'beacon_last_lat',
    'beacon_last_lon',
    // Whether the origin is still to come: a stale "pending" made the next
    // SOS's beacon resend that SOS's position as a follow-up.
    'beacon_origin_pending',
    // The position the SOS carried, for the sent screen: it goes with them.
    keySosFixLat,
    keySosFixLon,
    keySosFixAcc,
    keySosFixMs,
    keySosFixAlt,
  ];

  // The position the last SOS carried (whoever sent it), so the sent screen
  // can show it in large type. Cleared with the beacon's ones.
  static const String keySosFixLat = 'sos_fix_lat';
  static const String keySosFixLon = 'sos_fix_lon';
  static const String keySosFixAcc = 'sos_fix_acc';
  static const String keySosFixMs = 'sos_fix_ms';
  static const String keySosFixAlt = 'sos_fix_alt';

  static Future<void> saveSosFix(SharedPreferences p,
      {required double lat, required double lon, required double accuracyM, required int fixMs,
      double? altitudeM}) async {
    if (altitudeM != null && altitudeM != 0) {
      await p.setDouble(keySosFixAlt, altitudeM);
    } else {
      await p.remove(keySosFixAlt);
    }
    await p.setDouble(keySosFixLat, lat);
    await p.setDouble(keySosFixLon, lon);
    await p.setDouble(keySosFixAcc, accuracyM);
    await p.setInt(keySosFixMs, fixMs);
  }

  static Future<void> clearBeaconPosition(SharedPreferences p) async {
    for (final k in beaconPositionKeys) {
      await p.remove(k);
    }
  }

  // What keeps Sylvia alive: any of these true. Kotlin has the same list in
  // OksigeniaWatchdog.ARMED_KEYS (with the "flutter." prefix), which the
  // watchdog and the boot receiver use to bring the service back; Sylvia
  // checks it before stopping when idle. test/armed_keys_test.dart fails if
  // the two lists differ: a new kind of watch goes in both.
  static const List<String> armedKeys = [
    _keyFallDetection,
    _keyInactivityMonitor,
    _keyLiveTrackingEnabled,
    'beacon_active',
    'is_alarm_active',
    keySosRetryActive,
    keyPlanActive,
    keyPlanSmsRetryActive,
  ];

  // SOS RETRY QUEUE (shared by both isolates and OksigeniaWatchdog.kt, which
  // reads the bool as "flutter.sos_retry_active")
  static const String keySosRetryActive = 'sos_retry_active';
  static const String keySosRetryNumbers = 'sos_retry_numbers';
  static const String keySosRetryNext = 'sos_retry_next_ms';
  static const String keySosRetryAttempt = 'sos_retry_attempt';
  static const String keySosRetryUntil = 'sos_retry_until_ms';

  // THE EXIT PLAN (step 7, lib/logic/exit_plan.dart). The UI writes it when
  // the plan is sent; Sylvia keeps it (the reminder at [keyPlanReturnMs], the
  // alarm at [keyPlanDeadlineMs]) and ends it when the SOS leaves. Both
  // isolates read it with reload(). [keyPlanReached]: the numbers the plan
  // SMS reached, the ones "I'm back" goes to.
  static const String keyPlanActive = 'plan_active';
  static const String keyPlanStartMs = 'plan_start_ms';
  static const String keyPlanReturnMs = 'plan_return_ms';
  static const String keyPlanDeadlineMs = 'plan_deadline_ms';
  static const String keyPlanMarginMin = 'plan_margin_min';
  static const String keyPlanNote = 'plan_note';
  // The emergency number of where the plan started, for "I'll be late".
  static const String keyPlanNumber = 'plan_number';
  static const String keyPlanReminded = 'plan_reminded';
  // "I'm OK" to the deadline's alarm: the card says so, and when it asks again.
  static const String keyPlanSnoozed = 'plan_snoozed';
  static const String keyPlanReached = 'plan_reached';
  static const String keyPlanRecipients = 'plan_recipients';
  // "back" or "late" from the reminder's actions, for Sylvia to carry out
  // (the action runs in its own isolate, like "Resume now" of the pause).
  static const String keyPlanActionRequested = 'plan_action_requested';

  // The plan's SMS that did not leave (no signal at the trailhead is the
  // usual case): Sylvia tries again every 2 min, for up to 4 h, with the
  // latest body. Its own queue, not the SOS one: a plan is not an SOS.
  static const String keyPlanSmsRetryActive = 'plan_sms_retry_active';
  static const String keyPlanSmsRetryNumbers = 'plan_sms_retry_numbers';
  static const String keyPlanSmsRetryBody = 'plan_sms_retry_body';
  static const String keyPlanSmsRetryNext = 'plan_sms_retry_next_ms';
  static const String keyPlanSmsRetryUntil = 'plan_sms_retry_until_ms';
  // Which SMS is queued: "start", "late" or "back". A "back" that reaches a
  // contact also clears the plan from them; the UI says which is pending.
  static const String keyPlanSmsRetryKind = 'plan_sms_retry_kind';

  /// Queues the plan's [body] ([kind]: "start", "late" or "back") for the
  /// [numbers] it did not reach, replacing any earlier one: the latest SMS
  /// says everything (the late one carries both new times). Either isolate.
  static Future<void> queuePlanSms(
      SharedPreferences p, List<String> numbers, String body, String kind) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    await p.setStringList(keyPlanSmsRetryNumbers, numbers);
    await p.setString(keyPlanSmsRetryBody, body);
    await p.setString(keyPlanSmsRetryKind, kind);
    await p.setInt(keyPlanSmsRetryNext, now + 2 * 60 * 1000);
    await p.setInt(keyPlanSmsRetryUntil, now + 4 * 60 * 60 * 1000);
    await p.setBool(keyPlanSmsRetryActive, true);
  }

  static Future<void> clearPlanSmsQueue(SharedPreferences p) async {
    for (final k in planSmsRetryKeys) {
      await p.remove(k);
    }
  }

  /// Every key of the plan and of its queue, cleared when it ends.
  static const List<String> planKeys = [
    keyPlanActive, keyPlanStartMs, keyPlanReturnMs, keyPlanDeadlineMs, keyPlanMarginMin,
    keyPlanNote, keyPlanNumber, keyPlanReminded, keyPlanSnoozed, keyPlanReached, keyPlanRecipients, keyPlanActionRequested,
  ];
  static const List<String> planSmsRetryKeys = [
    keyPlanSmsRetryActive, keyPlanSmsRetryNumbers, keyPlanSmsRetryBody, keyPlanSmsRetryNext,
    keyPlanSmsRetryUntil, keyPlanSmsRetryKind,
  ];

  // When the inactivity backstop (scheduled notification 889) is due, in epoch
  // ms; 0 when none is armed. Sylvia writes it. A Sylvia that starts and finds
  // it in the recent past raises the alarm itself (the phone was still and the
  // service was down); the UI only clears it when inactivity is switched off.
  // A new key on purpose: the old 'inactivity_alarm_scheduled_for' meant "last
  // re-arm + limit" and the UI started its own silent alarm from it.
  static const String keyInactivityBackstopDue = 'inactivity_backstop_due_ms';

  // How the last SOS went: contacts reached so far and contacts in total.
  // Written by whichever isolate sent it (and by Sylvia after each retry), read
  // by the sent screen, which must not say "sent" when it reached 1 of 3.
  static const String keySosLastSent = 'sos_last_sent';
  static const String keySosLastTotal = 'sos_last_total';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- CONTACTOS ---
  List<String> getContacts() {
    return _prefs?.getStringList(keyContacts) ?? [];
  }

  // Método interno para guardar la lista
  Future<void> _saveContactsList(List<String> contacts) async {
    await _prefs?.setStringList(keyContacts, contacts);
  }

  // Métodos antiguos (MANTENIDOS)
  Future<void> addContact(String number) async {
    List<String> current = getContacts();
    if (!current.contains(number)) {
      current.add(number);
      await _saveContactsList(current);
    }
  }

  Future<void> removeContact(String number) async {
    List<String> current = getContacts();
    current.remove(number);
    await _saveContactsList(current);
  }

  // Método NUEVO que pide settings_screen (Guardar lista completa)
  Future<void> saveContacts(List<String> contacts) async {
    await _saveContactsList(contacts);
  }

  // --- MENSAJE ---
  String getSosMessage() {
    return _prefs?.getString(keySosMessage) ?? '';
  }

  // Alias para compatibilidad con settings_screen
  Future<void> saveSosMessage(String msg) async {
    await _prefs?.setString(keySosMessage, msg);
  }
  
  // Mantenemos tu método set por si acaso
  Future<void> setSosMessage(String msg) async {
    await saveSosMessage(msg);
  }

  // --- TIEMPOS ---
  int getInactivityTime() {
    return _prefs?.getInt(_keyInactivityTime) ?? 3600;
  }

  // Alias para compatibilidad
  Future<void> saveInactivityTime(int seconds) async {
    await _prefs?.setInt(_keyInactivityTime, seconds);
  }

  Future<void> setInactivityTime(int seconds) async {
    await saveInactivityTime(seconds);
  }

  int getUpdateInterval() {
    return _prefs?.getInt(_keyUpdateInterval) ?? 0;
  }

  // Alias para compatibilidad
  Future<void> saveUpdateInterval(int minutes) async {
    await _prefs?.setInt(_keyUpdateInterval, minutes);
  }
  
  Future<void> setUpdateInterval(int minutes) async {
    await saveUpdateInterval(minutes);
  }

  // --- ANTIAMNESIA (Nuevos para v3.8.0) ---

  bool getFallDetectionState() {
    return _prefs?.getBool(_keyFallDetection) ?? false;
  }

  Future<void> saveFallDetectionState(bool isEnabled) async {
    await _prefs?.setBool(_keyFallDetection, isEnabled);
    // print("💾 Memoria: Caídas guardado como $isEnabled");
  }

  bool getInactivityState() {
    return _prefs?.getBool(_keyInactivityMonitor) ?? false;
  }

  // The last SMS before the battery dies went out in this discharge (Sylvia
  // writes it; it clears when the battery is back over 20 %).
  static const String keyDyingGaspSent = 'dying_gasp_sent';

  // Record mode (lib/detector/shadow_recorder.dart): Sylvia reads it on every
  // setMonitoring and at start. Off unless the person turns it on.
  static const String keyShadowMode = 'shadow_mode_enabled';

  bool getShadowMode() => _prefs?.getBool(keyShadowMode) ?? false;

  bool getLandingCheck() => landingCheckReleased && (_prefs?.getBool(keyLandingCheck) ?? false);

  Future<void> saveLandingCheck(bool on) async {
    await _prefs?.setBool(keyLandingCheck, on);
  }

  int getLandingWindowS() => _prefs?.getInt(keyLandingWindowS) ?? defaultLandingWindowS;

  Future<void> saveLandingWindowS(int seconds) async {
    await _prefs?.setInt(keyLandingWindowS, seconds);
  }

  Future<void> saveShadowMode(bool enabled) async {
    await _prefs?.setBool(keyShadowMode, enabled);
  }

  Future<void> saveInactivityState(bool isEnabled) async {
    await _prefs?.setBool(_keyInactivityMonitor, isEnabled);
    // print("💾 Memoria: Inactividad guardado como $isEnabled");
  }

  // --- IDIOMA Y TEMA (RECUPERADOS) ---
  
  String getLanguage() {
    return _prefs?.getString(_keyLanguage) ?? 'es';
  }

  Future<void> saveLanguage(String langCode) async {
    await _prefs?.setString(_keyLanguage, langCode);
  }

  bool getDarkMode() {
    return _prefs?.getBool(_keyDarkMode) ?? false;
  }

  Future<void> saveDarkMode(bool isDark) async {
    await _prefs?.setBool(_keyDarkMode, isDark);
  }

  // --- LIVE TRACKING ---
  bool getLiveTrackingEnabled() => _prefs?.getBool(_keyLiveTrackingEnabled) ?? false;
  Future<void> setLiveTrackingEnabled(bool v) async => await _prefs?.setBool(_keyLiveTrackingEnabled, v);

  int getLiveTrackingIntervalMinutes() => _prefs?.getInt(_keyLiveTrackingInterval) ?? 30;
  Future<void> setLiveTrackingIntervalMinutes(int v) async => await _prefs?.setInt(_keyLiveTrackingInterval, v);

  int getLiveTrackingShutdownMinutes() => _prefs?.getInt(_keyLiveTrackingShutdown) ?? 0;
  Future<void> setLiveTrackingShutdownMinutes(int v) async => await _prefs?.setInt(_keyLiveTrackingShutdown, v);

  // --- ACTIVITY PROFILE ---
  ActivityProfile getActivityProfile() {
    return activityProfileFromName(_prefs?.getString(keyActivityProfile));
  }

  Future<void> saveActivityProfile(ActivityProfile profile) async {
    await _prefs?.setString(keyActivityProfile, profile.name);
  }
}