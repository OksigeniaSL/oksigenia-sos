import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart'; 
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:permission_handler/permission_handler.dart'; 
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import 'package:oksigenia_sos/logic/sos_logic.dart';
import 'package:oksigenia_sos/logic/activity_profile.dart';
import 'package:oksigenia_sos/services/preferences_service.dart';
import 'package:oksigenia_sos/widgets/main_drawer.dart';
import 'package:oksigenia_sos/screens/alarm_screen.dart';
import 'package:oksigenia_sos/screens/sent_screen.dart';
import 'package:oksigenia_sos/theme/sos_theme.dart';
import 'package:oksigenia_sos/widgets/status_band.dart';
import 'package:oksigenia_sos/widgets/exit_plan_widgets.dart';
import 'package:oksigenia_sos/screens/exit_plan_screen.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:vibration/vibration.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver, TickerProviderStateMixin {
  late SOSLogic _sosLogic; 
  bool _scrolledUnder = false;

  bool get _planOverdue {
    final DateTime? back = _sosLogic.planBack;
    return _sosLogic.planActive &&
        back != null &&
        (_sosLogic.planReminded || !DateTime.now().isBefore(back));
  }

  bool _hasShownWarning = false;
  late AnimationController _sosHoldController;
  late AnimationController _stopHoldController;
  late AnimationController _liveTrackingHoldController;
  // TalkBack turns "double-tap and hold" into one long-press action, never a
  // held finger, so the pointer-driven holds below could not be started and a
  // screen-reader user could not send an SOS. The action now starts the same
  // countdown, and a double-tap while it runs stops it.
  bool _sosA11yHold = false;
  bool _stopA11yHold = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); 
    
    _sosLogic = context.read<SOSLogic>();
    _sosLogic.init();
    // No WakelockPlus.enable() here any more: it kept the screen on for as
    // long as Home was open, also in a pocket. The alarm wakes the screen by
    // itself (full-screen intent + wakeScreen).
    
    _sosHoldController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), 
    );

    _sosHoldController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerHaptic();
        _sosHoldController.reset();
        if (_sosA11yHold && mounted) setState(() => _sosA11yHold = false);
        _sosLogic.sendSOS();
      }
    });

    _stopHoldController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _stopHoldController.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        _triggerHaptic();
        _stopA11yHold = false;
        // With an exit plan running, stopping everything would leave the
        // contacts waiting for news that never comes: tell them first.
        if (_sosLogic.planActive) {
          final bool go = await _confirmStopWithPlan();
          if (!go) {
            _stopHoldController.reset();
            return;
          }
          await _sosLogic.planImBack();
        }
        await _sosLogic.stopSystem();
        if (mounted) SystemNavigator.pop();
      }
    });

    _liveTrackingHoldController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _liveTrackingHoldController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerHaptic();
        _liveTrackingHoldController.reset();
        _sosLogic.disableLiveTracking();
      }
    });

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _sosLogic.addListener(_updatePulseAnimation);
    
    Future.delayed(const Duration(seconds: 1), () {
      FlutterBackgroundService().isRunning().then((isRunning) {
        if (!isRunning) {
          FlutterBackgroundService().startService();
        }
      });
    });
  }

  Future<void> _triggerHaptic() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 50, 50, 50]);
    }
  }

  void _showNoContactSnack(AppLocalizations l10n) {
    _triggerErrorHaptic();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.errorNoContact,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.redAccent.shade700,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.menuSettings,
          textColor: Colors.white,
          backgroundColor: Colors.white24,
          onPressed: () {
            ScaffoldMessenger.of(context).clearSnackBars();
            _sosLogic.openSettings(context);
          }
        ),
      )
    );
  }

  Future<void> _triggerErrorHaptic() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [0, 50, 50, 50, 50, 50]);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_sosLogic.status == SOSStatus.preAlert || _sosLogic.status == SOSStatus.sent) return;

      // init() ya re-sincroniza config+textos con Sylvia vía setConfig; el
      // antiguo invoke("updateLanguage") no tenía handler en el servicio.
      FlutterBackgroundService().isRunning().then((isRunning) {
        if (!isRunning) {
          FlutterBackgroundService().startService();
        }
      });
      _sosLogic.init();
    }
  }

  late AnimationController _pulseController;
  SentinelState? _lastPulseState;

  void _updatePulseAnimation() {
    final state = _sosLogic.sentinelState;
    // El beacon también pulsa (aunque el sentinel esté verde): es la señal de
    // que se está enviando la posición y de que se puede tocar para parar.
    final bool active = state == SentinelState.yellow ||
        state == SentinelState.orange ||
        _sosLogic.beaconActive;

    if (!active) {
      _pulseController.stop();
      _pulseController.reset();
      _lastPulseState = state;
      return;
    }

    final int ms = state == SentinelState.orange
        ? 500
        : state == SentinelState.yellow
            ? 900
            : 1100; // beacon: pulso más lento, informativo
    if (!_pulseController.isAnimating ||
        _pulseController.duration?.inMilliseconds != ms) {
      _pulseController.stop();
      _pulseController.duration = Duration(milliseconds: ms);
      _pulseController.repeat(reverse: true);
    }
    _lastPulseState = state;
  }

  @override
  void dispose() {
    _sosLogic.removeListener(_updatePulseAnimation);
    _pulseController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _sosHoldController.dispose();
    _stopHoldController.dispose();
    _liveTrackingHoldController.dispose();
    // No WakelockPlus.disable() aquí: en pushAndRemoveUntil(HomeScreen) el
    // initState del Home nuevo (enable) corre ANTES que este dispose, así que
    // el disable ganaba y la pantalla volvía a dormirse tras cancelar una
    // alarma. El wakelock muere con el engine al cerrar la app.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sosLogic,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.black, // 🟢 FONDO NEGRO TOTAL
          // The bar says which activity is armed and changes it: the profile
          // card took a fifth of the screen and pushed "stop" out of sight.
          // The sent screen has no bar: nothing there is about the profile.
          appBar: _sosLogic.status == SOSStatus.sent ? null : AppBar(
            title: _buildProfileSelector(AppLocalizations.of(context)!),
            centerTitle: false,
            titleSpacing: 0,
            elevation: 0,
            scrolledUnderElevation: 0,
            // A line under the bar while something is scrolled under it: the
            // band's title was cut by the bar with nothing between (Jujol).
            shape: _scrolledUnder
                ? const Border(bottom: BorderSide(color: SosPalette.line, width: 1))
                : null,
            backgroundColor: Colors.black, // 🟢 ENCABEZADO NEGRO
            iconTheme: const IconThemeData(color: Colors.white), // Icono menú blanco
            titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), // Texto blanco
          ),
          drawer: MainDrawer(sosLogic: _sosLogic),
          body: NotificationListener<ScrollUpdateNotification>(
            onNotification: (n) {
              final bool under = n.metrics.axis == Axis.vertical && n.metrics.pixels > 0;
              if (under != _scrolledUnder) setState(() => _scrolledUnder = under);
              return false;
            },
            child: _buildBody(context),
          ),
        );
      }
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_sosLogic.status == SOSStatus.sent) {
      return SentScreen();
    }

    final l10n = AppLocalizations.of(context)!;
    final bool impactAvailable = activityProfileConfigs[
            PreferencesService().getActivityProfile()]!
        .impactDetectionEnabled;

    // From the top: centred, a gap opened between the bar and the band.
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const SizedBox(height: 4),

            // Past its return time the plan is the one thing asking for an
            // answer: it goes above the band, or the two ambers read as one
            // wall (Jujol, 29-11).
            if (_planOverdue) ExitPlanCard(logic: _sosLogic),

            // The status band first, and under it what to fix (DESIGN.md §4).
            _buildAlertBanner(l10n),

            // The exit plan running: its own card under the band, not a state
            // of the band (a plan can run with protection paused).
            if (_sosLogic.planActive && !_planOverdue) ExitPlanCard(logic: _sosLogic),

            // LIVE TRACKING CARD — arriba para separarlo del Stop y el SOS
            _buildLiveTrackingCard(l10n),

            const SizedBox(height: 8),

            // The three readings, as tiles: the figure in mono, what it is
            // underneath. The decimal separator follows the language
            // (Gaudí, 28-11): «1,00 G» in Spanish.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _statusIndicator(
                        a11yLabel: _sosLogic.sensorsPermissionOk ? l10n.a11yMotionOk : l10n.a11yMotionOff,
                        onTap: !_sosLogic.sensorsPermissionOk ? () => _showSensorErrorDialog(context, l10n) : null,
                        icon: Icon(_sosLogic.sensorsPermissionOk ? Icons.speed_rounded : Icons.sensors_off_rounded,
                            size: 22, color: _sosLogic.sensorsPermissionOk ? SosPalette.ink2 : SosPalette.sosText),
                        value: _sosLogic.sensorsPermissionOk
                            ? "${NumberFormat('0.00', Localizations.localeOf(context).toString()).format(_sosLogic.currentGForce)} G"
                            : "—",
                        text: _sosLogic.sensorsPermissionOk ? l10n.indicatorSensor : l10n.indicatorNoSensor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statusIndicator(
                        a11yLabel: _sosLogic.batteryOptimizationOk
                            ? l10n.a11yBattery(_sosLogic.batteryLevel)
                            : l10n.a11yBatteryRestricted(_sosLogic.batteryLevel),
                        onTap: !_sosLogic.batteryOptimizationOk ? () => _showBatteryDialog(context, l10n) : null,
                        icon: Icon(
                            _sosLogic.batteryLevel > 20 ? Icons.battery_std_rounded : Icons.battery_alert_rounded,
                            size: 22,
                            color: _sosLogic.batteryLevel > 20 && _sosLogic.batteryOptimizationOk
                                ? SosPalette.ink2
                                : SosPalette.amber),
                        value: NumberFormat.percentPattern(Localizations.localeOf(context).toString())
                            .format(_sosLogic.batteryLevel / 100),
                        text: l10n.tileBattery,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statusIndicator(
                        a11yLabel: _sosLogic.gpsAccuracy > 0
                            ? l10n.a11yGps(_sosLogic.gpsAccuracy.toStringAsFixed(0))
                            : l10n.a11yGpsNone,
                        onTap: () => _showGpsHelp(l10n),
                        icon: Icon(Icons.my_location_rounded, size: 22,
                            color: _sosLogic.gpsAccuracy > 0 ? SosPalette.ink2 : SosPalette.ink3),
                        // The name is always GPS; the state goes where the
                        // figure goes: searching or no permission in words.
                        value: _sosLogic.gpsAccuracy > 0
                            ? "±${_sosLogic.gpsAccuracy.toStringAsFixed(0)} m"
                            : (_sosLogic.locationPermissionOk ? l10n.gpsSearching : l10n.gpsNoPermission),
                        valueIsWord: _sosLogic.gpsAccuracy <= 0,
                        text: "GPS",
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // BOTÓN SOS
            // A Listener, not a pan GestureDetector: the page scrolls, and with
            // 20 px of drift (a shaky thumb) the scroll won the gesture arena
            // and reset the 3 s hold without a word. Pointer events are not
            // part of the arena, so the hold survives a small slide.
            // One semantics node for the whole button: TalkBack read "0%, SOS"
            // (the ring's progress) and had no action to run.
            Semantics(
              container: true,
              button: true,
              liveRegion: true,
              label: l10n.sosButton,
              value: _sosA11yHold ? l10n.a11ySosCountdown : null,
              hint: l10n.a11ySosHint,
              onLongPressHint: l10n.a11ySosLongPress,
              onLongPress: () {
                if (_sosLogic.emergencyContact == null) {
                  _showNoContactSnack(l10n);
                  return;
                }
                setState(() => _sosA11yHold = true);
                _sosHoldController.forward();
              },
              onTap: _sosA11yHold
                  ? () {
                      setState(() => _sosA11yHold = false);
                      _sosHoldController.reverse();
                    }
                  : null,
              excludeSemantics: true,
              child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) {
                // A real finger takes over from a screen-reader countdown.
                if (_sosA11yHold) setState(() => _sosA11yHold = false);
                if (_sosLogic.emergencyContact == null) {
                  _showNoContactSnack(l10n);
                  return;
                }
                _sosHoldController.forward();
              },
              onPointerUp: (_) {
                if (_sosHoldController.status != AnimationStatus.completed) {
                  _sosHoldController.reverse();
                }
              },
              onPointerCancel: (_) => _sosHoldController.reverse(),
              
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 196 dp in the SOS red, a soft halo, deeper red while held.
                  // Still: the band above says the state, nothing pulses here.
                  AnimatedBuilder(
                    animation: _sosHoldController,
                    builder: (context, child) {
                      final bool held = _sosHoldController.value > 0;
                      return Container(
                        width: 196,
                        height: 196,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: held
                                ? const [SosPalette.sosDeep, SosPalette.sosDeep]
                                : const [Color(0xFFE53A2F), SosPalette.sos],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: SosPalette.sos.withValues(alpha: 0.35),
                              blurRadius: 28,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  SizedBox(
                    width: 206,
                    height: 206,
                    child: AnimatedBuilder(
                      animation: _sosHoldController,
                      builder: (context, child) {
                        return CircularProgressIndicator(
                          value: _sosHoldController.value,
                          strokeWidth: 8,
                          backgroundColor: Colors.transparent, 
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        );
                      },
                    ),
                  ),

                  Center(
                    child: Text(
                      l10n.sosButton,
                      style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w800, color: SosPalette.ink),
                    ),
                  ),
                ],
              ),
            )),

            const SizedBox(height: 15),
            // The button's own hint already says this to screen readers.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l10n.sosHoldHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: SosPalette.ink2, fontSize: 15),
                ),
              ),
            ),
            
            // The 30 s test limit is a warning row under the band now.

            // Right under the SOS button, where the eyes are after pressing
            // it: at the bottom of the list it sat under the gesture bar.
            if (_sosLogic.status == SOSStatus.error) ...[
               const SizedBox(height: 12),
               Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    Text(
                      _sosLogic.errorMessage == "NO_CONTACT"
                          ? l10n.errorNoContact
                          : _sosLogic.errorMessage == "SMS_FAILED"
                              ? l10n.statusSendFailed
                              : _sosLogic.errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: SosPalette.sosText, fontWeight: FontWeight.w700, fontSize: 17)
                    ),
                    // No signal: the SOS is queued and Sylvia keeps trying.
                    // Without this line the user read "NOT SENT" and nothing
                    // else, while the SMS left by itself a minute later.
                    if (_sosLogic.errorMessage == "SMS_FAILED" && _sosLogic.retryPendingCount > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        l10n.statusSendRetrying,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: SosPalette.amber, fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ],
                    const SizedBox(height: 10),
                    if (_sosLogic.errorMessage == "NO_CONTACT" || _sosLogic.errorMessage.contains("Configura")) 
                      OutlinedButton.icon(
                        icon: const Icon(Icons.settings_rounded),
                        label: Text(l10n.menuSettings),
                        onPressed: () => _sosLogic.openSettings(context),
                      )
                  ],
                ),
              )
            ],

            const SizedBox(height: 12),

            // INTERRUPTORES
            // In profiles without impact detection the fall switch is shown
            // off and greyed out, but the saved choice is left alone, so it
            // comes back when the user returns to trekking.
            _buildQuickToggle(
              context,
              l10n.autoModeLabel,
              impactAvailable && _sosLogic.isFallDetectionActive,
              (v) {
                if (v && !_sosLogic.smsPermissionOk) {
                   _showSmsRequiredError(context, l10n);
                   return; 
                }
                _sosLogic.toggleFallDetection(v);
                if (v && !_hasShownWarning) {
                   _showKeepAliveWarning(context, l10n);
                   _hasShownWarning = true;
                }
              },
              Icons.personal_injury_rounded,
              subtitle: l10n.toggleFallsSub(
                  _profileLabel(l10n, PreferencesService().getActivityProfile()),
                  activityProfileConfigs[PreferencesService().getActivityProfile()]!
                      .yellowThreshold.toStringAsFixed(0)),
              unavailable: impactAvailable ? null : l10n.homeFallUnavailable,
            ),
            _buildQuickToggle(
              context,
              l10n.inactivityModeLabel,
              _sosLogic.isInactivityMonitorActive,
              (v) {
                if (v && !_sosLogic.smsPermissionOk) {
                   _showSmsRequiredError(context, l10n);
                   return;
                }
                _sosLogic.toggleInactivityMonitor(v);
                if (v && !_hasShownWarning) {
                   _showKeepAliveWarning(context, l10n);
                   _hasShownWarning = true;
                }
              },
              Icons.timer_outlined,
              subtitle: l10n.toggleInactivitySub(_durationShort(_sosLogic.currentInactivityLimit)),
              footer: _buildTelemetryPanel(l10n),
            ),

            // Where the exit plan starts; while one runs, the card above
            // takes its place.
            if (!_sosLogic.planActive)
              ExitPlanRow(
                onOpen: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ExitPlanScreen(logic: _sosLogic))),
              ),

            // HOLD TO STOP
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              // Same screen-reader treatment as the SOS button.
              child: Semantics(
                container: true,
                button: true,
                liveRegion: true,
                label: l10n.a11yStopLabel,
                value: _stopA11yHold ? l10n.a11yStopCountdown : null,
                hint: l10n.a11yStopHint,
                onLongPressHint: l10n.a11yStopLongPress,
                onLongPress: () {
                  setState(() => _stopA11yHold = true);
                  _stopHoldController.forward();
                },
                onTap: _stopA11yHold
                    ? () {
                        setState(() => _stopA11yHold = false);
                        _stopHoldController.reverse();
                      }
                    : null,
                excludeSemantics: true,
              // Listener for the same reason as the SOS button.
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) {
                  if (_stopA11yHold) setState(() => _stopA11yHold = false);
                  _stopHoldController.forward();
                },
                onPointerUp: (_) {
                  if (_stopHoldController.status != AnimationStatus.completed) {
                    _stopHoldController.reverse();
                  }
                },
                onPointerCancel: (_) => _stopHoldController.reverse(),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  // At least 54 high but grows with the label: at 200 % the
                  // one-line label overflowed (69 px in English, 222 in
                  // Russian on a 360 dp phone). It now wraps by words.
                  child: AnimatedBuilder(
                    animation: _stopHoldController,
                    builder: (context, child) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(color: SosPalette.ink3, width: 1.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          if (_stopHoldController.value > 0)
                            Positioned.fill(
                              child: FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: _stopHoldController.value,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: SosPalette.amber.withValues(alpha: 0.30),
                                    border: const BorderDirectional(
                                        end: BorderSide(color: SosPalette.ink, width: 2)),
                                  ),
                                ),
                              ),
                            ),
                          child!,
                        ],
                      );
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 60),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.power_settings_new_rounded, color: SosPalette.ink, size: 20),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                l10n.slideStopSystem,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: SosPalette.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildQuickToggle(BuildContext context, String label, bool value, Function(bool) onChanged, IconData icon,
      {String? subtitle, String? unavailable, Widget? footer}) {
    final l10n = AppLocalizations.of(context)!;
    // Above 150 % the 30 dp side margins left the title so little room that
    // "Inactividad" broke mid-word; give that room back to the text.
    final double side = 16;

    if (unavailable != null) {
      // Disabled, not switched off: nothing is written to the preferences.
      return Container(
        margin: EdgeInsets.symmetric(horizontal: side, vertical: 4),
        decoration: BoxDecoration(color: SosPalette.surface1, borderRadius: BorderRadius.circular(14)),
        child: SwitchListTile(
          title: _WholeWordsText(label, style: const TextStyle(fontWeight: FontWeight.w700, color: SosPalette.ink3, fontSize: 17)),
          subtitle: Text(
            unavailable,
            style: const TextStyle(color: SosPalette.ink2, fontSize: 14),
          ),
          secondary: Icon(icon, color: SosPalette.ink3),
          value: false,
          onChanged: null,
        ),
      );
    }

    final isPaused = value && _sosLogic.isMonitoringPaused;

    String? effectiveSubtitle = subtitle;
    if (isPaused) {
      // One colour per state, and the band already says when it comes back.
      effectiveSubtitle = l10n.bandPaused;
    }

    return GestureDetector(
      onLongPress: value ? () => _showPauseSheet(context, l10n) : null,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: side, vertical: 4),
        decoration: BoxDecoration(color: SosPalette.surface1, borderRadius: BorderRadius.circular(14)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SwitchListTile(
          title: _WholeWordsText(label, style: const TextStyle(fontWeight: FontWeight.w700, color: SosPalette.ink, fontSize: 17)),
          subtitle: effectiveSubtitle != null
              ? Text(
                  effectiveSubtitle,
                  style: TextStyle(
                    color: isPaused ? SosPalette.blue : SosPalette.ink2,
                    fontSize: 14,
                    fontWeight: isPaused ? FontWeight.w600 : FontWeight.w400,
                  ),
                )
              : null,
          secondary: Icon(
            isPaused ? Icons.pause_circle_rounded : icon,
            color: isPaused ? SosPalette.blue : (value ? SosPalette.ink : SosPalette.ink3),
          ),
          value: value,
          onChanged: (newValue) async {
            if (!newValue && isPaused) {
              // Tapped while paused → resume
              _sosLogic.resumeMonitoring();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(l10n.pauseResumedMsg, style: const TextStyle(color: Colors.white)),
                  backgroundColor: Colors.green[700],
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ));
              }
              return;
            }
            if (newValue) {
              bool smsGranted = await Permission.sms.isGranted;
              if (!mounted) return;
              if (!smsGranted) {
                _showErrorSnackBar(context, l10n.permSmsMissing,
                    actionLabel: l10n.menuSettings,
                    onAction: () => _showRestrictedPermissionGuide(context, l10n.permSmsMissing));
                return;
              }
              bool locGranted = await Permission.location.isGranted;
              if (!mounted) return;
              if (!locGranted) {
                _showErrorSnackBar(context, l10n.permLocMissing,
                    actionLabel: l10n.btnGoToSettings,
                    onAction: () => openAppSettings());
                return;
              }
              if (!_sosLogic.batteryOptimizationOk) {
                if (mounted) _showBatteryDialog(context, l10n);
                return;
              }
              if (!_sosLogic.fullScreenIntentOk) {
                if (mounted) _showFullScreenIntentDialog(context, l10n);
                return;
              }
              // #13: el límite de SMS de Android avisa pero no bloquea: fuera de
              // LineageOS solo se cambia por adb, y bloquear dejaría sin vigilancia.
              await _sosLogic.refreshSmsBudget(force: true);
              if (context.mounted && !_sosLogic.smsRateLimitOk) _showSmsLimitDialog(context, l10n);
            }
            onChanged(newValue);
          },
        ),
          if (footer != null) footer,
        ]),
      ),
    );
  }

  void _showPauseSheet(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(l10n.pauseMonitoringSheet,
                    style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ),
              const SizedBox(height: 8),
              if (_sosLogic.currentInactivityLimit < 60)
                _pauseOption(ctx, l10n, l10n.pauseSec5, const Duration(seconds: 5)),
              _pauseOption(ctx, l10n, "15 min", const Duration(minutes: 15)),
              _pauseOption(ctx, l10n, "30 min", const Duration(minutes: 30)),
              _pauseOption(ctx, l10n, "1 h", const Duration(hours: 1)),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _pauseOption(BuildContext ctx, AppLocalizations l10n, String label, Duration duration) {
    return ListTile(
      leading: const Icon(Icons.pause_circle_outline, color: Colors.orange),
      title: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
      onTap: () {
        Navigator.pop(ctx);
        _sosLogic.pauseMonitoring(duration);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Icon(Icons.pause_circle_filled, color: Colors.white),
            const SizedBox(width: 10),
            Text("⏸ $label", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
          backgroundColor: Colors.orange[900],
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ));
      },
    );
  }

  // Wall-clock time the pause ends, to the nearest minute, in the user's
  // 12/24 h format.
  String _pauseEndClock(BuildContext context) {
    final DateTime end = DateTime.now()
        .add(Duration(seconds: _sosLogic.pauseRemainingSeconds + 30));
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(end),
      alwaysUse24HourFormat: MediaQuery.of(context).alwaysUse24HourFormat,
    );
  }

  void _resumeFromBanner(AppLocalizations l10n) {
    _sosLogic.resumeMonitoring();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.pauseResumedMsg, style: const TextStyle(color: Colors.white)),
      backgroundColor: Colors.green[700],
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  // Single conditional banner — replaces the old StatusPill + SentinelBadge
  // pair. Stays silent when everything is fine (the hero card already proves
  // the app is configured). Shouts only when there's something to act on:
  // missing permissions, monitoring off (NO ARMED), or sentinel in yellow/
  // orange/red. Ordered by criticality so the most urgent wins on conflicts.
  // "1 h", "30 min", "30 s": the inactivity limit in the band and the switch.
  String _durationShort(int seconds) {
    if (seconds < 60) return "$seconds s";
    if (seconds < 3600) return "${seconds ~/ 60} min";
    final int h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60;
    return m == 0 ? "$h h" : "$h h $m min";
  }

  // "Stop everything" with an exit plan running: the contacts are told
  // "I'm back" before it stops, or nothing happens.
  Future<bool> _confirmStopWithPlan() async {
    final l10n = AppLocalizations.of(context)!;
    final bool? go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SosPalette.surface2,
        title: Text(l10n.planStopTitle),
        content: Text(l10n.planStopBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.alertCancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SosPalette.green, foregroundColor: SosPalette.onGreen),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.planStopBack),
          ),
        ],
      ),
    );
    return go ?? false;
  }

  /// The status band and, under it, one row per thing to fix (DESIGN.md §4).
  /// Three states, always with colour, icon and word: protected, paused, not
  /// protected. Anything grave (nobody would get the SOS) turns the band to
  /// "not protected" even with the modes on.
  Widget _buildAlertBanner(AppLocalizations l10n) {
    final bool monitoring =
        _sosLogic.isFallDetectionActive || _sosLogic.isInactivityMonitorActive;

    // What is happening right now (an alarm, an impact under watch, the
    // beacon after an SOS): first, above everything else.
    final List<WarningRow> live = [];
    if (_sosLogic.status == SOSStatus.preAlert) {
      // The alarm, the first grave warning (Jujol, 30-11; DESIGN.md, «La
      // portada, mientras»): the alarm screen's question with the countdown,
      // what happened under it, and "Answer" back to that screen. The band
      // above keeps its state.
      final AlertCause cause = _sosLogic.lastTrigger;
      final int s = _sosLogic.currentCountdownSeconds.clamp(0, 5999).toInt();
      final String left = '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
      live.add(WarningRow(
        grave: true,
        icon: alarmCauseIcon(cause),
        title: '${cause == AlertCause.landing ? l10n.landingQuestion : l10n.alarmQuestion} $left',
        why: alarmWhat(l10n, _sosLogic, cause),
        verb: l10n.verbAnswer,
        onFix: _sosLogic.openAlarmScreen,
      ));
    } else if (_sosLogic.sentinelState == SentinelState.orange) {
      live.add(WarningRow(grave: true, icon: Icons.notification_important_rounded, title: l10n.sentinelOrange));
    } else if (_sosLogic.sentinelState == SentinelState.yellow) {
      live.add(WarningRow(grave: false, icon: Icons.sensors_rounded, title: l10n.sentinelYellow));
    }
    if (_sosLogic.beaconActive) {
      // Post-SOS: the beacon sends the position when you move; it must be
      // stoppable from here (it was not, field bug of 2026-06-13).
      live.add(WarningRow(
        grave: false,
        icon: Icons.podcasts_rounded,
        iconColor: SosPalette.ink2,
        title: l10n.homeBeaconBanner,
        verb: l10n.verbImSafe,
        // The beacon only runs after an SOS: ending it is saying "I'm safe",
        // so the contacts are told too (B3-3), after a confirmation.
        onFix: () async {
          final bool? ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.safeDialogTitle),
              content: Text(l10n.safeDialogBody),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.alertCancel)),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.safeDialogConfirm)),
              ],
            ),
          );
          if (ok == true) await _sosLogic.imSafe();
        },
      ));
    }

    // Grave: with any of these an SOS would not reach anybody.
    final List<WarningRow> grave = [
      if (!_sosLogic.smsPermissionOk)
        WarningRow(grave: true, icon: Icons.sms_failed_rounded, title: l10n.permSmsMissing,
            verb: l10n.verbFix, onFix: () => _showRestrictedPermissionGuide(context, l10n.permSmsMissing)),
      if (_sosLogic.emergencyContact == null)
        WarningRow(grave: true, icon: Icons.contact_phone_rounded, title: l10n.warnNoContactTitle,
            why: l10n.warnNoContactWhy, verb: l10n.verbAdd, onFix: () => _sosLogic.openSettings(context)),
      // #13: the SOS does not fit Android's SMS limit; what is left waits for
      // a confirmation nobody gives if the person is unconscious.
      if (!_sosLogic.smsRateLimitOk)
        WarningRow(grave: true, icon: Icons.speed_rounded, title: l10n.smsLimitBanner,
            verb: l10n.verbFix, onFix: () => _showSmsLimitDialog(context, l10n)),
      if (!_sosLogic.sensorsPermissionOk)
        WarningRow(grave: true, icon: Icons.sensors_off_rounded, title: l10n.homeAlertSensorPermDenied,
            verb: l10n.verbFix, onFix: () => _showSensorErrorDialog(context, l10n)),
      // Fall detection on in a profile without it, inactivity off: nothing
      // automatic is watching.
      if (monitoring && !_sosLogic.protectionEffective)
        WarningRow(grave: true, icon: Icons.gpp_bad_rounded, title: l10n.homeAlertProfileNoImpact,
            verb: l10n.verbFix, onFix: () => _showProfilePicker(l10n)),
    ];

    // Attention: it protects, but something could go wrong.
    final int battery = _sosLogic.batteryLevel;
    final List<WarningRow> attention = [
      // Do Not Disturb would keep the next alarm mute and dark, now.
      if (monitoring && _sosLogic.dndBlocksAlarm)
        WarningRow(grave: false, icon: Icons.do_not_disturb_on_rounded, title: l10n.warnDndTitle,
            why: l10n.warnDndWhy, verb: l10n.verbFix, onFix: () => _showDndDialog(context, l10n)),
      if (_sosLogic.isInactivityMonitorActive && _sosLogic.currentInactivityLimit < 60)
        WarningRow(grave: false, icon: Icons.science_rounded, title: l10n.testModeWarning),
      if (battery > 0 && battery <= 20)
        WarningRow(grave: false, icon: Icons.battery_alert_rounded, title: l10n.warnBatteryTitle('$battery'),
            why: monitoring && _sosLogic.emergencyContact != null ? l10n.warnBatteryWhy : null),
      if (!_sosLogic.batteryOptimizationOk)
        WarningRow(grave: false, icon: Icons.battery_saver_rounded, title: l10n.batteryDialogTitle,
            verb: l10n.verbFix, onFix: () => _showBatteryDialog(context, l10n)),
      if (!_sosLogic.bgLocationOk)
        WarningRow(grave: false, icon: Icons.location_off_rounded, title: l10n.permBgLocationTitle,
            verb: l10n.verbFix, onFix: () => _showBgLocationDialog(context, l10n)),
      if (!_sosLogic.fullScreenIntentOk)
        WarningRow(grave: false, icon: Icons.fullscreen_exit_rounded, title: l10n.fullScreenIntentTitle,
            verb: l10n.verbFix, onFix: () => _showFullScreenIntentDialog(context, l10n)),
      // Months without opening it and Android pauses it, permissions gone.
      if (monitoring && !_sosLogic.unusedExempt)
        WarningRow(grave: false, icon: Icons.pause_presentation_rounded, title: l10n.homeAlertUnusedPause,
            verb: l10n.verbFix, onFix: () => _sosLogic.openUnusedAppSettings()),
    ];

    final BandState state;
    final String line;
    VoidCallback? onTap;
    if (!monitoring) {
      state = BandState.unprotected;
      line = l10n.bandTurnOn;
    } else if (grave.isNotEmpty) {
      state = BandState.unprotected;
      line = grave.first.title;
      onTap = grave.first.onFix;
    } else if (_sosLogic.isMonitoringPaused) {
      state = BandState.paused;
      line = l10n.bandResumesAt(_pauseEndClock(context));
      onTap = () => _resumeFromBanner(l10n);
    } else {
      state = BandState.protected;
      line = _sosLogic.activeModesText(l10n);
      // What changes this state: a pause.
      onTap = () => _showPauseSheet(context, l10n);
    }
    final String title = switch (state) {
      BandState.protected => l10n.bandProtected,
      BandState.paused => l10n.bandPaused,
      BandState.unprotected => l10n.bandUnprotected,
    };
    // The rows keep their fix buttons even when the band repeats the first
    // grave one in its line.
    final rows = [...live, ...grave, ...attention];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatusBand(state: state, title: title, line: line, onTap: onTap),
          for (final r in rows) ...[const SizedBox(height: 8), r],
        ],
      ),
    );
  }

  IconData _profileIcon(ActivityProfile p) {
    switch (p) {
      case ActivityProfile.trekking: return Icons.hiking;
      case ActivityProfile.running: return Icons.directions_run;
      case ActivityProfile.trailMtb: return Icons.directions_bike;
      case ActivityProfile.mountaineering: return Icons.terrain;
      case ActivityProfile.paragliding: return Icons.paragliding;
      case ActivityProfile.kayak: return Icons.kayaking;
      case ActivityProfile.equitation: return Icons.pets;
      case ActivityProfile.professional: return Icons.health_and_safety;
    }
  }

  Color _profileColor(ActivityProfile p) {
    switch (p) {
      case ActivityProfile.trekking: return const Color(0xFF66BB6A); // green — baseline outdoors
      case ActivityProfile.running: return const Color(0xFFEC407A); // pink — road running
      case ActivityProfile.trailMtb: return const Color(0xFFFF9800); // orange — high energy
      case ActivityProfile.mountaineering: return const Color(0xFF42A5F5); // blue — alpine
      case ActivityProfile.paragliding: return const Color(0xFFAB47BC); // purple — flight
      case ActivityProfile.kayak: return const Color(0xFF26C6DA); // cyan — water
      case ActivityProfile.equitation: return const Color(0xFF8D6E63); // saddle brown — equestrian
      case ActivityProfile.professional: return const Color(0xFFEF5350); // red — emergency-grade
    }
  }

  String _profileLabel(AppLocalizations l10n, ActivityProfile p) {
    switch (p) {
      case ActivityProfile.trekking: return l10n.profileTrekking;
      case ActivityProfile.running: return l10n.profileRunning;
      case ActivityProfile.trailMtb: return l10n.profileTrailMtb;
      case ActivityProfile.mountaineering: return l10n.profileMountaineering;
      case ActivityProfile.paragliding: return l10n.profileParagliding;
      case ActivityProfile.kayak: return l10n.profileKayak;
      case ActivityProfile.equitation: return l10n.profileEquitation;
      case ActivityProfile.professional: return l10n.profileProfessional;
    }
  }

  String _profileDescription(AppLocalizations l10n, ActivityProfile p) {
    switch (p) {
      case ActivityProfile.trekking: return l10n.profileTrekkingDesc;
      case ActivityProfile.running: return l10n.profileRunningDesc;
      case ActivityProfile.trailMtb: return l10n.profileTrailMtbDesc;
      case ActivityProfile.mountaineering: return l10n.profileMountaineeringDesc;
      case ActivityProfile.paragliding: return l10n.profileParaglidingDesc;
      case ActivityProfile.kayak: return l10n.profileKayakDesc;
      case ActivityProfile.equitation: return l10n.profileEquitationDesc;
      case ActivityProfile.professional: return l10n.profileProfessionalDesc;
    }
  }

  Widget _buildProfileSelector(AppLocalizations l10n) {
    final ActivityProfile current = PreferencesService().getActivityProfile();
    final String name = _profileLabel(l10n, current);
    return Semantics(
      button: true,
      label: '${l10n.activityProfileTitle}: $name',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => _showProfilePicker(l10n),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_profileIcon(current), size: 24, color: SosPalette.ink),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: SosPalette.ink, fontSize: 19, fontWeight: FontWeight.w700)),
                ),
                const Icon(Icons.expand_more_rounded, size: 24, color: SosPalette.ink2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showProfilePicker(AppLocalizations l10n) async {
    final ActivityProfile current = PreferencesService().getActivityProfile();
    final ActivityProfile? picked = await showModalBottomSheet<ActivityProfile>(
      context: context,
      backgroundColor: Colors.grey[900],
      isScrollControlled: true,
      // Below the status bar, and scrollable: in es, de, pl and ru the last
      // profile was cut off even at 100 % font size, and at 200 % half the
      // list could not be reached.
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.activityProfileTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  l10n.activityProfileSubtitle,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
              const SizedBox(height: 12),
              ...ActivityProfile.values.map((p) {
                final bool selected = p == current;
                final Color rowAccent = _profileColor(p);
                return InkWell(
                  onTap: () => Navigator.pop(ctx, p),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    color: selected ? rowAccent.withOpacity(0.10) : null,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _profileIcon(p),
                          color: selected ? rowAccent : Colors.white70,
                          size: 22,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _profileLabel(l10n, p),
                                style: TextStyle(
                                  color: selected ? rowAccent : Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _profileDescription(l10n, p),
                                style: const TextStyle(color: Colors.white60, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          Padding(
                            padding: const EdgeInsets.only(left: 8, top: 2),
                            child: Icon(Icons.check_circle, color: rowAccent, size: 20),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );

    if (picked == null || picked == current || !mounted) return;

    final bool confirmed = await _confirmProfileSwitch(l10n, picked);
    if (!confirmed || !mounted) return;

    await PreferencesService().saveActivityProfile(picked);
    if (!mounted) return;
    await _sosLogic.reapplyMonitoringConfig();
    if (mounted) setState(() {});
  }

  // Confirmation dialog shown when the user picks a different profile from
  // the bottom sheet. Profiles without impact detection
  // (paragliding/kayak/equitation) get a high-contrast warning since the user
  // is silently giving up automatic fall detection.
  Future<bool> _confirmProfileSwitch(
      AppLocalizations l10n, ActivityProfile target) async {
    final cfg = activityProfileConfigs[target]!;
    final Color accent = _profileColor(target);
    final bool hasImpact = cfg.impactDetectionEnabled;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Row(
          children: [
            Icon(_profileIcon(target), color: accent, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _profileLabel(l10n, target),
                style: TextStyle(
                    color: accent,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _kv(l10n.homeConfirmTitleImpact,
                hasImpact
                    ? l10n.homeConfirmValueOn(cfg.yellowThreshold.toInt())
                    : l10n.homeConfirmValueOff,
                emphasize: !hasImpact),
            if (hasImpact)
              _kv(l10n.homeConfirmTitleObservation, "${cfg.observationSeconds}s"),
            _kv(l10n.homeConfirmTitleGps,
                cfg.gpsIntervalSeconds < 60
                    ? "${cfg.gpsIntervalSeconds}s"
                    : "${cfg.gpsIntervalSeconds ~/ 60}min"),
            if (!hasImpact) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withOpacity(0.12),
                  border: Border.all(color: Colors.orangeAccent, width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.orangeAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.homeProfileNoFallWarning,
                        style: const TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.alertCancel,
                style: const TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.homeActionApply,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Widget _kv(String k, String v, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(k,
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: emphasize ? Colors.orangeAccent : Colors.white,
                fontSize: 14,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // How long without moving, against the limit: a thin bar inside the
  // inactivity switch, the figures in mono.
  Widget _buildTelemetryPanel(AppLocalizations l10n) {
    // Paused, nothing watches: a bar still counting would say otherwise.
    if (!_sosLogic.isInactivityMonitorActive || _sosLogic.isMonitoringPaused) {
      return const SizedBox.shrink();
    }
    final limit = _sosLogic.currentInactivityLimit;
    // Full while the alarm lasts, and never past the limit: "40 s / 30 s"
    // kept counting under the alarm (Jujol, 30-11).
    final int elapsed = _sosLogic.status == SOSStatus.preAlert
        ? limit
        : _sosLogic.inactivityElapsedSeconds.clamp(0, limit).toInt();
    final progress = (elapsed / limit).clamp(0.0, 1.0);
    return Semantics(
      label: l10n.inactivityTitle,
      value: '${_durationShort(elapsed)} / ${_durationShort(limit)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4,
                  backgroundColor: SosPalette.surface2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      progress > 0.8 ? SosPalette.amber : SosPalette.ink2),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${_durationShort(elapsed)} / ${_durationShort(limit)}',
                style: sosMono(13, color: SosPalette.ink2)),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveTrackingCard(AppLocalizations l10n) {
    if (!_sosLogic.isLiveTrackingActive) return const SizedBox.shrink();

    final nextSecs = _sosLogic.liveTrackingNextSendSeconds;
    final mins = nextSecs ~/ 60;
    final secs = (nextSecs % 60).toString().padLeft(2, '0');
    final timeStr = "${mins}m ${secs}s";
    final isTestMode = _sosLogic.liveTrackingIntervalMinutes <= 2;
    // Neutral: a colour only says a state (DESIGN.md §2); the test mode is amber.
    final accentColor = isTestMode ? SosPalette.amber : SosPalette.ink;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanDown: (_) => _liveTrackingHoldController.forward(),
      onPanEnd: (_) {
        if (_liveTrackingHoldController.status != AnimationStatus.completed) {
          _liveTrackingHoldController.reverse();
        }
      },
      onPanCancel: () => _liveTrackingHoldController.reverse(),
      child: AnimatedBuilder(
        animation: _liveTrackingHoldController,
        builder: (context, _) {
          final isHolding = _liveTrackingHoldController.value > 0;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: SosPalette.surface1,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isHolding ? SosPalette.ink : (isTestMode ? SosPalette.amber : SosPalette.line),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isTestMode)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(Icons.science, color: accentColor, size: 13),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            l10n.liveTrackingTestWarning("${_sosLogic.liveTrackingIntervalMinutes} min"),
                            style: TextStyle(color: accentColor, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Icon(Icons.my_location, color: accentColor, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.liveTrackingCardTitle,
                        style: TextStyle(color: accentColor, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                    // Was a bare 22 dp icon with no name; now a 48 dp button.
                    IconButton(
                      tooltip: l10n.a11yStopTracking,
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        _liveTrackingHoldController.reset();
                        _sosLogic.disableLiveTracking();
                      },
                      icon: const Icon(Icons.stop_circle_outlined, color: SosPalette.ink2, size: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Wrap: with a large font the button drops below the text
                // instead of squeezing it.
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.liveTrackingNextUpdate(timeStr),
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    // Was about 20 dp high with 11 px text; now a 48 dp touch
                    // target, larger text and a darker green for contrast.
                    ElevatedButton(
                      onPressed: () => _sosLogic.sendLiveCheckin(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[800],
                        foregroundColor: Colors.white,
                        minimumSize: const Size(64, 40),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      child: Text(l10n.btnImOkay),
                    ),
                  ],
                  ),
                ),
                if (isHolding) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: _liveTrackingHoldController.value,
                      minHeight: 4,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.redAccent),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // One indicator under the profile card. Screen readers heard only "1.00G",
  // "80%" or "--"; they now get a sentence, and the tap action when there is
  // one.
  Widget _statusIndicator({required String a11yLabel, VoidCallback? onTap, required Widget icon,
      required String value, required String text, bool valueIsWord = false}) {
    return Semantics(
      container: true,
      button: onTap != null,
      label: a11yLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: SosPalette.surface1,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value,
                      maxLines: 1,
                      style: valueIsWord
                          ? const TextStyle(color: SosPalette.ink2, fontSize: 16, fontWeight: FontWeight.w500)
                          : sosMono(18)),
                ),
                const SizedBox(height: 2),
                // One line, shrunk if it must: wrapped, "Searching…" broke
                // inside the word and fell out of the tile at 200 %.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(text, maxLines: 1, style: const TextStyle(fontSize: 13, color: SosPalette.ink2)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showGpsHelp(AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.blue),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.gpsHelpTitle)),
          ],
        ),
        content: SingleChildScrollView(child: Text(l10n.gpsHelpBody)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  Widget _buildStatusIcon({required IconData icon, required Color color, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }

  void _showRestrictedPermissionGuide(BuildContext context, String introText) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dialogPermissionTitle), 
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(introText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            const Divider(),
            const SizedBox(height: 10),
            Text(l10n.dialogPermissionStep1),
            const SizedBox(height: 8),
            Text(l10n.dialogPermissionStep2, style: const TextStyle(fontWeight: FontWeight.bold)), 
            const SizedBox(height: 8),
            Text(l10n.dialogPermissionStep3),
            const SizedBox(height: 8),
            Text(l10n.dialogPermissionStep4),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")),
          ElevatedButton(
            onPressed: () { Navigator.pop(ctx); openAppSettings(); },
            child: Text(l10n.btnGoToSettings),
          ),
        ],
      ),
    );
  }

  void _showSimplePermissionDialog(BuildContext context, String reason) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.notifications_off, color: Colors.orange), const SizedBox(width: 10), Expanded(child: Text(l10n.permDialogTitle))]),
        content: Text(reason), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")), ElevatedButton(onPressed: () { Navigator.pop(ctx); openAppSettings(); }, child: Text(l10n.btnGoToSettings))]
      ));
  }

  void _showSensorErrorDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.run_circle, color: Colors.orange), const SizedBox(width: 10), Expanded(child: Text(l10n.permDialogTitle))]),
        content: Text(l10n.permSensorsMissing), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")), ElevatedButton(onPressed: () { Navigator.pop(ctx); openAppSettings(); }, child: Text(l10n.btnGoToSettings))]
      ));
  }

  void _showBatteryDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.battery_alert, color: Colors.orange), const SizedBox(width: 10), Expanded(child: Text(l10n.batteryDialogTitle))]),
        content: Text(l10n.batteryDialogBody), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")), ElevatedButton(onPressed: () { Navigator.pop(ctx); _sosLogic.requestBatteryOptimizationIgnore(); }, child: Text(l10n.btnDisableBatterySaver))]
      ));
  }

  void _showBgLocationDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.location_off_outlined, color: Colors.orange), const SizedBox(width: 10), Expanded(child: Text(l10n.permBgLocationTitle))]),
        content: SingleChildScrollView(child: Text(l10n.bgLocationDialogBody)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")),
          ElevatedButton(onPressed: () { Navigator.pop(ctx); _sosLogic.requestBackgroundLocation(); }, child: Text(l10n.btnEnableBgLocation)),
        ]
      ));
  }

  void _showSmsLimitDialog(BuildContext context, AppLocalizations l10n) {
    final budget = _sosLogic.smsBudget;
    if (budget == null) return;
    final String body = budget.limit.alwaysConfirm
        ? l10n.smsLimitBodyAlways(budget.needed)
        : l10n.smsLimitBody(budget.limit.effectiveMaxCount, budget.needed, budget.partsPerContact);
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.speed, color: Colors.redAccent), const SizedBox(width: 10), Expanded(child: Text(l10n.smsLimitTitle))]),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")),
        ]
      ));
  }

  void _showDndDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.do_not_disturb_on_outlined, color: Colors.orange), const SizedBox(width: 10), Expanded(child: Text(l10n.dndDialogTitle))]),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dndDialogBody),
            if (_sosLogic.dndAccessHelps) ...[
              const SizedBox(height: 12),
              Text(l10n.dndAccessExplain),
            ],
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")),
          if (_sosLogic.dndAccessHelps)
            TextButton(onPressed: () { Navigator.pop(ctx); _sosLogic.openDndAccessSettings(); }, child: Text(l10n.dndAllowAccess)),
          ElevatedButton(onPressed: () { Navigator.pop(ctx); _sosLogic.openDndSettings(); }, child: Text(l10n.dndOpenSettings)),
        ]
      ));
  }

  void _showFullScreenIntentDialog(BuildContext context, AppLocalizations l10n) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
        title: Row(children: [const Icon(Icons.lock_open, color: Colors.orange), const SizedBox(width: 10), Expanded(child: Text(l10n.fullScreenIntentTitle))]),
        content: SingleChildScrollView(child: Text(l10n.fullScreenIntentBody)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK")),
          ElevatedButton(onPressed: () { Navigator.pop(ctx); _sosLogic.requestFullScreenIntentPermission(); }, child: Text(l10n.btnEnableFullScreenIntent)),
        ]
      ));
  }

  void _showSmsRequiredError(BuildContext context, AppLocalizations l10n) {
    _triggerErrorHaptic();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.permSmsMissing, style: const TextStyle(color: Colors.white)), backgroundColor: Colors.red[800], behavior: SnackBarBehavior.floating,
        action: SnackBarAction(label: l10n.menuSettings, textColor: Colors.white, onPressed: () => _showRestrictedPermissionGuide(context, l10n.permSmsMissing))));
  }

  void _showErrorSnackBar(BuildContext context, String msg, {required String actionLabel, required VoidCallback onAction}) {
    _triggerErrorHaptic();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [const Icon(Icons.error_outline, color: Colors.white), const SizedBox(width: 10), Expanded(child: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis))]), 
        backgroundColor: Colors.red[800], behavior: SnackBarBehavior.floating,
        action: SnackBarAction(label: actionLabel, textColor: Colors.white, onPressed: onAction)));
  }

  void _showKeepAliveWarning(BuildContext context, AppLocalizations l10n) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    // El auto-cierre interno del SnackBar solo arranca al terminar su animación
    // de entrada; los rebuilds continuos de la telemetría (GPS/batería) lo
    // interrumpen y el temporizador de 6s nunca se arma → el banner se queda
    // pegado tapando los toggles. Lo cerramos con un Timer propio (reloj de
    // pared), inmune a los rebuilds, y damos al SnackBar duración larga para que
    // su timer frágil no compita. Ver deuda técnica B3 (throttle notifyListeners).
    final controller = messenger.showSnackBar(SnackBar(
        content: Text(l10n.warningKeepAlive, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange[900], behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16), duration: const Duration(days: 1),
        action: SnackBarAction(label: "OK", textColor: Colors.white, onPressed: () { messenger.clearSnackBars(); })));
    Timer(const Duration(seconds: 12), () { controller.close(); });
  }
}

/// A title that wraps between words but never inside one. Only when a single
/// word is wider than the whole line (a long name at 200 % on a small phone,
/// e.g. "Профессиональный") is this one text scaled down, just enough for that
/// word to fit; everywhere else it keeps the user's font size.
class _WholeWordsText extends StatelessWidget {
  const _WholeWordsText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final TextScaler scaler = MediaQuery.textScalerOf(context);
      final TextStyle base = DefaultTextStyle.of(context).style.merge(style);
      double widest = 0;
      for (final String word in text.split(RegExp(r'\s+'))) {
        if (word.isEmpty) continue;
        final TextPainter tp = TextPainter(
          text: TextSpan(text: word, style: base),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        if (tp.width > widest) widest = tp.width;
        tp.dispose();
      }
      final double fit = constraints.maxWidth.isFinite && widest > constraints.maxWidth
          ? constraints.maxWidth / widest
          : 1.0;
      return Text(
        text,
        style: fit < 1.0 ? style.copyWith(fontSize: (base.fontSize ?? 14) * fit * 0.98) : style,
      );
    });
  }
}