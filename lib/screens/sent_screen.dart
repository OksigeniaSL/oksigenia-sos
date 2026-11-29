import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:oksigenia_sos/logic/sos_logic.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import 'package:oksigenia_sos/services/preferences_service.dart';
import 'package:oksigenia_sos/theme/sos_theme.dart';
import 'package:oksigenia_sos/utils/phone_utils.dart';
import 'package:oksigenia_sos/utils/sos_message.dart';
import 'package:oksigenia_sos/widgets/status_band.dart';

/// After an SOS (DESIGN.md §4): how it went, the position in large type to
/// read aloud, the call to the emergency services, each contact's send, and
/// "I'm safe", held down. It closes itself after 15 s if nothing is touched.
class SentScreen extends StatefulWidget {
  const SentScreen({super.key});

  @override
  State<SentScreen> createState() => _SentScreenState();
}

class _SentScreenState extends State<SentScreen> {
  static const Duration _autoClose = Duration(seconds: 15);
  Timer? _autoCloseTimer;
  Timer? _tick;
  final DateTime _openedAt = DateTime.now();
  bool _kept = false;

  @override
  void initState() {
    super.initState();
    // How the SOS really went (contacts reached, retries, beacon): both
    // isolates leave it in prefs, so it is also right when Sylvia sent it with
    // the UI closed.
    context.read<SOSLogic>().refreshSentSummary();
    // Closes itself to save battery if nobody touches anything.
    _autoCloseTimer = Timer(_autoClose, () {
      if (mounted) context.read<SOSLogic>().cancelAlert();
    });
    // The 15 s line and the retry countdown move every second; what Sylvia
    // did is read again every 5.
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (t.tick % 5 == 0) context.read<SOSLogic>().refreshSentSummary();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  // Touching the position or the call button means someone is using the
  // screen: it no longer closes itself.
  void _keepOpen() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = null;
    if (!_kept) setState(() => _kept = true);
  }

  static String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final logic = context.watch<SOSLogic>();

    // If the logic is no longer "sent" (cancelled), close.
    if (logic.status != SOSStatus.sent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.canPop(context)) Navigator.pop(context);
      });
    }

    final bool everyone = logic.sentToEveryone;
    final double left = _kept
        ? 0
        : 1 - DateTime.now().difference(_openedAt).inMilliseconds / _autoClose.inMilliseconds;

    return Scaffold(
      backgroundColor: SosPalette.black,
      body: PopScope(
        canPop: false, // the back button does not leave this screen
        child: SafeArea(
          child: Column(
            children: [
              // A thin line that empties in 15 s: the screen closes itself.
              SizedBox(
                height: 3,
                child: left > 0
                    ? LinearProgressIndicator(
                        value: left.clamp(0.0, 1.0),
                        backgroundColor: Colors.transparent,
                        valueColor: const AlwaysStoppedAnimation(SosPalette.ink3),
                      )
                    : null,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(everyone ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded,
                              size: 34, color: SosPalette.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(l10n.sentTitle,
                                style: const TextStyle(
                                    color: SosPalette.ink, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        // "To your contact." / "To your 3 contacts."; "To 2
                        // of 3" only when someone is missing.
                        logic.sentTotal > 0 && logic.sentCount >= logic.sentTotal
                            ? (logic.sentTotal == 1
                                ? l10n.sentToYourContact
                                : l10n.sentToAllContacts('${logic.sentTotal}'))
                            : [
                                if (logic.sentTotal > 0)
                                  l10n.sentReachedOf('${logic.sentCount}', '${logic.sentTotal}'),
                                if (logic.retryPendingCount > 0) l10n.sentRetryingRest,
                              ].join(' '),
                        style: const TextStyle(color: SosPalette.ink2, fontSize: 16, height: 1.3),
                      ),
                      const SizedBox(height: 16),
                      if (logic.sosFix != null)
                        _position(context, l10n, logic.sosFix!)
                      else
                        // Without a fix it says so, as the SMS does: the
                        // beacon sends the position as soon as there is one.
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: SosPalette.surface1, borderRadius: BorderRadius.circular(20)),
                          child: Row(children: [
                            const Icon(Icons.location_disabled_rounded, size: 26, color: SosPalette.amber),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(l10n.smsNoFix,
                                  style: const TextStyle(color: SosPalette.ink, fontSize: 16, height: 1.3)),
                            ),
                          ]),
                        ),
                      const SizedBox(height: 14),
                      _callButton(l10n, logic),
                      const SizedBox(height: 14),
                      _sends(l10n, logic),
                      if (logic.beaconActive) ...[
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 20, color: SosPalette.ink2),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(l10n.sentBeaconInfo,
                                  style: const TextStyle(color: SosPalette.ink2, fontSize: 14, height: 1.35)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                // imSafe: tells the contacts who got the SOS that it is over,
                // then resetSystem (not cancelAlert) stops the beacon and empties
                // the retry queue. cancelAlert left the beacon alive sending
                // movement updates with no way to stop it (field bug 2026-06-13).
                child: HoldButton(
                  label: l10n.btnSafeStop,
                  hint: l10n.holdHint,
                  fill: SosPalette.green.withValues(alpha: 0.30),
                  onConfirmed: () => logic.imSafe(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The position the SOS carried, large enough to read aloud to a rescuer or
  /// an operator, with the cardinal letters lighter. A tap copies it.
  Widget _position(BuildContext context, AppLocalizations l10n, SmsFix fix) {
    final String lat = '${fix.lat.abs().toStringAsFixed(5)} ';
    final String lon = '${fix.lon.abs().toStringAsFixed(5)} ';
    final String ns = fix.lat >= 0 ? 'N' : 'S';
    final String ew = fix.lon >= 0 ? 'E' : 'W';
    final String copied = '$lat$ns $lon$ew';
    // At 40 sp; it shrinks (to fit, as at 200 % font) rather than wrapping.
    Widget coordLine(String n, String letter) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text.rich(TextSpan(children: [
            TextSpan(text: n, style: sosMono(40)),
            TextSpan(text: letter, style: sosMono(40, color: SosPalette.ink2)),
          ])),
        );
    final double? alt = fix.altitudeM;
    final String when = l10n.sentPositionFrom(_hhmm(fix.at.toLocal()));
    return Semantics(
      container: true,
      button: true,
      label: '$when. $copied',
      hint: l10n.sentCopy,
      excludeSemantics: true,
      child: Material(
        color: SosPalette.surface1,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            _keepOpen();
            Clipboard.setData(ClipboardData(text: copied));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sentCoordinatesCopied)));
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(when, style: const TextStyle(color: SosPalette.ink2, fontSize: 14))),
                    const Icon(Icons.content_copy_rounded, size: 18, color: SosPalette.ink),
                    const SizedBox(width: 4),
                    Text(l10n.sentCopy,
                        style: const TextStyle(color: SosPalette.ink, fontSize: 14, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 6),
                coordLine(lat, ns),
                coordLine(lon, ew),
                // Accuracy and altitude: two readings side by side, apart,
                // each with its word under it; no sign between them (Jujol,
                // 29-11: middle dots are on the AI tells list).
                if (fix.accuracyM > 0 || (alt != null && alt != 0)) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 32, runSpacing: 8, children: [
                    if (fix.accuracyM > 0) _reading('± ${fix.accuracyM.round()} m', l10n.sentAccuracy),
                    if (alt != null && alt != 0) _reading('${alt.round()} m', l10n.sentAltitude),
                  ]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _reading(String value, String word) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: sosMono(20)),
          Text(word, style: const TextStyle(color: SosPalette.ink2, fontSize: 13)),
        ],
      );

  /// The dialler with the emergency number of where the SOS was sent from
  /// typed (112 near a border or without a position): nothing is called
  /// without the person, and no permission is needed. Red, as only the SOS is.
  Widget _callButton(AppLocalizations l10n, SOSLogic logic) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: ElevatedButton.icon(
          onPressed: () {
            _keepOpen();
            logic.callEmergency();
          },
          icon: const Icon(Icons.call_rounded, size: 26),
          label: Text(l10n.sentCallNumber(logic.emergencyNumber), textAlign: TextAlign.center),
          style: ElevatedButton.styleFrom(
            backgroundColor: SosPalette.sos,
            foregroundColor: SosPalette.ink,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
          ),
        ),
      );

  /// One row per contact: the number in mono and how its SMS went, with icon
  /// and word. "Sent" only: Android says the network took it, not that it
  /// arrived.
  Widget _sends(AppLocalizations l10n, SOSLogic logic) {
    final List<String> contacts = PreferencesService().getContacts();
    if (contacts.isEmpty) return const SizedBox.shrink();
    final Set<String> pending = {
      for (final n in logic.retryNumbers) ...[n, normalizePhoneE164(n)]
    };
    final DateTime? next = logic.retryNextAt;
    String countdown() {
      final int s = next == null ? 0 : next.difference(DateTime.now()).inSeconds;
      if (s <= 0) return '0:00';
      return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
    }

    final rows = <Widget>[];
    for (final c in contacts) {
      final bool waiting = pending.contains(c) || pending.contains(normalizePhoneE164(c));
      final (IconData icon, Color color, String word) = waiting
          ? (Icons.signal_cellular_off_rounded, SosPalette.amber,
              next != null ? l10n.sentStatusRetrying(countdown()) : l10n.sentStatusNotSent)
          : logic.sentCount > 0
              ? (Icons.check_rounded, SosPalette.ink2, l10n.sentStatusSent)
              : (Icons.error_outline_rounded, SosPalette.sosText, l10n.sentStatusNotSent);
      if (rows.isNotEmpty) rows.add(const Divider(height: 1));
      rows.add(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: SizedBox(
         width: double.infinity,
         child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(c, style: sosMono(15)),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(word, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
            ]),
          ],
        ),
        ),
      ));
    }
    return Container(
      decoration: BoxDecoration(color: SosPalette.surface1, borderRadius: BorderRadius.circular(16)),
      child: Column(children: rows),
    );
  }
}
