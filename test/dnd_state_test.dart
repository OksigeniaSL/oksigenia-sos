// When Do Not Disturb keeps the alarm mute and dark, and when the alarm can let
// itself through (Android 14 and earlier, with the access granted).
// packages/oksigenia_device reads the state; this is what the app decides with it.
import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_device/oksigenia_device.dart';

DndState _state(int filter, bool? alarms, {int sdk = 36, bool access = false}) =>
    DndState(filter: filter, alarmsAllowed: alarms, sdk: sdk, access: access);

void main() {
  test('off, alarms only, or priority with alarms: the alarm sounds', () {
    expect(_state(DndState.filterAll, true).blocksAlarm, isFalse);
    expect(_state(DndState.filterAlarms, true).blocksAlarm, isFalse);
    expect(_state(DndState.filterPriority, true).blocksAlarm, isFalse);
  });

  test('total silence, or priority without alarms: blocked', () {
    expect(_state(DndState.filterNone, false).blocksAlarm, isTrue);
    expect(_state(DndState.filterPriority, false).blocksAlarm, isTrue);
  });

  test('when Android does not say, no warning', () {
    expect(_state(DndState.filterPriority, null).blocksAlarm, isFalse);
  });

  test('it can lift it only on Android 14 and earlier, with the access', () {
    expect(_state(DndState.filterNone, false, sdk: 34, access: true).canLift, isTrue);
    expect(_state(DndState.filterNone, false, sdk: 34, access: false).canLift, isFalse);
    expect(_state(DndState.filterNone, false, sdk: 35, access: true).canLift, isFalse);
    expect(_state(DndState.filterNone, false, sdk: 34).accessHelps, isTrue);
    expect(_state(DndState.filterNone, false, sdk: 35).accessHelps, isFalse);
  });

  test('read from the platform map', () {
    final s = DndState.fromMap({'filter': 3, 'alarmsAllowed': false, 'sdk': 36, 'access': false});
    expect(s.blocksAlarm, isTrue);
    expect(s.canLift, isFalse);
  });
}
