/// The pieces of the identity that more than one screen uses (DESIGN.md in hq,
/// section 4): the status band with its pulse, a warning row, and the button
/// that is held down to confirm.
library;

import 'package:flutter/material.dart';

import '../theme/sos_theme.dart';

enum BandState { protected, paused, unprotected }

/// The band at the top of home: the state in colour, icon and word at once,
/// a line with what it watches or when it comes back, and the pulse of the
/// logo underneath (alive, flat or cut).
class StatusBand extends StatelessWidget {
  final BandState state;
  final String title;
  final String line;
  final VoidCallback? onTap;

  const StatusBand({super.key, required this.state, required this.title, required this.line, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = SosColors.of(context);
    final (Color bg, Color fg, IconData icon) = switch (state) {
      BandState.protected => (c.protected, c.onProtected, Icons.gpp_good_rounded),
      BandState.paused => (c.paused, c.onPaused, Icons.pause_circle_rounded),
      BandState.unprotected => (c.unprotected, c.onUnprotected, Icons.gpp_bad_rounded),
    };
    final Widget body = Padding(
      padding: EdgeInsets.fromLTRB(state == BandState.unprotected ? 22 : 14, 14, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 36, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800, height: 1.15)),
                    const SizedBox(height: 2),
                    Text(line,
                        style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w500, height: 1.3)),
                  ],
                ),
              ),
              if (onTap != null) Icon(Icons.chevron_right_rounded, size: 28, color: fg),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 14,
            child: CustomPaint(painter: _PulsePainter(state, fg.withValues(alpha: 0.55))),
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$title. $line',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // "Not protected" also carries a strip of road-works stripes:
              // no state depends on colour alone.
              if (state == BandState.unprotected)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 10,
                  child: CustomPaint(painter: _StripesPainter(fg)),
                ),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

/// The heartbeat line of the logo: a beat in the middle when protected, flat
/// and dashed when paused, broken after the beat when not protected. Drawn,
/// still: nothing moves that does not need to.
class _PulsePainter extends CustomPainter {
  final BandState state;
  final Color color;
  _PulsePainter(this.state, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double y = size.height * 0.62;
    final double mid = size.width / 2;
    if (state == BandState.paused) {
      for (double x = 0; x < size.width; x += 12) {
        canvas.drawLine(Offset(x, y), Offset((x + 6).clamp(0, size.width), y), p);
      }
      return;
    }
    final beat = Path()
      ..moveTo(mid - 14, y)
      ..lineTo(mid - 7, y)
      ..lineTo(mid - 3, 1)
      ..lineTo(mid + 3, size.height - 1)
      ..lineTo(mid + 7, y)
      ..lineTo(mid + 14, y);
    canvas.drawLine(Offset(0, y), Offset(mid - 14, y), p);
    canvas.drawPath(beat, p);
    if (state == BandState.protected) {
      canvas.drawLine(Offset(mid + 14, y), Offset(size.width, y), p);
    } else {
      // Cut: the line stops after the beat and starts again further on.
      canvas.drawLine(Offset(mid + 14, y), Offset(mid + 30, y), p);
      canvas.drawLine(Offset(mid + 54, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.state != state || old.color != color;
}

class _StripesPainter extends CustomPainter {
  final Color color;
  _StripesPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final p = Paint()..color = color;
    for (double y = -size.width; y < size.height + size.width; y += 14) {
      final path = Path()
        ..moveTo(0, y)
        ..lineTo(size.width, y - size.width)
        ..lineTo(size.width, y - size.width + 7)
        ..lineTo(0, y + 7)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) => old.color != color;
}

/// A warning under the band: what happens, why underneath, and the verb that
/// fixes it. Grave ones (nobody will get the SOS) carry the SOS text red in
/// the icon and the border; the rest an amber icon.
class WarningRow extends StatelessWidget {
  final bool grave;
  final IconData icon;
  final String title;
  final String? why;
  final String? verb;
  final VoidCallback? onFix;
  final Color? iconColor;

  const WarningRow({
    super.key,
    required this.grave,
    required this.icon,
    required this.title,
    this.why,
    this.verb,
    this.onFix,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = SosColors.of(context);
    final Color accent = iconColor ?? (grave ? c.sosText : c.unprotected);
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: SosPalette.surface1,
        borderRadius: BorderRadius.circular(14),
        border: grave ? Border.all(color: c.sosText, width: 1.5) : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 26, color: accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: SosPalette.ink, fontSize: 16, fontWeight: FontWeight.w500, height: 1.3)),
                if (why != null) ...[
                  const SizedBox(height: 2),
                  Text(why!, style: const TextStyle(color: SosPalette.ink2, fontSize: 14, height: 1.35)),
                ],
              ],
            ),
          ),
          if (verb != null && onFix != null) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: onFix,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: SosPalette.ink2, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(verb!),
            ),
          ],
        ],
      ),
    );
  }
}

/// A button that is held down to confirm (stop everything, "I'm safe"): it
/// fills from the start while held, with a 2 dp leading edge in its ink so it
/// reads as progress, and says "Hold" under its verb. A screen reader's
/// double-tap-and-hold runs it directly.
class HoldButton extends StatefulWidget {
  final String label;
  final String hint;
  final IconData? icon;
  final VoidCallback onConfirmed;
  final Color fill;
  final Duration duration;

  const HoldButton({
    super.key,
    required this.label,
    required this.hint,
    required this.onConfirmed,
    this.icon,
    this.fill = SosPalette.surface2,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        widget.onConfirmed();
        _c.reset();
      }
    });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: widget.label,
      hint: widget.hint,
      onLongPress: widget.onConfirmed,
      excludeSemantics: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => _c.forward(),
        onPointerUp: (_) {
          if (_c.status != AnimationStatus.completed) _c.reverse();
        },
        onPointerCancel: (_) => _c.reverse(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: SosPalette.ink3, width: 1.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                if (_c.value > 0)
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: _c.value,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: widget.fill,
                          border: const BorderDirectional(
                              end: BorderSide(color: SosPalette.ink, width: 2)),
                        ),
                      ),
                    ),
                  ),
                child!,
              ],
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, size: 20, color: SosPalette.ink),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(widget.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: SosPalette.ink, fontSize: 17, fontWeight: FontWeight.w700, height: 1.2)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(widget.hint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: SosPalette.ink2, fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
