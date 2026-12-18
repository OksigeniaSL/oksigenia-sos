import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/logic/inactivity_times.dart';

void main() {
  test('the next inactivity time is the next longer choice', () {
    expect(nextInactivityLimit(30), 1800); // the 30 s test
    expect(nextInactivityLimit(1800), 2700);
    expect(nextInactivityLimit(2700), 3600);
    expect(nextInactivityLimit(3600), 7200);
  });

  test('after 2 h there is no longer time to offer', () {
    expect(nextInactivityLimit(7200), isNull);
    expect(nextInactivityLimit(10000), isNull);
  });
}
