// Smart Sentinel, the fall detector, apart from the service so it can be tested.
//
// Moved out of onStart (background_service.dart) without changing what it
// decides: same thresholds, same filters, same log lines (the field analysis
// scripts read them). What changed is the clock: every call takes the time of
// the sample in milliseconds from a monotonic clock, so a change of the wall
// clock (daylight saving, a network time correction) can no longer blind the
// warm-up or the raw-peak window, and tests can feed recorded or synthetic
// streams at any speed.
//
// It has no Flutter or plugin imports. The service owns the streams, the 2 s
// observation timer and every side effect (shield, widget, notifications, the
// alarm); this file only says what the samples mean.
import 'dart:math';

typedef SentinelLog = void Function(String line);

/// What happened with one linear-accelerometer sample.
class LinearOutcome {
  /// 1 + |linear acceleration| / 9.81, with the Z bias removed.
  final double instantG;

  /// True when this sample confirmed an impact: the caller raises the shield
  /// and starts the observation.
  final bool impact;

  /// The G of the confirmed impact (the peak that waited for the raw stream,
  /// or this sample); 0 without an impact.
  final double impactG;

  const LinearOutcome(this.instantG, this.impact, [this.impactG = 0]);
}

/// Raw and linear accelerometer streams → impacts, plus the horizontal-G
/// buffer the rhythm check reads.
class ImpactDetector {
  ImpactDetector({required this.log});

  final SentinelLog log;

  /// Horizontal G (Z excluded), at most 600 samples.
  final List<double> gBuffer = [];

  /// Samples per second actually delivered, measured over 1 s windows.
  double measuredHz = 50.0;

  // Z-only bias tracker. The Pixel 8 z-axis reports a stuck constant (~197 m/s²) that
  // would otherwise dominate magnitude. X and Y on healthy sensors oscillate around 0
  // during rest, so EMA bias on those axes contributes nothing in steady state — but
  // it amplifies transients (e.g. backpack reorientation after sustained walking) by
  // mismatching baseline. Keep filter only where the hardware bug demands it.
  // 0.998 per sample is a ~10 s time constant at 50 Hz; at a lower rate the
  // caller passes a smaller one so the filter keeps about the same time.
  double _biasAlpha = 0.998;
  double _zBias = 0.0;
  int _sensorSamples = 0;
  int _warmupSamples = 100;
  int _streamStartMs = 0;

  // Peak watcher state — throttled to one log per 2s.
  int _lastPeakLogMs = -1 << 40;
  double _currentPeakG = 0;
  double _currentPeakX = 0, _currentPeakY = 0, _currentPeakZ = 0;

  // Sample-rate measurement: count packets per 1s window, then publish to
  // measuredHz so the rhythm check can compute frequency correctly
  // regardless of what Android negotiated.
  int _hzWindowStartMs = 0;
  int _hzWindowSamples = 0;
  int _lastHzLogMs = -1 << 40;

  // --- Instrumentación de caída libre (SOLO logging — no gatea nada) ---
  // Una caída real lleva ~0.3-0.5s de G≈0 antes del impacto (Bourke 2007);
  // apoyar una mochila en un mueble es un descenso controlado sin caída
  // libre (falsas alarmas documentadas 2026-06-09 y 2026-06-10). La firma
  // se mide en el acelerómetro RAW (con gravedad: |a|≈9.81 en reposo, →0
  // cayendo) — el stream lineal del detector no la ve.
  int _lastFreefallEndMs = -1 << 40;
  int _lastFreefallMs = 0;
  int _freefallStartMs = 0;
  double _freefallMinA = 99;
  bool _inFreefall = false;
  // Salud del stream raw: si el bug de z-atascado del P8 afecta también al
  // raw, rawMag se clava en ~197 y la instrumentación quedaría muerta en
  // silencio. Se publica en el log HZ cada 30s para verificarlo en campo.
  double _lastRawMag = 0;
  // Throttle: el running tiene fase aérea por zancada (~100ms, 3/s) — sin
  // esto, una carrera generaría miles de escrituras con flush.
  int _lastFfLogMs = -1 << 40;
  int _ffSuppressed = 0;
  int _ffSupMaxMs = 0;
  double _ffSupMinA = 99;

  // Pico raw reciente (~400ms): corrobora la magnitud de los impactos del
  // stream lineal. Sospecha empírica 2026-06-10: dos caídas casi idénticas
  // al cojín dieron effZ=49 y effZ=164 — el bias EMA del Z atascado tarda
  // ~7s en converger tras un volteo y puede fabricar G fantasma. El raw del
  // P8 está sano y no tiene ese problema: si lineal dice 21G y raw dice
  // ~60 m/s², el impacto es artefacto del filtro.
  double _recentRawMax = 0;
  int _recentRawMaxAtMs = -1 << 40;
  // An impact the raw stream has not confirmed yet. The linear sample is
  // processed before the raw one of the same instant (seen on a Pixel 7a), so
  // judging it at once discarded real impacts as "phantoms": in the field
  // logs both such discards were real, and one (6.30 G) was lost. It waits
  // up to 300 ms for the raw peak instead.
  double _pendingImpactG = 0;
  int _pendingImpactAtMs = 0;

  /// Starts over, as a new subscription to both streams does. The buffer and
  /// the measured rate are kept: a resubscription in the middle of an
  /// observation (the stream watchdog) must not erase the walking it saw.
  ///
  /// The defaults are those of fall detection (~50 Hz). With only inactivity
  /// to watch the service listens at ~5 Hz and passes [biasAlpha] and
  /// [warmupSamples] for that rate (the same ~10 s filter and ~4 s warm-up).
  void reset(int nowMs, {double biasAlpha = 0.998, int warmupSamples = 100}) {
    _biasAlpha = biasAlpha;
    _warmupSamples = warmupSamples;
    _zBias = 0.0;
    _sensorSamples = 0;
    _streamStartMs = nowMs;
    _lastPeakLogMs = -1 << 40;
    _currentPeakG = 0;
    _hzWindowStartMs = nowMs;
    _hzWindowSamples = 0;
    _lastHzLogMs = -1 << 40;
    _lastFreefallEndMs = -1 << 40;
    _lastFreefallMs = 0;
    _freefallStartMs = 0;
    _freefallMinA = 99;
    _inFreefall = false;
    _lastRawMag = 0;
    _lastFfLogMs = -1 << 40;
    _ffSuppressed = 0;
    _ffSupMaxMs = 0;
    _ffSupMinA = 99;
    _recentRawMax = 0;
    _recentRawMaxAtMs = -1 << 40;
    _pendingImpactG = 0;
    _pendingImpactAtMs = 0;
  }

  /// For the cancel path and the return to green: stale samples would make
  /// every later impact look like walking.
  void clearBuffer() => gBuffer.clear();

  String freefallInfo(int nowMs) {
    final String raw = "rawPk=${_recentRawMax.toStringAsFixed(0)}";
    // Un dip EN CURSO es el caso de la caída real (el impacto interrumpe la
    // caída libre, y el cierre llega por otro stream sin orden garantizado):
    // hay que reportarlo, no decir "none".
    if (_inFreefall) {
      final int ms = nowMs - _freefallStartMs;
      return "freefall=ONGOING ${ms}ms minA=${_freefallMinA.toStringAsFixed(1)} $raw";
    }
    final int agoMs = nowMs - _lastFreefallEndMs;
    return (_lastFreefallMs > 0 && agoMs < 3000)
        ? "freefall=${_lastFreefallMs}ms@-${agoMs}ms $raw"
        : "freefall=none $raw";
  }

  /// accelerometerEventStream (with gravity), m/s².
  void onRaw(double x, double y, double z, int nowMs) {
    final double rawMag = sqrt(x * x + y * y + z * z);
    _lastRawMag = rawMag;
    if (rawMag >= _recentRawMax || nowMs - _recentRawMaxAtMs > 400) {
      _recentRawMax = rawMag;
      _recentRawMaxAtMs = nowMs;
    }
    if (rawMag < 4.0) {
      if (!_inFreefall) {
        _inFreefall = true;
        _freefallStartMs = nowMs;
        _freefallMinA = rawMag;
      } else if (rawMag < _freefallMinA) {
        _freefallMinA = rawMag;
      }
    } else if (_inFreefall) {
      _inFreefall = false;
      final int ms = nowMs - _freefallStartMs;
      if (ms >= 60) {
        _lastFreefallEndMs = nowMs;
        _lastFreefallMs = ms;
        if (nowMs - _lastFfLogMs >= 2000) {
          final String extra = _ffSuppressed > 0
              ? " (+$_ffSuppressed dips, max=${_ffSupMaxMs}ms, minA=${_ffSupMinA.toStringAsFixed(1)})"
              : "";
          log("SYLVIA FREEFALL: ${ms}ms minA=${_freefallMinA.toStringAsFixed(1)} m/s²$extra");
          _lastFfLogMs = nowMs;
          _ffSuppressed = 0;
          _ffSupMaxMs = 0;
          _ffSupMinA = 99;
        } else {
          _ffSuppressed++;
          if (ms > _ffSupMaxMs) _ffSupMaxMs = ms;
          if (_freefallMinA < _ffSupMinA) _ffSupMinA = _freefallMinA;
        }
      }
    }
  }

  /// userAccelerometerEventStream (gravity removed), m/s².
  ///
  /// [blocked]: the 10 s after a cancel, an alarm in course or the 3 s
  /// shield; nothing is measured. [detecting]: impact monitoring on, the
  /// profile detects impacts and no pause. [observing]: an observation (or
  /// an alarm) is already running, so no new impact starts.
  ///
  /// Returns null while blocked or warming up.
  LinearOutcome? onLinear(
    double x,
    double y,
    double z,
    int nowMs, {
    required bool blocked,
    required bool detecting,
    required bool observing,
    required double yellowThreshold,
    required double orangeThreshold,
  }) {
    if (blocked) {
      // Reinicia la ventana de medición de Hz: si no, la primera ventana al
      // salir del bloqueo abarca el hueco y publica un Hz absurdamente bajo
      // que distorsiona la frecuencia del detector de ritmo.
      _hzWindowStartMs = nowMs;
      _hzWindowSamples = 0;
      return null;
    }

    _sensorSamples++;
    if (_sensorSamples == 1) {
      _zBias = z;
    } else {
      _zBias = _biasAlpha * _zBias + (1 - _biasAlpha) * z;
    }

    _hzWindowSamples++;
    final int hzWindowElapsedMs = nowMs - _hzWindowStartMs;
    if (hzWindowElapsedMs >= 1000) {
      measuredHz = _hzWindowSamples * 1000.0 / hzWindowElapsedMs;
      _hzWindowStartMs = nowMs;
      _hzWindowSamples = 0;
      if (nowMs - _lastHzLogMs >= 30000) {
        // raw≈9.8 en reposo = stream raw sano; raw≈197 = bug z-atascado del
        // P8 también en el raw → la instrumentación freefall no puede operar.
        log("SYLVIA HZ: ${measuredHz.toStringAsFixed(1)} Hz raw=${_lastRawMag.toStringAsFixed(1)}");
        _lastHzLogMs = nowMs;
      }
    }

    // Need 100 samples (~2s) AND 4s elapsed before trusting bias-removed signal.
    if (_sensorSamples < _warmupSamples || nowMs - _streamStartMs < 4000) {
      return null;
    }

    final double effX = x;
    final double effY = y;
    final double effZ = z - _zBias;
    // Full magnitude (with bias-corrected Z) drives impact detection.
    final double userMagnitude = sqrt(effX * effX + effY * effY + effZ * effZ);
    final double instantG = 1.0 + userMagnitude / 9.81;
    // Horizontal-only magnitude drives cadence detection. The Pixel 8 z-axis
    // bias filter introduces asymmetric damping when Z varies during real
    // walking (steps), distorting magnitude and inflating the inter-crossing
    // CV. Walking-in-pocket signal is dominated by lateral sway + fore/aft
    // pitch (XY plane); Z amplitude is heavily damped by fabric anyway.
    final double horizontalMagnitude = sqrt(effX * effX + effY * effY);
    final double horizontalG = 1.0 + horizontalMagnitude / 9.81;

    // Peak watcher: track significant motion peaks (above 2.5G) and log the highest
    // every 2s so we can see what "normal use" looks like vs. what triggers the alarm.
    if (instantG > 2.5 && !observing) {
      if (instantG > _currentPeakG) {
        _currentPeakG = instantG;
        _currentPeakX = effX;
        _currentPeakY = effY;
        _currentPeakZ = effZ;
      }
      if (nowMs - _lastPeakLogMs >= 2000) {
        log("SYLVIA PEAK: ${_currentPeakG.toStringAsFixed(2)}G (effX=${_currentPeakX.toStringAsFixed(1)} effY=${_currentPeakY.toStringAsFixed(1)} effZ=${_currentPeakZ.toStringAsFixed(1)}) rawPk=${_recentRawMax.toStringAsFixed(0)}");
        _lastPeakLogMs = nowMs;
        _currentPeakG = 0;
      }
    }

    bool impact = false;
    double impactG = 0;
    if (detecting) {
      // Buffer holds horizontal G for the cadence detector; impact still uses
      // full instantG (line below). Decoupling the two signals fixes Pixel 8.
      gBuffer.add(horizontalG);
      // Keep ~3s of margin even at 200Hz (some Pixels deliver that with
      // gameInterval); the rhythm check only uses last 2s of real samples.
      if (gBuffer.length > 600) gBuffer.removeAt(0);

      if (_pendingImpactG > 0) {
        final int waitedMs = nowMs - _pendingImpactAtMs;
        if (observing) {
          _pendingImpactG = 0;
        } else if (_recentRawMax >= 25.0) {
          log("SYLVIA BACKGROUND: ⚡ Impacto ${_pendingImpactG.toStringAsFixed(2)}G corroborado ${waitedMs}ms después (rawPk=${_recentRawMax.toStringAsFixed(0)}) → Smart Sentinel ${freefallInfo(nowMs)}");
          impactG = _pendingImpactG;
          _pendingImpactG = 0;
          impact = true;
        } else if (waitedMs > 300) {
          log("SYLVIA BACKGROUND: 👻 Impacto ${_pendingImpactG.toStringAsFixed(2)}G DESCARTADO — rawPk=${_recentRawMax.toStringAsFixed(0)} < 25 m/s² tras ${waitedMs}ms, fantasma del stream lineal ${freefallInfo(nowMs)}");
          _pendingImpactG = 0;
        }
      }

      if (!impact && instantG > yellowThreshold && !observing) {
        // Corroboración física: el stream lineal fabrica impactos fantasma
        // durante volteos/caída libre — medido 2026-06-10: "17.5G" con
        // rawPk=2, el móvil aún EN EL AIRE. Un impacto real tiene que
        // haberse visto también en el acelerómetro raw (impactos reales
        // contra colchón midieron rawPk=119-167; reposo=9.8; caída libre≈0).
        final bool rawCorroborated = _recentRawMax >= 25.0;
        final bool isOrange = orangeThreshold > 0 && instantG >= orangeThreshold;

        if (!rawCorroborated) {
          // Not yet: give the raw stream up to 300 ms (see _pendingImpactG).
          if (_pendingImpactG == 0) _pendingImpactAtMs = nowMs;
          if (instantG > _pendingImpactG) _pendingImpactG = instantG;
        } else {
          _pendingImpactG = 0;
          // Decisión de diseño 2026-06-10: NINGÚN impacto dispara la alarma
          // directamente — siempre vigilancia primero. El antiguo
          // orange-direct saltaba el amarillo; ahora un impacto crítico
          // entra en la misma ventana de observación (se conserva el log
          // 🟠 para el análisis de campo). La pre-alerta de 30s y el
          // monitor de inactividad siguen siendo las redes de seguridad.
          if (isOrange) {
            log("SYLVIA BACKGROUND: 🟠 Impacto crítico ${instantG.toStringAsFixed(2)}G ≥ ${orangeThreshold}G → VIGILANCIA (effX=${effX.toStringAsFixed(1)} effY=${effY.toStringAsFixed(1)} effZ=${effZ.toStringAsFixed(1)}) ${freefallInfo(nowMs)}");
          } else {
            log("SYLVIA BACKGROUND: ⚡ Impacto ${instantG.toStringAsFixed(2)}G → Smart Sentinel (effX=${effX.toStringAsFixed(1)} effY=${effY.toStringAsFixed(1)} effZ=${effZ.toStringAsFixed(1)}) ${freefallInfo(nowMs)}");
          }
          impactG = instantG;
          impact = true;
        }
      }
    }
    return LinearOutcome(instantG, impact, impactG);
  }
}

// Cadence-CV "is the user alive and walking" check.
// Operates on horizontal-G buffer (effX² + effY², Z removed). Resting value
// ~1.0; walking peaks oscillate above. Z is excluded because the Pixel 8
// bias filter distorts vertical signal during gait.
// 2-second analysis window for stable cadence stats:
//   - >= 4 crossings of 1.12 (above hand-tremor noise; real walking peaks ~1.3-1.5G)
//   - frequency >= 1.0 Hz (slow walking with heavy load is ~1-1.3Hz; pendulum still <1Hz)
//   - CV of inter-crossing intervals in [0.05, cvUpperBound]
//       <0.05 = too regular = mechanical/pendulum
//       >cvUpperBound = chaotic/random (pure vibration, vehicle on rough road)
//   Empirical CV from real-life logs (Pixel 7+8, phone in back pocket, walking
//   + stairs): median ~1.1, range 0.81–1.71. Original 0.85 cap was tuned for
//   trunk-mounted wearables (Bourke 2007). Smartphones in pockets see fabric
//   damping + secondary microimpacts that legitimately raise CV.
// Window length is fixed at ~2s of *real* samples — uses the measured rate,
// so timing math doesn't depend on Android delivering exactly 50Hz.
List<int> _crossingsOver(List<double> samples, double threshold) {
  final List<int> idx = [];
  bool above = samples[0] > threshold;
  for (int i = 1; i < samples.length; i++) {
    final bool curr = samples[i] > threshold;
    if (curr != above) {
      idx.add(i);
      above = curr;
    }
  }
  return idx;
}

bool isRhythmicMovement(List<double> gBuffer, double measuredHz,
    double cvUpperBound, SentinelLog log) {
  final int targetWindowSamples = (measuredHz * 2).round().clamp(50, 400);
  if (gBuffer.length < targetWindowSamples) return false;
  final recent = gBuffer.length > targetWindowSamples
      ? gBuffer.sublist(gBuffer.length - targetWindowSamples)
      : List<double>.from(gBuffer);

  // Window stats. Mean is also the adaptive crossing threshold below.
  final double meanH = recent.reduce((a, b) => a + b) / recent.length;
  final double varH = recent
          .map((v) => (v - meanH) * (v - meanH))
          .reduce((a, b) => a + b) /
      recent.length;
  final double stdH = sqrt(varH);
  double minH = recent[0];
  double maxH = recent[0];
  for (final v in recent) {
    if (v < minH) minH = v;
    if (v > maxH) maxH = v;
  }
  final String stats =
      "mean=${meanH.toStringAsFixed(2)} std=${stdH.toStringAsFixed(2)} min=${minH.toStringAsFixed(2)} max=${maxH.toStringAsFixed(2)}";

  // Primary detector: crossings over fixed 1.12 — walking baseline.
  // Adaptive fallback: when running keeps horizontalG persistently above
  // 1.12 (mean >1.5 = clearly elevated regime), recompute crossings over
  // the moving mean to catch the cadence still embedded in the high-G
  // oscillation. Validated against P8 logs 2026-04-30 and 2026-05-15.
  const double rhythmThreshold = 1.12;
  List<int> crossingIdx = _crossingsOver(recent, rhythmThreshold);
  bool usingAdaptive = false;

  if (crossingIdx.length < 4 && meanH > 1.5) {
    final adaptiveIdx = _crossingsOver(recent, meanH);
    if (adaptiveIdx.length >= 4) {
      crossingIdx = adaptiveIdx;
      usingAdaptive = true;
    }
  }
  final String mode = usingAdaptive ? "[adapt]" : "[fixed]";

  final int crossings = crossingIdx.length;
  if (crossings < 4) {
    log("SYLVIA RHYTHM: $mode crossings=$crossings (< 4) $stats → NO");
    return false;
  }

  final double timeWindowSec = recent.length / measuredHz;
  final double cycles = crossings / 2.0;
  final double freqHz = cycles / timeWindowSec;

  final List<double> intervals = [];
  for (int i = 1; i < crossingIdx.length; i++) {
    intervals.add((crossingIdx[i] - crossingIdx[i - 1]).toDouble());
  }
  final double mean = intervals.reduce((a, b) => a + b) / intervals.length;
  final double variance = intervals
          .map((v) => (v - mean) * (v - mean))
          .reduce((a, b) => a + b) /
      intervals.length;
  final double cv = mean > 0 ? sqrt(variance) / mean : 0;

  if (freqHz < 1.0) {
    log("SYLVIA RHYTHM: $mode cross=$crossings f=${freqHz.toStringAsFixed(2)}Hz cv=${cv.toStringAsFixed(2)} $stats → NO (freq<1.0)");
    return false;
  }
  if (cv < 0.05 || cv > cvUpperBound) {
    log("SYLVIA RHYTHM: $mode cross=$crossings f=${freqHz.toStringAsFixed(2)}Hz cv=${cv.toStringAsFixed(2)} $stats → NO (cv out of range)");
    return false;
  }

  log("SYLVIA RHYTHM: $mode cross=$crossings f=${freqHz.toStringAsFixed(2)}Hz cv=${cv.toStringAsFixed(2)} $stats → YES");
  return true;
}

/// How one 2 s step of the observation ended.
enum ObservationStep {
  /// Keep observing.
  watching,

  /// Sustained rhythm (walking): a false positive, back to green.
  walkedAway,

  /// The observation ran out without sustained movement: raise the alarm.
  expired,
}

/// The observation after an impact, one step every 2 s (the service's
/// periodic timer calls [step]).
///
/// Phased post-impact analysis (Bourke/Kangas/Musci-style):
/// 1. Settling window (per Musci 2021): movement ignored — could be tumbling,
///    rolling, failed recovery attempts, secondary impacts.
/// 2. Sustained rhythm check (post-settling): cancellation requires 3 consecutive
///    2s checks of rhythmic movement (= 6s of cadence-CV-validated gait).
/// 3. Imminent-alert (last 10s): [orangeNow] tells the caller to warn the user.
class SentinelObservation {
  SentinelObservation({
    required this.totalSeconds,
    required this.settlingSeconds,
    required this.log,
  }) : countdown = totalSeconds;

  static const int sustainedRhythmChecks = 3;
  static const int orangeWarningSeconds = 10;

  final int totalSeconds;
  final int settlingSeconds;
  final SentinelLog log;

  /// Seconds left.
  int countdown;
  int _rhythmStreak = 0;
  bool _orangeEmitted = false;

  /// True on the one step where the last [orangeWarningSeconds] begin.
  bool orangeNow = false;

  ObservationStep step(bool Function() isRhythmic) {
    countdown -= 2;
    final int elapsed = totalSeconds - countdown;

    orangeNow = false;
    if (!_orangeEmitted && countdown <= orangeWarningSeconds && countdown > 0) {
      _orangeEmitted = true;
      orangeNow = true;
      log("SYLVIA SERVICE: 🟠 Alerta inminente (${countdown}s restantes)");
    }

    if (elapsed >= settlingSeconds) {
      if (isRhythmic()) {
        _rhythmStreak++;
        log("SYLVIA SERVICE: 🟡 Ritmo detectado ($_rhythmStreak/$sustainedRhythmChecks)");
        if (_rhythmStreak >= sustainedRhythmChecks) {
          log("SYLVIA SERVICE: ✅ Movimiento rítmico sostenido (${sustainedRhythmChecks * 2}s). Falso positivo.");
          return ObservationStep.walkedAway;
        }
      } else {
        _rhythmStreak = 0;
      }
    }

    if (countdown <= 0) return ObservationStep.expired;
    return ObservationStep.watching;
  }
}
