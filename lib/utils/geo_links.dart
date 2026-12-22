/// Position block of Oksigenia's SMS.
///
/// Since decision 4 (28-11-2026) there is no `geo:` link: almost no SMS app
/// makes it tappable (GrapheneOS's own neither) and on an iPhone it opens
/// nothing. What reaches everyone:
/// - coordinates someone can read aloud to an emergency operator,
///   "43.19752 N 4.85733 W" (five decimals, about a metre);
/// - Google Maps, which most phones open;
/// - OpenStreetMap at street zoom (osm.org), for phones without Google and any
///   browser.
///
/// All GSM-7: it never forces UCS-2. See splitSmsSafely.
library;

String _hemisphere(double v, String pos, String neg) =>
    '${v.abs().toStringAsFixed(5)} ${v >= 0 ? pos : neg}';

/// "43.19752 N 4.85733 W".
String readableCoordinates(double lat, double lon) =>
    '${_hemisphere(lat, 'N', 'S')} ${_hemisphere(lon, 'E', 'W')}';

/// Google Maps and OpenStreetMap links, one per line, with a decimal point
/// whatever the phone's locale. Five decimals (about a metre) and osm.org, the
/// project's own short domain that redirects to openstreetmap.org: the 18
/// characters they save keep the SOS in two SMS in every Latin-script
/// language.
String mapLinks(double lat, double lon) {
  final la = lat.toStringAsFixed(5);
  final lo = lon.toStringAsFixed(5);
  return 'https://maps.google.com/?q=$la,$lo'
      '\nhttps://osm.org/?mlat=$la&mlon=$lo&zoom=15';
}

/// The readable coordinates and both links: the block every follow-up SMS
/// (beacon, live tracking, battery) carries.
String locationLines(double lat, double lon) =>
    '${readableCoordinates(lat, lon)}\n${mapLinks(lat, lon)}';
