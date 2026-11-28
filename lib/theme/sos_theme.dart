/// Oksigenia SOS's identity (Jujol, 28-11-2026; DESIGN.md in hq): a mountain
/// instrument. Absolute black, figures in a monospace with a dotted zero, one
/// colour per state (always with an icon and a word), and red only for the SOS
/// and the call to the emergency services.
library;

import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// The palette. Contrast is measured on the background each one sits on.
abstract final class SosPalette {
  static const Color black = Color(0xFF000000);
  static const Color surface1 = Color(0xFF121416); // cards, rows, warnings
  static const Color surface2 = Color(0xFF1C1F22); // dialogs, switch off
  static const Color line = Color(0xFF2D3237); // borders and dividers only
  static const Color ink = Color(0xFFFFFFFF);
  static const Color ink2 = Color(0xFFBAC1C8); // explanations, labels
  static const Color ink3 = Color(0xFF858E97); // phone numbers, off controls

  static const Color sos = Color(0xFFD7261E); // only SOS and the call button
  static const Color sosDeep = Color(0xFFA3150F); // SOS pressed
  static const Color sosText = Color(0xFFFF6A5F); // grave in text or border

  static const Color green = Color(0xFF2FD26B); // protected, reached, on
  static const Color onGreen = Color(0xFF00210C);
  static const Color amber = Color(0xFFFFB21A); // unprotected, retrying, countdown
  static const Color onAmber = Color(0xFF241800);
  static const Color blue = Color(0xFF7CC6FF); // paused
  static const Color onBlue = Color(0xFF001E33);
}

/// The state colours, as a theme extension.
@immutable
class SosColors extends ThemeExtension<SosColors> {
  final Color protected;
  final Color onProtected;
  final Color paused;
  final Color onPaused;
  final Color unprotected;
  final Color onUnprotected;
  final Color sos;
  final Color sosDeep;
  final Color sosText;

  const SosColors({
    required this.protected,
    required this.onProtected,
    required this.paused,
    required this.onPaused,
    required this.unprotected,
    required this.onUnprotected,
    required this.sos,
    required this.sosDeep,
    required this.sosText,
  });

  static const SosColors standard = SosColors(
    protected: SosPalette.green,
    onProtected: SosPalette.onGreen,
    paused: SosPalette.blue,
    onPaused: SosPalette.onBlue,
    unprotected: SosPalette.amber,
    onUnprotected: SosPalette.onAmber,
    sos: SosPalette.sos,
    sosDeep: SosPalette.sosDeep,
    sosText: SosPalette.sosText,
  );

  static SosColors of(BuildContext context) =>
      Theme.of(context).extension<SosColors>() ?? standard;

  @override
  SosColors copyWith({
    Color? protected,
    Color? onProtected,
    Color? paused,
    Color? onPaused,
    Color? unprotected,
    Color? onUnprotected,
    Color? sos,
    Color? sosDeep,
    Color? sosText,
  }) =>
      SosColors(
        protected: protected ?? this.protected,
        onProtected: onProtected ?? this.onProtected,
        paused: paused ?? this.paused,
        onPaused: onPaused ?? this.onPaused,
        unprotected: unprotected ?? this.unprotected,
        onUnprotected: onUnprotected ?? this.onUnprotected,
        sos: sos ?? this.sos,
        sosDeep: sosDeep ?? this.sosDeep,
        sosText: sosText ?? this.sosText,
      );

  @override
  SosColors lerp(ThemeExtension<SosColors>? other, double t) => this;
}

/// The family of the figures: JetBrains Mono (OFL), a subset of Latin letters,
/// digits and signs at weight 750, inside the APK (assets/fonts/SosMono.ttf).
const String sosMonoFamily = 'SosMono';

/// Figures that are read aloud or compared: coordinates, countdowns, ±m,
/// battery, times. Tabular, so they do not jump while they change.
TextStyle sosMono(double size, {Color color = SosPalette.ink, double height = 1.12}) => TextStyle(
      fontFamily: sosMonoFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: height,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// The app's only theme: dark, forced. A ColorScheme of its own, not fromSeed,
/// which invents tones.
ThemeData buildSosTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: SosPalette.green,
    onPrimary: SosPalette.onGreen,
    secondary: SosPalette.ink2,
    onSecondary: SosPalette.black,
    error: SosPalette.sosText,
    onError: SosPalette.black,
    surface: SosPalette.black,
    onSurface: SosPalette.ink,
    onSurfaceVariant: SosPalette.ink2,
    surfaceContainerLowest: SosPalette.black,
    surfaceContainerLow: SosPalette.surface1,
    surfaceContainer: SosPalette.surface1,
    surfaceContainerHigh: SosPalette.surface2,
    surfaceContainerHighest: SosPalette.surface2,
    outline: SosPalette.ink3,
    outlineVariant: SosPalette.line,
    inverseSurface: SosPalette.ink,
    onInverseSurface: SosPalette.black,
    shadow: Colors.transparent,
    scrim: Colors.black,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: SosPalette.black,
    canvasColor: SosPalette.black,
    extensions: const [SosColors.standard],
    appBarTheme: const AppBarTheme(
      backgroundColor: SosPalette.black,
      foregroundColor: SosPalette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(color: SosPalette.ink, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    // No shadows: in full sun they are not seen, and on black they do nothing.
    cardTheme: const CardThemeData(
      color: SosPalette.surface1,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: SosPalette.surface2,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SosPalette.surface2,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    drawerTheme: const DrawerThemeData(
      backgroundColor: SosPalette.surface1,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: SosPalette.surface2,
      contentTextStyle: TextStyle(color: SosPalette.ink, fontSize: 15),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(color: SosPalette.line, thickness: 1),
    // 56 × 32, green with the dark knob when on, an ink3 border when off.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
          ? SosPalette.onGreen
          : SosPalette.ink3),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
          ? SosPalette.green
          : SosPalette.surface2),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected)
          ? SosPalette.green
          : SosPalette.ink3),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        minimumSize: const Size(64, 56),
        backgroundColor: SosPalette.ink,
        foregroundColor: SosPalette.black,
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        foregroundColor: SosPalette.ink,
        side: const BorderSide(color: SosPalette.ink3, width: 1.5),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: SosPalette.ink,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: SosPalette.ink2,
      textColor: SosPalette.ink,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: SosPalette.ink),
  );
}
