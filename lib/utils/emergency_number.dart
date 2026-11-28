/// Which emergency number to offer after an SOS, from where the person is
/// (Enrique, 28-11-2026: not every country uses 112).
///
/// The country comes from the SOS position and the outlines in
/// assets/geo/countries.bin (tool/country_shapes.py, Natural Earth, public
/// domain), offline and with no permission. A country's own number is offered
/// only when every point within 25 km agrees on it: near a border with a
/// country that uses another number, or without a position, it is 112, which
/// phones treat as an emergency call wherever they are. A wrong local number
/// would be worse than 112.
library;

import 'dart:math' as math;
import 'dart:typed_data';

const String defaultEmergencyNumber = '112';

/// Countries whose number for an injured person is not 112. Checked on
/// 28-11-2026 against the UK FCDO's "Getting help" page of each country and
/// Wikipedia's list of emergency numbers, which agree, plus official pages
/// where there are (gov.uk, gov.hk, healthdirect.gov.au, police.govt.nz,
/// rega.ch, argentina.gob.ar). Only high-confidence entries; AR, BR, PE and PY
/// are medium but have an official source. Where police and ambulance differ,
/// the ambulance or rescue one. Countries whose sources disagree stay on 112.
const Map<String, String> emergencyNumbers = {
  // 911, the unified number of the Americas and a few others.
  'US': '911', 'PR': '911', 'VI': '911', 'GU': '911', 'AS': '911', 'MP': '911',
  'CA': '911', 'MX': '911', 'BZ': '911', 'SV': '911', 'HN': '911', 'CR': '911',
  'PA': '911', 'BS': '911', 'KY': '911', 'BM': '911', 'LC': '911', 'TC': '911',
  'VG': '911', 'AI': '911', 'AG': '911', 'VC': '911', 'KN': '911', 'VE': '911',
  'EC': '911', 'UY': '911', 'PH': '911', 'JO': '911', 'FJ': '911', 'TO': '911',
  'AW': '911', 'AR': '911', 'PY': '911',
  // 999.
  'GB': '999', 'HK': '999', 'MO': '999', 'DM': '999', 'BD': '999', 'QA': '999',
  'BH': '999', 'MY': '999',
  'AU': '000',
  'NZ': '111',
  'OM': '9999',
  'CO': '123', 'EG': '123',
  // Ambulance and rescue where police is a different number.
  'JP': '119', 'KR': '119', 'TW': '119', 'KH': '119',
  'CN': '120',
  'SG': '995',
  'TH': '1669',
  'VN': '115', 'IR': '115',
  'MM': '192',
  'BN': '991',
  'MN': '103', 'BY': '103', 'UA': '103',
  'IL': '101',
  'LB': '140',
  'AE': '998',
  'TN': '190',
  'BW': '997',
  'ZA': '10177',
  'AL': '127',
  'BA': '124',
  'CH': '144',
  'CU': '104',
  'JM': '110',
  'BB': '511',
  'CL': '131',
  'BR': '193',
  'PE': '106',
};

class _Country {
  final String iso;
  final int minLat, minLon, maxLat, maxLon;
  final List<Int32List> rings; // lat, lon, lat, lon… in 1e-4 degrees
  _Country(this.iso, this.minLat, this.minLon, this.maxLat, this.maxLon, this.rings);

  bool contains(int lat, int lon) {
    if (lat < minLat || lat > maxLat || lon < minLon || lon > maxLon) return false;
    bool inside = false;
    for (final r in rings) {
      final int n = r.length ~/ 2;
      for (int i = 0, j = n - 1; i < n; j = i++) {
        final int yi = r[2 * i], xi = r[2 * i + 1];
        final int yj = r[2 * j], xj = r[2 * j + 1];
        if ((yi > lat) != (yj > lat) && lon < (xj - xi) * (lat - yi) / (yj - yi) + xi) {
          inside = !inside;
        }
      }
    }
    return inside;
  }
}

/// The outlines of assets/geo/countries.bin.
class CountryShapes {
  final List<_Country> _countries;
  CountryShapes._(this._countries);

  factory CountryShapes.parse(Uint8List bytes) {
    final data = ByteData.sublistView(bytes);
    if (bytes.length < 7 || String.fromCharCodes(bytes, 0, 4) != 'OKCS' || bytes[4] != 1) {
      throw const FormatException('not a countries.bin v1');
    }
    int pos = 7;
    int varint() {
      int result = 0, shift = 0;
      while (true) {
        final int b = bytes[pos++];
        result |= (b & 0x7F) << shift;
        if (b & 0x80 == 0) return result;
        shift += 7;
      }
    }

    int unzigzag(int n) => (n >> 1) ^ -(n & 1);
    final int count = data.getUint16(5, Endian.little);
    final countries = <_Country>[];
    for (int c = 0; c < count; c++) {
      final String iso = String.fromCharCodes(bytes, pos, pos + 2);
      pos += 2;
      final int minLat = data.getInt32(pos, Endian.little);
      final int minLon = data.getInt32(pos + 4, Endian.little);
      final int maxLat = data.getInt32(pos + 8, Endian.little);
      final int maxLon = data.getInt32(pos + 12, Endian.little);
      final int ringCount = data.getUint16(pos + 16, Endian.little);
      pos += 18;
      final rings = <Int32List>[];
      for (int r = 0; r < ringCount; r++) {
        final int n = varint();
        final ring = Int32List(2 * n);
        int lat = 0, lon = 0;
        for (int i = 0; i < n; i++) {
          lat += unzigzag(varint());
          lon += unzigzag(varint());
          ring[2 * i] = lat;
          ring[2 * i + 1] = lon;
        }
        rings.add(ring);
      }
      countries.add(_Country(iso, minLat, minLon, maxLat, maxLon, rings));
    }
    return CountryShapes._(countries);
  }

  /// ISO 3166-1 alpha-2 of the country at that position ("XX" for a territory
  /// with no code), or null at sea.
  String? countryAt(double lat, double lon) {
    final int la = (lat * 10000).round(), lo = (lon * 10000).round();
    for (final c in _countries) {
      if (c.contains(la, lo)) return c.iso;
    }
    return null;
  }
}

/// The number to offer at [lat], [lon]: the country's own when every point
/// within [marginKm] (two rings of eight around it) that is on land agrees on
/// it, else 112.
String emergencyNumberAt(CountryShapes shapes, double lat, double lon, {double marginKm = 25}) {
  String numberOf(String iso) => emergencyNumbers[iso] ?? defaultEmergencyNumber;
  final found = <String>{};
  final String? here = shapes.countryAt(lat, lon);
  if (here != null) found.add(numberOf(here));
  final double kmPerLonDeg = 111.32 * math.cos(lat * math.pi / 180).abs().clamp(0.05, 1.0);
  for (final double km in [marginKm / 2, marginKm]) {
    for (int i = 0; i < 8; i++) {
      final double bearing = i * math.pi / 4;
      final String? there = shapes.countryAt(
          lat + km / 111.32 * math.cos(bearing), lon + km / kmPerLonDeg * math.sin(bearing));
      if (there != null) found.add(numberOf(there));
    }
  }
  return found.length == 1 ? found.first : defaultEmergencyNumber;
}
