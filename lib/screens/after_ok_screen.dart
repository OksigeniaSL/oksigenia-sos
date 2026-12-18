import 'package:flutter/material.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import 'package:oksigenia_sos/logic/inactivity_times.dart';
import 'package:oksigenia_sos/logic/sos_logic.dart';
import 'package:oksigenia_sos/theme/sos_theme.dart';
import 'package:oksigenia_sos/widgets/status_band.dart';
import 'package:provider/provider.dart';

/// After "I'm OK" in an inactivity alarm (Jujol's mock-ups, 18-12-2026): a
/// short screen, so a runner whose stop set it off can keep it from going off
/// again instead of switching the app off. Not another alarm: no amber, no
/// countdown. "Pause 15 min" (held, as every pause), "Switch to" the next time
/// and "Leave it as it is", last, where the thumb was on "I'm OK". It closes by
/// itself after 30 s and leaves everything as it was, except with TalkBack.
class AfterOkScreen extends StatefulWidget {
  const AfterOkScreen({super.key});

  @override
  State<AfterOkScreen> createState() => _AfterOkScreenState();
}

class _AfterOkScreenState extends State<AfterOkScreen> with SingleTickerProviderStateMixin {
  static const Duration _pause = Duration(minutes: 15);
  static const Duration _autoClose = Duration(seconds: 30);

  late final SOSLogic _logic = context.read<SOSLogic>();
  late final AnimationController _left = AnimationController(vsync: this, duration: _autoClose, value: 1.0);
  // The finger that has just let go of "I'm OK" must not pick anything.
  bool _ready = false;
  bool _closed = false;
  // TalkBack on: no closing by itself and no bar. Asked to Android, see
  // SOSLogic.touchExplorationEnabled; until it answers, the 30 s wait.
  bool? _talkBack;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _ready = true);
    });
    _left.addStatusListener((s) {
      if (s == AnimationStatus.dismissed) _close('closed by itself');
    });
    // TalkBack takes its time to read it all: no closing by itself.
    _logic.touchExplorationEnabled().then((bool on) {
      if (!mounted) return;
      setState(() => _talkBack = on);
      if (!on) _left.reverse();
    });
  }

  @override
  void dispose() {
    _left.dispose();
    // Back to the lock screen, unless another alarm came on top meanwhile.
    _logic.afterOkClosed();
    super.dispose();
  }

  void _close(String why) {
    if (_closed || !mounted) return;
    _closed = true;
    _logic.logAfterOk(why);
    final ModalRoute<dynamic>? route = ModalRoute.of(context);
    if (route == null) return;
    // Another alarm may be on top by now: take this screen away under it,
    // never pop the alarm.
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else if (route.isActive) {
      Navigator.of(context).removeRoute(route);
    }
  }

  String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // "45 min", never split over two lines.
  static String _d(int seconds) => SOSLogic.durationShort(seconds).replaceAll(' ', '\u00a0');

  // A text with its {time} in the numbers' mono.
  TextSpan _withTime(String Function(String) text, String time, TextStyle style) {
    const String mark = '\u0000';
    final List<String> parts = text(mark).split(mark);
    return TextSpan(style: style, children: [
      TextSpan(text: parts.first),
      if (parts.length > 1) ...[
        TextSpan(text: time, style: sosMono(style.fontSize ?? 15, color: style.color ?? SosPalette.ink, height: style.height ?? 1.3)),
        TextSpan(text: parts.sublist(1).join(mark)),
      ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final SOSLogic logic = context.watch<SOSLogic>();
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final int limit = logic.currentInactivityLimit;
    final int? next = nextInactivityLimit(limit);
    final String back = _hm(DateTime.now().add(_pause));

    const TextStyle detail = TextStyle(fontSize: 15, height: 1.3);
    Widget option({
      required IconData icon,
      required String title,
      required InlineSpan sub,
      String? hold,
      required Color ink,
      Color? subInk,
    }) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 32, color: ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title,
                        style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w800, height: 1.15)),
                    const SizedBox(height: 2),
                    Text.rich(sub, style: detail.copyWith(color: subInk ?? ink)),
                    if (hold != null) ...[
                      const SizedBox(height: 2),
                      Text(hold,
                          style: TextStyle(
                              color: ink.withValues(alpha: 0.85), fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );

    Widget tapCard({
      required String semantics,
      required VoidCallback onTap,
      required Widget child,
      required double minHeight,
      Color? background,
      BorderSide? border,
    }) =>
        Semantics(
          container: true,
          button: true,
          label: semantics,
          excludeSemantics: true,
          onTap: onTap,
          child: Material(
            color: background ?? Colors.transparent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26), side: border ?? BorderSide.none),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(constraints: BoxConstraints(minHeight: minHeight), child: child),
            ),
          ),
        );

    final String pauseTitle = l10n.afterOkPause(_d(_pause.inSeconds));
    final String pauseSub = l10n.afterOkPauseUntil(back);
    final String keepSub = l10n.afterOkKeepDetail(_d(limit));

    final Widget options = IgnorePointer(
      ignoring: !_ready,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.afterOkHeading,
                style: const TextStyle(
                    color: SosPalette.ink, fontSize: 20, fontWeight: FontWeight.w700, height: 1.2)),
          ),
          const SizedBox(height: 16),
          HoldButton(
            label: '$pauseTitle. $pauseSub',
            hint: l10n.pauseHoldHint,
            duration: const Duration(seconds: 1),
            minHeight: 88,
            radius: 26,
            background: SosPalette.blue,
            borderColor: SosPalette.blue,
            ink: SosPalette.onBlue,
            fill: SosPalette.onBlue.withValues(alpha: 0.18),
            onConfirmed: () async {
              if (_closed) return;
              await logic.pauseMonitoring(_pause);
              _close('pause ${_pause.inMinutes} min');
            },
            child: option(
              icon: Icons.pause_circle_outline_rounded,
              title: pauseTitle,
              sub: _withTime(l10n.afterOkPauseUntil, back, detail.copyWith(color: SosPalette.onBlue)),
              hold: l10n.holdHint,
              ink: SosPalette.onBlue,
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            tapCard(
              semantics: '${l10n.afterOkLonger(_d(next))}. ${l10n.afterOkLongerDetail}',
              minHeight: 88,
              border: const BorderSide(color: SosPalette.ink, width: 2),
              onTap: () async {
                if (_closed) return;
                await logic.setInactivityLimit(next);
                _close('switch to ${next ~/ 60} min');
              },
              child: option(
                icon: Icons.more_time_rounded,
                title: l10n.afterOkLonger(_d(next)),
                sub: TextSpan(text: l10n.afterOkLongerDetail),
                ink: SosPalette.ink,
                subInk: SosPalette.ink2,
              ),
            ),
          ],
          const SizedBox(height: 14),
          tapCard(
            semantics: '${l10n.afterOkKeep}. $keepSub',
            minHeight: 96,
            background: SosPalette.surface2,
            onTap: () => _close('left as it is'),
            child: option(
              icon: Icons.check_rounded,
              title: l10n.afterOkKeep,
              sub: TextSpan(text: keepSub),
              ink: SosPalette.ink,
              subInk: SosPalette.ink2,
            ),
          ),
          const SizedBox(height: 14),
          if (_talkBack == false)
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: AnimatedBuilder(
                  animation: _left,
                  builder: (context, _) => LinearProgressIndicator(
                    value: _left.value,
                    minHeight: 3,
                    backgroundColor: SosPalette.surface2,
                    valueColor: const AlwaysStoppedAnimation<Color>(SosPalette.ink3),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(l10n.afterOkAutoClose,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SosPalette.ink2, fontSize: 14, height: 1.3)),
        ],
      ),
    );

    // Read as one: "OK, I'm still watching. Your contacts haven't received anything."
    final Widget top = MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, size: 36, color: SosPalette.green),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(l10n.afterOkTitle,
                      style: const TextStyle(
                          color: SosPalette.ink, fontSize: 24, fontWeight: FontWeight.w800, height: 1.15)),
                ),
                const SizedBox(height: 2),
                Text(l10n.afterOkNobody,
                    style: const TextStyle(color: SosPalette.ink2, fontSize: 16, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: SosPalette.black,
      body: PopScope(
        // Back is "Leave it as it is".
        canPop: true,
        onPopInvokedWithResult: (bool didPop, Object? _) {
          if (didPop && !_closed) {
            _closed = true;
            _logic.logAfterOk('back');
          }
        },
        child: SafeArea(
          // Holding or touching stops the 30 s; letting go starts them again.
          child: Listener(
            onPointerDown: (_) => _left.stop(),
            onPointerUp: (_) => _restart(),
            onPointerCancel: (_) => _restart(),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 32),
                  // The question at the top, the options at the bottom, where
                  // the thumb is; at 200 % it all grows downwards and scrolls.
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      top,
                      Padding(padding: const EdgeInsets.only(top: 28), child: options),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _restart() {
    if (_closed || !mounted || _talkBack != false) return;
    if (_left.value > 0 && !_left.isAnimating) _left.reverse();
  }
}
