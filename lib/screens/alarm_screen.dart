import 'dart:async';
import 'package:flutter/material.dart';
import 'package:oksigenia_sos/theme/sos_theme.dart';
import 'package:provider/provider.dart';
import 'package:oksigenia_sos/logic/sos_logic.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import 'package:oksigenia_sos/logic/alert_cause.dart';
import 'package:oksigenia_sos/widgets/paraglider_glyph.dart';
import 'package:oksigenia_sos/widgets/status_band.dart';
import 'package:vibration/vibration.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> with TickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _countdownController;

  VoidCallback? _statusListener;
  late SOSLogic _logic;
  // Kept here: the listener may run while this route is being taken away.
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void initState() {
    super.initState();

    _logic = context.read<SOSLogic>();

    double totalSeconds = 30.0;
    double remaining = _logic.currentCountdownSeconds.toDouble();
    double startValue = (remaining / totalSeconds).clamp(0.0, 1.0);

    _countdownController = AnimationController(
      vsync: this,
      duration: Duration(seconds: totalSeconds.toInt()),
    )..reverse(from: startValue);

    // Close when it is sent or cancelled. scanning and error do NOT close:
    // the screen renders them ("Sending…" / failure with retry).
    _statusListener = () {
      if (!mounted) return;
      final currentStatus = _logic.status;
      // Idle is ready, or locationFixed once the passive GPS has a fix: with a
      // fix the landing question closed and the screen stayed, painted as an
      // alarm (Pixel, 29-11). The landing question keeps it while idle.
      final bool idle =
          currentStatus == SOSStatus.ready || currentStatus == SOSStatus.locationFixed;
      // Only while it is the screen in front: after "I'm OK" the way out is
      // already on top (cancelSOS pushes it) and the last notify of the cancel
      // closed it at once (Pixel, 18-12-2026).
      if ((currentStatus == SOSStatus.sent || idle) && !_logic.landingAskActive) {
        if ((_route?.isCurrent ?? false) && Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }
    };
    _logic.addListener(_statusListener!);
    // In front now: the notification's heads-up no longer covers the top.
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _logic.alarmScreenShown());
  }

  // Another app in front (the vario after landing): the notification is all
  // one sees, so it goes loud again; back here, quiet.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _logic.alarmScreenShown(true);
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _logic.alarmScreenShown(false);
    }
  }

  Future<void> _triggerSuccessHaptic() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 50, 50, 50]);
      }
    } catch (e) {
      debugPrint("Error vibración: $e");
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_statusListener != null) _logic.removeListener(_statusListener!);
    _countdownController.dispose();
    super.dispose();
  }

  String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  IconData _causeIcon(AlertCause c) => switch (c) {
        AlertCause.fall => Icons.personal_injury_rounded,
        AlertCause.inactivity => Icons.timer_outlined,
        AlertCause.manual => Icons.sos_rounded,
        AlertCause.landing => Icons.paragliding,
        // The exit plan's deadline (DESIGN.md §9).
        AlertCause.overdue => Icons.hiking_rounded,
      };

  /// The alarm asks the same question as the landing check will (DESIGN.md
  /// §4): what happened at the top, the countdown in amber mono with its ring,
  /// and at the bottom, where the thumb is, "Get help now" and "I'm OK", both
  /// held for a second so a brush in the pocket neither cancels nor sends.
  @override
  Widget build(BuildContext context) {
    final logic = context.watch<SOSLogic>();
    final l10n = AppLocalizations.of(context)!;

    final bool isSending = logic.status == SOSStatus.scanning;
    final bool isError = logic.status == SOSStatus.error;
    // "Did you land safely?" (issue #14): the same screen, minutes to answer
    // instead of seconds, and walking off answers it too.
    final bool asking = logic.landingAskActive;
    final AlertCause cause = asking ? AlertCause.landing : logic.lastTrigger;

    final String question = isError
        ? l10n.alarmSendFailed
        : cause == AlertCause.landing
            ? l10n.landingQuestion
            : l10n.alarmQuestion;
    final String what = isError
        ? l10n.statusSendFailedBody
        : isSending
            ? l10n.alarmSendingNow
            : asking
                ? l10n.landingWhat
                : switch (cause) {
                    AlertCause.fall => l10n.alarmWhatFall,
                    AlertCause.inactivity =>
                      l10n.alarmWhatInactivity(SOSLogic.durationShort(logic.currentInactivityLimit)),
                    AlertCause.manual => l10n.alarmWhatManual,
                    AlertCause.landing => l10n.alertLandingBody,
                    AlertCause.overdue => l10n.alarmWhatOverdue(_hm(logic.planBack ?? DateTime.now())),
                  };

    final mq = MediaQuery.of(context);
    // Short screens (360×640 and similar) get smaller pieces; the font scale
    // is capped on this one screen and the top scrolls, while the two buttons
    // stay pinned at the bottom, outside the scroll, so a shaky hold is never
    // taken for a drag.
    final bool compact = mq.size.height < 700;
    final double ring = compact ? 130 : 180;
    return MediaQuery(
      data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
      child: Scaffold(
        backgroundColor: SosPalette.black,
        body: PopScope(
          canPop: false,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The landing check has its own wing, drawn for it at
                        // 72 (44 on short screens): Material's glyph, made for
                        // 24, looked crude that large. The other causes at 60.
                        if (cause == AlertCause.landing && !isError)
                          ParagliderGlyph(size: compact ? 44 : 72, color: SosPalette.ink)
                        else
                          Icon(isError ? Icons.sms_failed_rounded : _causeIcon(cause),
                              size: compact ? 44 : 60,
                              color: isError ? SosPalette.sosText : SosPalette.ink),
                        SizedBox(height: compact ? 8 : 14),
                        Text(question,
                            style: TextStyle(
                                color: SosPalette.ink,
                                fontSize: compact ? 30 : 36,
                                fontWeight: FontWeight.w800,
                                height: 1.1)),
                        const SizedBox(height: 8),
                        Text(what, style: const TextStyle(color: SosPalette.ink2, fontSize: 17, height: 1.3)),
                        SizedBox(height: compact ? 16 : 28),
                        if (isError)
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => logic.sendSOS(),
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(l10n.btnRetry),
                            ),
                          )
                        else if (isSending)
                          Center(
                            child: SizedBox(
                              width: ring,
                              height: ring,
                              child: const Padding(
                                padding: EdgeInsets.all(20),
                                child: CircularProgressIndicator(
                                  strokeWidth: 10,
                                  backgroundColor: Colors.white12,
                                  valueColor: AlwaysStoppedAnimation<Color>(SosPalette.ink),
                                ),
                              ),
                            ),
                          )
                        else if (asking) ...[
                          Text(l10n.alarmIfNoAnswer,
                              style: const TextStyle(color: SosPalette.ink2, fontSize: 16, height: 1.3)),
                          const SizedBox(height: 8),
                          Text(
                            '${logic.landingAskSecondsLeft ~/ 60}:'
                            '${(logic.landingAskSecondsLeft % 60).toString().padLeft(2, '0')}',
                            style: sosMono(compact ? 56 : 72, color: SosPalette.amber, height: 1.0),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: logic.landingWindowS > 0
                                  ? (logic.landingAskSecondsLeft / logic.landingWindowS).clamp(0.0, 1.0)
                                  : 0,
                              minHeight: 6,
                              backgroundColor: Colors.white12,
                              valueColor: const AlwaysStoppedAnimation<Color>(SosPalette.amber),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(l10n.landingWalkHint,
                              style: const TextStyle(color: SosPalette.ink2, fontSize: 15, height: 1.3)),
                        ]
                        else ...[
                          Text(l10n.alarmIfNoAnswer,
                              style: const TextStyle(color: SosPalette.ink2, fontSize: 16, height: 1.3)),
                          const SizedBox(height: 12),
                          Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // The seconds are read from the number; the
                                // ring's percentage only confused screen readers.
                                ExcludeSemantics(
                                  child: SizedBox(
                                    width: ring,
                                    height: ring,
                                    child: AnimatedBuilder(
                                      animation: _countdownController,
                                      builder: (context, child) => CircularProgressIndicator(
                                        value: _countdownController.value,
                                        strokeWidth: 12,
                                        backgroundColor: Colors.white12,
                                        valueColor: const AlwaysStoppedAnimation<Color>(SosPalette.amber),
                                      ),
                                    ),
                                  ),
                                ),
                                Text('${logic.currentCountdownSeconds}',
                                    style: sosMono(compact ? 56 : 72, color: SosPalette.amber, height: 1.0)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isSending && !isError) ...[
                        HoldButton(
                          label: l10n.alarmHelpNow,
                          hint: l10n.holdHint,
                          minHeight: compact ? 84 : 104,
                          radius: 26,
                          borderColor: SosPalette.sosText,
                          borderWidth: 2.5,
                          labelSize: 22,
                          fill: SosPalette.sosText.withValues(alpha: 0.30),
                          duration: const Duration(seconds: 1),
                          onConfirmed: () => asking ? logic.landingHelpNow() : logic.sendNow(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      HoldButton(
                        label: l10n.alarmImOk,
                        hint: l10n.holdHint,
                        minHeight: compact ? 120 : 168,
                        radius: 26,
                        background: SosPalette.green,
                        borderColor: SosPalette.green,
                        ink: SosPalette.onGreen,
                        hintColor: SosPalette.onGreen,
                        labelSize: 30,
                        fill: SosPalette.onGreen.withValues(alpha: 0.22),
                        duration: const Duration(seconds: 1),
                        onConfirmed: () {
                          _triggerSuccessHaptic();
                          if (asking) {
                            logic.landingOk();
                          } else {
                            // An inactivity alarm still counting down: the way
                            // out, so the next stop does not set it off again.
                            logic.cancelSOS(
                                imOk: true,
                                wayOut: cause == AlertCause.inactivity &&
                                    logic.status == SOSStatus.preAlert);
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.volume_up_rounded, size: 16, color: SosPalette.ink2),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(l10n.alarmSoundsUntil,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: SosPalette.ink2, fontSize: 13)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
