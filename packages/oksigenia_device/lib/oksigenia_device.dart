/// Oksigenia SOS's own Android bridge: Do Not Disturb and the torch, callable
/// from the UI and from the background service. Android only; elsewhere every
/// call answers as "nothing to do".
library;

import 'package:flutter/services.dart';

/// The Do Not Disturb filter in force.
class DndState {
  /// NotificationManager.INTERRUPTION_FILTER_*: 1 all, 2 priority, 3 none
  /// (total silence), 4 alarms only; 0 unknown.
  final int filter;

  /// Whether alarms get through it; null when Android does not say.
  final bool? alarmsAllowed;

  final int sdk;

  /// Whether the person granted this app Do Not Disturb access.
  final bool access;

  const DndState(
      {required this.filter, required this.alarmsAllowed, required this.sdk, required this.access});

  static const int filterAll = 1, filterPriority = 2, filterNone = 3, filterAlarms = 4;

  /// The alarm would be silent and dark: total silence, or a priority mode
  /// that does not let alarms through.
  bool get blocksAlarm => alarmsAllowed == false;

  /// Android 14 and earlier, with access: the alarm can let itself through.
  bool get canLift => sdk <= 34 && access;

  /// Asking for the access only helps on Android 14 and earlier.
  bool get accessHelps => sdk <= 34;

  factory DndState.fromMap(Map<Object?, Object?> m) => DndState(
        filter: (m['filter'] as int?) ?? 0,
        alarmsAllowed: m['alarmsAllowed'] as bool?,
        sdk: (m['sdk'] as int?) ?? 0,
        access: (m['access'] as bool?) ?? false,
      );
}

/// What keeps the app alive on this phone.
class KeepAliveState {
  /// Build.MANUFACTURER, lower case ("samsung", "xiaomi", "google"…).
  final String manufacturer;

  /// Exempt from "pause app activity if unused" (Android 11+; always true
  /// before).
  final bool unusedExempt;

  const KeepAliveState({required this.manufacturer, required this.unusedExempt});

  /// The family whose own battery screens and advice apply.
  KeepAliveBrand get brand {
    final m = manufacturer;
    if (m.contains('samsung')) return KeepAliveBrand.samsung;
    if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) return KeepAliveBrand.xiaomi;
    if (m.contains('huawei') || m.contains('honor')) return KeepAliveBrand.huawei;
    if (m.contains('oppo') || m.contains('realme') || m.contains('oneplus')) return KeepAliveBrand.oppo;
    return KeepAliveBrand.other;
  }
}

enum KeepAliveBrand { samsung, xiaomi, huawei, oppo, other }

class OksigeniaDevice {
  static const MethodChannel _channel = MethodChannel('oksigenia_device');

  static Future<DndState?> dndState() async {
    try {
      final m = await _channel.invokeMapMethod<Object?, Object?>('dndState');
      return m == null ? null : DndState.fromMap(m);
    } catch (_) {
      return null;
    }
  }

  /// Lets alarms through if Do Not Disturb blocks them (Android 14 and
  /// earlier, with access). Returns the filter it replaced, for [restoreDnd],
  /// or null when it changed nothing.
  static Future<int?> liftDnd() async {
    try {
      return await _channel.invokeMethod<int>('liftDnd');
    } catch (_) {
      return null;
    }
  }

  /// Puts back [filter] if the alarms-only filter liftDnd set is still there.
  static Future<void> restoreDnd(int filter) async {
    try {
      await _channel.invokeMethod('restoreDnd', {'filter': filter});
    } catch (_) {}
  }

  /// The flash LED on or off. False when there is none or it is busy.
  static Future<bool> torch(bool on) async {
    try {
      return await _channel.invokeMethod<bool>('torch', {'on': on}) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Battery percent and whether it is charging, as the status bar shows
  /// them; null when Android does not say.
  static Future<({int percent, bool charging})?> battery() async {
    try {
      final m = await _channel.invokeMapMethod<Object?, Object?>('battery');
      final int percent = (m?['percent'] as int?) ?? -1;
      if (m == null || percent < 0) return null;
      return (percent: percent, charging: (m['charging'] as bool?) ?? false);
    } catch (_) {
      return null;
    }
  }

  static Future<KeepAliveState?> keepAlive() async {
    try {
      final m = await _channel.invokeMapMethod<Object?, Object?>('keepAlive');
      if (m == null) return null;
      return KeepAliveState(
        manufacturer: (m['manufacturer'] as String?) ?? '',
        unusedExempt: (m['unusedExempt'] as bool?) ?? true,
      );
    } catch (_) {
      return null;
    }
  }

  /// The app's "pause app activity if unused" switch (or its details page).
  static Future<bool> openUnusedAppSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openUnusedAppSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The brand's own screen that keeps apps alive, else the app's details.
  static Future<bool> openBrandBatterySettings() async {
    try {
      return await _channel.invokeMethod<bool>('openBrandBatterySettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openDndSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openDndSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openDndAccessSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openDndAccessSettings') ?? false;
    } catch (_) {
      return false;
    }
  }
}
