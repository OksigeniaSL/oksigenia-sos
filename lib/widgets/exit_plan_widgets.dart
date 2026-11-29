// The exit plan on Home (step 7; DESIGN.md §4, «El plan de salida»): the row
// that opens the plan screen, and the card of the plan running, with "I'm
// back" and "I'll be late". Sylvia keeps the plan; these only show it and
// pass on what the person does.
import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../logic/exit_plan.dart';
import '../logic/sos_logic.dart';
import '../theme/sos_theme.dart';
import '../utils/phone_utils.dart';
import 'status_band.dart';

String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "27:12", or "1:27:12" from an hour up.
String _countdown(Duration d) {
  final int s = d.inSeconds < 0 ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return s >= 3600 ? '${s ~/ 3600}:${two((s % 3600) ~/ 60)}:${two(s % 60)}' : '${s ~/ 60}:${two(s % 60)}';
}

/// [template] with "{x}" turned into the figure in mono, for "Back at 17:45".
/// The localized text is built with a marker in place of the figure and cut
/// there, so the words stay where each language puts them.
Widget _withMono(String Function(String) template, String figure,
    {required TextStyle style, required TextStyle mono}) {
  const String mark = '\u0000';
  final List<String> parts = template(mark).split(mark);
  return Text.rich(TextSpan(style: style, children: [
    TextSpan(text: parts.first),
    TextSpan(text: figure, style: mono),
    if (parts.length > 1) TextSpan(text: parts.sublist(1).join(figure)),
  ]));
}

/// Where the plan starts: under the two switches, before "Hold to stop
/// everything". A thing one does, not a mode: a button, not a switch.
class ExitPlanRow extends StatelessWidget {
  final VoidCallback onOpen;
  const ExitPlanRow({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: SosPalette.surface1,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onOpen,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(children: [
                const Icon(Icons.route_rounded, color: SosPalette.ink),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l10n.planRowTitle,
                        style: const TextStyle(color: SosPalette.ink, fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(l10n.planRowSub, style: const TextStyle(color: SosPalette.ink2, fontSize: 14)),
                  ]),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: onOpen,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SosPalette.ink,
                    side: const BorderSide(color: SosPalette.ink3, width: 1.5),
                    minimumSize: const Size(56, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(l10n.planRowAction, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The plan running, right under the band: its own card, not a state of
/// the band (the band says whether the sensors watch; a plan can run with
/// protection paused). Amber once the return time has gone by.
class ExitPlanCard extends StatefulWidget {
  final SOSLogic logic;
  const ExitPlanCard({super.key, required this.logic});

  @override
  State<ExitPlanCard> createState() => _ExitPlanCardState();
}

class _ExitPlanCardState extends State<ExitPlanCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    // The countdown to the deadline, and the switch to amber at the return
    // time, without waiting for anything else to repaint Home.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _back(AppLocalizations l10n) async {
    final messenger = ScaffoldMessenger.of(context);
    final (int told, int waiting) = await widget.logic.planImBack();
    // Say only what happened: told, told when there is signal, or nobody to
    // tell because the plan never reached anyone (Pixel, 29-11: it said "I've
    // told them" with no SMS sent).
    messenger.showSnackBar(SnackBar(
        content: Text(told > 0
            ? l10n.planEnded
            : waiting > 0
                ? l10n.planEndedNoSignal
                : l10n.planEndedNotSent)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final logic = widget.logic;
    final DateTime? back = logic.planBack;
    final DateTime? deadline = logic.planDeadline;
    if (back == null || deadline == null) return const SizedBox.shrink();
    final DateTime now = DateTime.now();
    final bool overdue = logic.planReminded || !now.isBefore(back);
    final Color bg = overdue ? SosPalette.amber : SosPalette.surface1;
    final Color ink = overdue ? SosPalette.onAmber : SosPalette.ink;
    final Color ink2 = overdue ? SosPalette.onAmber : SosPalette.ink2;

    // The send line: all reached, some, or none yet (no signal at the start).
    final int total = logic.planRecipients.length;
    final int reached = logic.planReached.length.clamp(0, total);
    final bool trying = logic.planQueued.isNotEmpty && logic.planQueuedKind != 'back';
    final (IconData sendIcon, Color sendColor, String sendText) = trying
        ? (reached == 0
            ? (Icons.signal_cellular_off_rounded, overdue ? SosPalette.onAmber : SosPalette.amber, l10n.planSentNone)
            : (Icons.schedule_rounded, overdue ? SosPalette.onAmber : SosPalette.amber,
                l10n.planSentSome('$reached', '$total')))
        : (Icons.check_circle_rounded, ink2, total == 1 ? l10n.planSentOne : l10n.planSentAll('$total'));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showPlanDetailSheet(context, logic),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.route_rounded, color: ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (overdue)
                      Text(l10n.planOverdueTitle(_hm(back)),
                          style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w700))
                    else
                      _withMono(l10n.planCardBack, _hm(back),
                          style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w700),
                          mono: sosMono(22, color: ink)),
                    const SizedBox(height: 4),
                    if (overdue)
                      _withMono(l10n.planAlertIn, _countdown(deadline.difference(now)),
                          style: TextStyle(color: ink2, fontSize: 15, fontWeight: FontWeight.w600),
                          mono: sosMono(18, color: ink))
                    else
                      Text(l10n.planCardIfNot(_hm(deadline)), style: TextStyle(color: ink2, fontSize: 14)),
                  ]),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Icon(sendIcon, size: 18, color: sendColor),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(sendText,
                        style: TextStyle(color: overdue ? ink : ink2, fontSize: 14, fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: HoldButton(
                    label: l10n.planBack,
                    hint: l10n.holdHint,
                    // It ends the plan and tells the contacts: held, so a brush
                    // in the pocket does not do it.
                    duration: const Duration(seconds: 1),
                    minHeight: 64,
                    background: SosPalette.green,
                    borderColor: SosPalette.green,
                    fill: const Color(0xFF1E9E50),
                    ink: SosPalette.onGreen,
                    hintColor: SosPalette.onGreen,
                    labelSize: 17,
                    onConfirmed: () => _back(l10n),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: OutlinedButton(
                      onPressed: () => showPlanLateSheet(context, logic),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ink,
                        side: BorderSide(color: overdue ? SosPalette.onAmber : SosPalette.ink3, width: 1.5),
                        minimumSize: const Size(56, 64),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: Text(l10n.planLate,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// "I'll be late": three large buttons, each with the time it leaves.
Future<void> showPlanLateSheet(BuildContext context, SOSLogic logic) async {
  final l10n = AppLocalizations.of(context)!;
  final DateTime? back = logic.planBack;
  if (back == null) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: SosPalette.surface2,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.planLateTitle,
              style: const TextStyle(color: SosPalette.ink, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final int m in planLateStepsMin) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: SosPalette.surface1,
                  foregroundColor: SosPalette.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  logic.planLate(m);
                },
                child: Text(
                  l10n.planLateOption(
                      SOSLogic.durationShort(m * 60),
                      _hm(planLateTimes(back: back, now: DateTime.now(), minutes: m, marginMin: 0).$1)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ]),
      ),
    ),
  );
}

/// The plan's sends, one per contact, as after an SOS, and a line that says
/// the plan counts on the phone whatever the SMS does.
Future<void> showPlanDetailSheet(BuildContext context, SOSLogic logic) async {
  final l10n = AppLocalizations.of(context)!;
  await logic.refreshPlan();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: SosPalette.surface2,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: StatefulBuilder(builder: (ctx, setSheet) {
        final Set<String> reached = {for (final n in logic.planReached) normalizePhoneE164(n)};
        final Set<String> queued = {for (final n in logic.planQueued) normalizePhoneE164(n)};
        final DateTime? next = logic.planRetryNextAt;
        String wait() => _countdown(next == null ? Duration.zero : next.difference(DateTime.now()));
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l10n.planRowTitle,
                style: const TextStyle(color: SosPalette.ink, fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: SosPalette.surface1, borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                for (final c in logic.planRecipients) ...[
                  if (c != logic.planRecipients.first) const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(c, style: sosMono(15)),
                        if (reached.contains(normalizePhoneE164(c)))
                          _status(Icons.check_rounded, SosPalette.ink2, l10n.sentStatusSent)
                        else if (queued.contains(normalizePhoneE164(c)))
                          _status(Icons.signal_cellular_off_rounded, SosPalette.amber,
                              next != null ? l10n.sentStatusRetrying(wait()) : l10n.sentStatusNotSent)
                        else
                          _status(Icons.error_outline_rounded, SosPalette.sosText, l10n.sentStatusNotSent),
                      ],
                    ),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 14),
            Text(l10n.planDetailCalm, style: const TextStyle(color: SosPalette.ink2, fontSize: 15, height: 1.3)),
          ]),
        );
      }),
    ),
  );
}

Widget _status(IconData icon, Color color, String word) => Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 6),
      Text(word, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
    ]);
