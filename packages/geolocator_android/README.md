# geolocator_android, without Google Play Services

The Android side of the `geolocator` plugin, kept in this repository so that no
build downloads it from anyone's account and every reproducible build gets
exactly this code. The app uses it through `dependency_overrides` in its
`pubspec.yaml`.

- Source: Zverik's fork of baseflow/flutter-geolocator, commit
  `e3991f9e63514933e96b57a8f839ad6511c4afc2` ("Remove GMS"), which is
  `geolocator_android` 4.6.2.
- What that fork removes from upstream: the `play-services-location`
  dependency and `FusedLocationClient`. `GeolocationManager` always uses
  Android's own `LocationManager`.
- Left out of the copy: the example app and the tests.
- License: MIT, as upstream (`LICENSE`, `AUTHORS`).

To move to a newer upstream version, take its `geolocator_android` folder from
the upstream tag, remove the same two things, and check the built APK with
`aapt`: no `com/google/android/gms` classes and the same permissions.
