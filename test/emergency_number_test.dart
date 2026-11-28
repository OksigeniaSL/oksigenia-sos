// The emergency number offered after an SOS, from the position (Enrique,
// 28-11-2026): the country's own well inside it, 112 near a border with
// another number, at sea or anywhere not listed.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oksigenia_sos/utils/emergency_number.dart';

void main() {
  final shapes = CountryShapes.parse(File('assets/geo/countries.bin').readAsBytesSync());
  String at(double lat, double lon) => emergencyNumberAt(shapes, lat, lon);

  test('the outlines find the country, and holes are holes', () {
    expect(shapes.countryAt(40.4168, -3.7038), 'ES'); // Madrid
    expect(shapes.countryAt(28.10, -15.41), 'ES'); // Las Palmas
    expect(shapes.countryAt(-29.31, 27.48), 'LS'); // Maseru, inside South Africa
    expect(shapes.countryAt(30, -40), isNull); // mid-Atlantic
  });

  test('well inside a country, its own number', () {
    expect(at(40.758, -73.985), '911'); // New York
    expect(at(19.43, -99.13), '911'); // Mexico City
    expect(at(51.507, -0.128), '999'); // London
    expect(at(47.376, 8.541), '144'); // Zurich
    expect(at(35.68, 139.69), '119'); // Tokyo
    expect(at(-33.87, 151.21), '000'); // Sydney, on the coast
    expect(at(-36.85, 174.76), '111'); // Auckland
    expect(at(4.71, -74.07), '123'); // Bogotá
    expect(at(-33.45, -70.67), '131'); // Santiago de Chile
    expect(at(-26.20, 28.05), '10177'); // Johannesburg
  });

  test('a border between two countries with the same number keeps it', () {
    expect(at(42.331, -83.046), '911'); // Detroit, across from Windsor
  });

  test('near a border with another number, 112', () {
    expect(at(46.204, 6.143), '112'); // Geneva, France all around
    expect(at(-29.31, 27.48), '112'); // Maseru: Lesotho (112) inside South Africa (10177)
  });

  test('where 112 is the number, at sea, and in the Canaries: 112', () {
    expect(at(40.4168, -3.7038), '112'); // Madrid
    expect(at(28.10, -15.41), '112'); // Las Palmas
    expect(at(45.92, 6.87), '112'); // Chamonix
    expect(at(30, -40), '112'); // mid-Atlantic
  });
}
