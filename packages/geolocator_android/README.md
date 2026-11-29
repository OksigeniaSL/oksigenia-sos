# geolocator_android, without Google Play Services

The Android side of the `geolocator` plugin, kept in this repository so that no
build downloads it from anyone's account and every reproducible build gets
exactly this code. The app uses it through `dependency_overrides` in its
`pubspec.yaml`.

- Source: `geolocator_android` 5.2.1 from baseflow/flutter-geolocator, tag
  `geolocator_android_v5.2.1` (commit
  `0b3a15bbbd8abadbec2d233a259436b7e6463dba`).
- Removed from it, as Zverik's fork did on 4.6.2 (commit
  `e3991f9e63514933e96b57a8f839ad6511c4afc2`, "Remove GMS"): the
  `play-services-location` dependency in `android/build.gradle` and
  `FusedLocationClient.java`. `GeolocationManager` always uses Android's own
  `LocationManager` (`LocationManagerClient`).
- Left out of the copy: the example app and the tests.
- License: MIT, as upstream (`LICENSE`, `AUTHORS`).

To move to a newer upstream version, take its `geolocator_android` folder from
the upstream tag, remove the same two things, and check the built APK with
`aapt`: no `com/google/android/gms` classes and the same permissions.
