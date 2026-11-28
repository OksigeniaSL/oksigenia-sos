// The oracle's synthetic signals, number for number (oksigenia-hq
// agents/sos/herramientas/detector-oraculo/oraculo.py, generate()). Shared by
// the detector and record-mode tests.
import 'dart:math';

const double gravity = 9.81;
const int sampleDtMs = 20; // 50 Hz

/// The oracle's generator, number for number.
class Lcg {
  Lcg(int seed) : _s = seed & 0x7fffffff;
  int _s;
  double next() {
    _s = (_s * 1103515245 + 12345) & 0x7fffffff;
    return _s / 0x7fffffff;
  }

  double noise(double amp) => (next() * 2.0 - 1.0) * amp;
}

typedef Xyz = (double, double, double);

(List<Xyz>, List<Xyz>) generateSignal(Map<String, dynamic> recipe) {
  final rng = Lcg(recipe['seed'] as int);
  final List<Xyz> raw = [], lin = [];
  double phase = 0.0;
  for (final seg in recipe['segments'] as List) {
    final String kind = seg[0] as String;
    final double seconds = (seg[1] as num).toDouble();
    final double param = (seg[2] as num).toDouble();
    final int n = (seconds * 1000 / sampleDtMs).round();
    switch (kind) {
      case 'still':
        for (int i = 0; i < n; i++) {
          final lx = rng.noise(0.05), ly = rng.noise(0.05), lz = rng.noise(0.05);
          lin.add((lx, ly, lz));
          raw.add((lx, ly, lz + gravity));
        }
      case 'walk':
      case 'run':
        final double f = param;
        final (double ax, double ay, double az) =
            kind == 'walk' ? (2.5, 1.5, 2.0) : (7.0, 5.0, 9.0);
        for (int i = 0; i < n; i++) {
          phase += 2 * pi * f * (sampleDtMs / 1000.0) * (1.0 + rng.noise(0.08));
          final lx = ax * sin(phase) + rng.noise(0.3);
          final ly = ay * sin(phase + 1.0) + rng.noise(0.3);
          final lz = az * sin(2 * phase) + rng.noise(0.3);
          lin.add((lx, ly, lz));
          raw.add((lx, ly, lz + gravity));
        }
      case 'freefall':
        for (int i = 0; i < n; i++) {
          final lx = rng.noise(0.2), ly = rng.noise(0.2), lz = -gravity + rng.noise(0.2);
          lin.add((lx, ly, lz));
          final rx = rng.noise(0.3), ry = rng.noise(0.3), rz = rng.noise(0.3);
          raw.add((rx, ry, rz));
        }
      case 'impact':
      case 'ghost':
        final double mag = (param - 1.0) * gravity;
        for (int i = 0; i < n; i++) {
          final lx = 0.6 * mag, ly = rng.noise(0.1), lz = 0.8 * mag;
          lin.add((lx, ly, lz));
          raw.add(kind == 'impact' ? (lx, ly, lz + gravity) : (0.0, 0.0, gravity));
        }
      default:
        throw ArgumentError(kind);
    }
  }
  return (raw, lin);
}

