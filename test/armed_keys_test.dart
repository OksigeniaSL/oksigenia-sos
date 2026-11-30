// The armed-state list must be the same in Dart and in Kotlin.
//
// Sylvia (Dart) stops when none of these is true; the Kotlin watchdog and the
// boot receiver start it again when any is. If a new kind of watch were added
// in one place only, Android would not bring the service back for it after a
// kill or a reboot, or Sylvia would stop only to be restarted. This reads the
// Kotlin source, so it needs no device.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/services/preferences_service.dart';

const String _kotlinDir = 'android/app/src/main/kotlin/com/oksigenia/oksigenia_sos';

void main() {
  test('Dart and the Kotlin watchdog arm on the same keys', () {
    final src = File('$_kotlinDir/OksigeniaWatchdog.kt').readAsStringSync();
    final list = RegExp(r'val ARMED_KEYS = listOf\(([^)]*)\)').firstMatch(src);
    expect(list, isNotNull, reason: 'ARMED_KEYS not found in OksigeniaWatchdog.kt');
    final kotlinKeys = RegExp(r'"flutter\.([a-z_]+)"')
        .allMatches(list!.group(1)!)
        .map((m) => m.group(1)!)
        .toSet();
    expect(kotlinKeys, PreferencesService.armedKeys.toSet());
    expect(PreferencesService.armedKeys.toSet().length, PreferencesService.armedKeys.length,
        reason: 'a key listed twice');
  });

  test('the boot receiver has no list of its own', () {
    final src = File('$_kotlinDir/OksigeniaBootReceiver.kt').readAsStringSync();
    expect(src, contains('OksigeniaWatchdog.somethingArmed(context)'));
    expect(RegExp(r'getBoolean\("flutter\.').hasMatch(src), isFalse,
        reason: 'it reads armed keys by itself again');
  });
}
