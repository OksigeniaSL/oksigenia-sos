// The exit plan screen (step 7; DESIGN.md §4, «El plan de salida»): when the
// person will be back, how long after that the contacts are alerted, an
// optional route, who gets it, the SMS as it leaves, and "Send the plan".
import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../logic/exit_plan.dart';
import '../logic/sos_logic.dart';
import '../services/preferences_service.dart';
import '../theme/sos_theme.dart';

class ExitPlanScreen extends StatefulWidget {
  final SOSLogic logic;
  const ExitPlanScreen({super.key, required this.logic});

  @override
  State<ExitPlanScreen> createState() => _ExitPlanScreenState();
}

class _ExitPlanScreenState extends State<ExitPlanScreen> {
  late DateTime _back = defaultPlanReturn(DateTime.now());
  int _margin = defaultPlanMarginMin;
  final TextEditingController _note = TextEditingController();
  late final List<String> _contacts = PreferencesService().getContacts();
  late final Set<String> _chosen = {..._contacts};
  Timer? _repeat;
  Timer? _debounce;
  Timer? _clock;
  Future<(String, int)>? _preview;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _refreshPreview(now: true);
    // "in 3 h 05 min" stays true while the screen is open.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _debounce?.cancel();
    _clock?.cancel();
    _note.dispose();
    super.dispose();
  }

  void _refreshPreview({bool now = false}) {
    _debounce?.cancel();
    void go() {
      if (!mounted) return;
      setState(() => _preview =
          widget.logic.planPreview(back: _back, marginMin: _margin, note: _note.text));
    }

    if (now) {
      go();
    } else {
      _debounce = Timer(const Duration(milliseconds: 300), go);
    }
  }

  // At least 15 min from now (DESIGN.md §4).
  DateTime get _earliest => DateTime.now().add(const Duration(minutes: 15));

  void _step(int minutes) {
    DateTime t = _back.add(Duration(minutes: minutes));
    if (t.isBefore(_earliest)) return;
    setState(() => _back = t);
    _refreshPreview();
  }

  void _startRepeat(int minutes) {
    _repeat?.cancel();
    _repeat = Timer.periodic(const Duration(milliseconds: 140), (_) => _step(minutes));
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  Future<void> _pickTime() async {
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_back),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return;
    final DateTime now = DateTime.now();
    DateTime d = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    // An earlier time than now is tomorrow's.
    if (d.isBefore(_earliest)) d = d.add(const Duration(days: 1));
    setState(() => _back = d);
    _refreshPreview();
  }

  String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  // "3 h 05 min", "45 min".
  String _span(Duration d) {
    final int mins = (d.inSeconds / 60).ceil().clamp(0, 100000);
    final int h = mins ~/ 60, m = mins % 60;
    return h > 0 ? '$h h ${m.toString().padLeft(2, '0')} min' : '$m min';
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    await widget.logic.startPlan(
      back: _back,
      marginMin: _margin,
      note: _note.text,
      // In the order of the contacts list, not of the taps.
      recipients: [for (final c in _contacts) if (_chosen.contains(c)) c],
    );
    if (mounted) Navigator.of(context).pop();
  }

  Widget _roundButton(IconData icon, String label, int minutes) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: () => _step(minutes),
          onLongPressStart: (_) => _startRepeat(minutes),
          onLongPressEnd: (_) => _stopRepeat(),
          onLongPressCancel: _stopRepeat,
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(color: SosPalette.surface2, shape: BoxShape.circle),
            child: Icon(icon, color: SosPalette.ink, size: 28),
          ),
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: SosPalette.ink2, fontSize: 16)),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final DateTime deadline = _back.add(Duration(minutes: _margin));
    final bool none = _chosen.isEmpty;

    return Scaffold(
      backgroundColor: SosPalette.black,
      appBar: AppBar(
        backgroundColor: SosPalette.black,
        foregroundColor: SosPalette.ink,
        title: Text(l10n.planScreenTitle),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            // The end of the list clear of the send button: its height and 16.
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 64 + 16), children: [
              // 1. When the person will be back.
              _label(l10n.planBackAtLabel),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _roundButton(Icons.remove_rounded, '−15 min', -15),
                Expanded(
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pickTime,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(_hm(_back), style: sosMono(56)),
                        ),
                      ),
                    ),
                  ),
                ),
                _roundButton(Icons.add_rounded, '+15 min', 15),
              ]),
              Center(
                child: Text(l10n.planIn(_span(_back.difference(DateTime.now()))),
                    style: const TextStyle(color: SosPalette.ink2, fontSize: 15)),
              ),
              const SizedBox(height: 24),

              // 2. When the contacts are alerted if not back.
              _label(l10n.planDeadlineLabel),
              Text(_hm(deadline), style: sosMono(28)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final int m in planMarginsMin)
                  ChoiceChip(
                    label: Text(SOSLogic.durationShort(m * 60)),
                    selected: m == _margin,
                    showCheckmark: true,
                    checkmarkColor: SosPalette.onGreen,
                    selectedColor: SosPalette.green,
                    backgroundColor: SosPalette.surface1,
                    labelStyle: TextStyle(
                        color: m == _margin ? SosPalette.onGreen : SosPalette.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 15),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    onSelected: (_) {
                      setState(() => _margin = m);
                      _refreshPreview();
                    },
                  ),
              ]),
              const SizedBox(height: 24),

              // 3. The route, optional.
              TextField(
                controller: _note,
                maxLength: planNoteMaxChars,
                style: const TextStyle(color: SosPalette.ink, fontSize: 16),
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.planRouteLabel,
                  hintText: l10n.planRouteHint,
                  filled: true,
                  fillColor: SosPalette.surface1,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onChanged: (_) => _refreshPreview(),
              ),
              const SizedBox(height: 16),

              // 4. Who gets it.
              _label(l10n.planWhoLabel),
              if (_contacts.isEmpty)
                Text(l10n.planNoContacts, style: const TextStyle(color: SosPalette.amber, fontSize: 15))
              else
                Container(
                  decoration: BoxDecoration(color: SosPalette.surface1, borderRadius: BorderRadius.circular(14)),
                  child: Column(children: [
                    for (final c in _contacts)
                      CheckboxListTile(
                        value: _chosen.contains(c),
                        onChanged: (v) => setState(() => v == true ? _chosen.add(c) : _chosen.remove(c)),
                        title: Text(c, style: sosMono(16, color: SosPalette.ink)),
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: SosPalette.green,
                        checkColor: SosPalette.onGreen,
                      ),
                  ]),
                ),
              const SizedBox(height: 24),

              // 5. The SMS as it leaves.
              _label(l10n.planWhatTheyGet),
              FutureBuilder<(String, int)>(
                future: _preview,
                builder: (context, snap) {
                  final data = snap.data;
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: SosPalette.surface2, borderRadius: BorderRadius.circular(20)),
                      // "+/-48 m" kept on one line, as in the SMS.
                      child: Text(data?.$1.replaceAllMapped(RegExp(r'(\d) m\b'), (m) => '${m[1]}\u00A0m') ?? '…',
                          style: const TextStyle(color: SosPalette.ink, fontSize: 15, height: 1.35)),
                    ),
                    if (data != null) ...[
                      const SizedBox(height: 6),
                      Text(l10n.planSmsCount(data.$2), style: const TextStyle(color: SosPalette.ink2, fontSize: 14)),
                    ],
                  ]);
                },
              ),
            ]),
          ),

          // 6. Send: one tap, it is not an SOS.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (none && _contacts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l10n.planNoneChosen, style: const TextStyle(color: SosPalette.amber, fontSize: 15)),
                ),
              SizedBox(
                width: double.infinity,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: SosPalette.green,
                      foregroundColor: SosPalette.onGreen,
                      disabledBackgroundColor: SosPalette.surface2,
                      disabledForegroundColor: SosPalette.ink3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    onPressed: none || _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                        : const Icon(Icons.send_rounded),
                    label: Text(_sending ? l10n.planSending : l10n.planSend,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
