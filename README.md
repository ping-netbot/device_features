# device_features - Flutter device features mini project

A small app that exercises five native device capabilities, one per screen: device info, the
gallery, Google Maps, a fingerprint-gated profile and voice recording.

Built with Flutter 3.50.3 (Dart 3.14.3): `device_info_plus`, `image_picker`, `google_maps_flutter`,
`local_auth`, `record` and `audioplayers`.

## Run it

```bash
flutter --version          # 3.50.3 or newer
flutter pub get
flutter run                # a phone or an emulator, see the permissions below
flutter analyze            # No issues found
flutter test               # 12 tests, all passing
```

Captured output of those commands is in `docs/command-output/`.

## What each phase delivers, and where it lives

| Phase | What it asks for | Where it is |
| --- | --- | --- |
| 1 Device info | A page with the device model and the OS version, centred, read at runtime | `lib/screens/device_info_screen.dart`, `lib/services/plugin_device_info_service.dart` |
| 2 Media access | An in-app gallery: a ListView of picked images and a "Pick Image" button that opens the device gallery for a multiple selection | `lib/screens/gallery_screen.dart`, `lib/services/plugin_gallery_service.dart` |
| 3 Maps and GPS | A page titled "Google Map" with a full-screen map and a red marker on Cairo Governorate | `lib/screens/map_screen.dart` |
| 4 Biometrics | A profile icon at the top right of the home screen that asks for the fingerprint and only then opens a profile page with image, name and email | `lib/screens/home_screen.dart`, `lib/screens/profile_screen.dart`, `lib/services/plugin_biometric_service.dart` |
| 5 Audio | A "Record Audio" button, then a "Play Audio" button that appears once a recording exists | `lib/screens/audio_screen.dart`, `lib/services/plugin_audio_service.dart` |

## Permissions and platform setup

Every permission the app touches, and where it has to be declared:

| Feature | Android | iOS |
| --- | --- | --- |
| Gallery | `READ_MEDIA_IMAGES` on Android 13+, `READ_EXTERNAL_STORAGE` below; image_picker uses the photo picker, which needs neither on Android 13+ | `NSPhotoLibraryUsageDescription` |
| Microphone | `RECORD_AUDIO` | `NSMicrophoneUsageDescription` |
| Fingerprint | `USE_BIOMETRIC`, and the activity must be a `FlutterFragmentActivity` for local_auth | `NSFaceIDUsageDescription` |
| Maps | `ACCESS_FINE_LOCATION` if the location layer is used, plus a Google Maps API key in `AndroidManifest.xml` | the Maps SDK for iOS key in `AppDelegate` |
| Internet | declared by Flutter by default, needed for the map tiles | - |

The two manifest edits that are easy to miss:

1. In `android/app/src/main/AndroidManifest.xml`, inside `<application>`:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_MAPS_API_KEY" />
   ```
   Get the key from the Google Cloud console with **Maps SDK for Android** enabled and restricted to
   the package name and the signing SHA-1. Without it the map screen still opens; the tiles stay grey.
2. In `android/app/src/main/kotlin/.../MainActivity.kt`, the activity must extend
   `FlutterFragmentActivity` rather than `FlutterActivity`, otherwise local_auth cannot show the
   fingerprint prompt.

## How the device access is wired

Each capability sits behind a small interface (`DeviceInfoService`, `GalleryService`,
`BiometricService`, `AudioService`) with a plugin-backed implementation and a fake one. The screens
take the interface from `AppServices`, so:

* no screen imports a plugin directly, and the plugin call is in exactly one file per feature;
* the widget tests run with fakes, no hardware and no permissions;
* swapping a plugin means one new class, not a screen rewrite.

## Honest notes

* Everything here needs a phone. This environment has no Android SDK, no emulator and no camera,
  microphone or fingerprint sensor, so the plugin-backed implementations were written against the
  current package APIs but not executed on a device. The fakes are what the tests exercise.
* The five screenshots in `docs/screenshots/` are rendered from the real widgets by Flutter's test
  renderer, not captured from a phone. The gallery capture shows the picked file names but the
  thumbnails are blank, because file-backed images do not paint in the test renderer; on a device they
  show the real images.
* The map screen has no API key committed. `docs/` does not contain one, and the README explains how
  to add your own rather than shipping a placeholder that silently fails.
* The profile page shows the name and email of the account this project was built for. Change them in
  `lib/screens/profile_screen.dart` if a different name should appear.

## Structure

```
lib/
├── main.dart                       entry point, builds the services
├── app.dart                        MaterialApp and theme
├── models/picked_image.dart        the picked image model
├── services/
│   ├── device_info_service.dart    the contract and the DeviceSummary model
│   ├── plugin_device_info_service.dart   device_info_plus
│   ├── gallery_service.dart        the contract
│   ├── plugin_gallery_service.dart image_picker, multiple selection
│   ├── biometric_service.dart      the contract
│   ├── plugin_biometric_service.dart  local_auth
│   ├── audio_service.dart          the contract
│   ├── plugin_audio_service.dart   record and audioplayers
│   ├── app_services.dart           carries the four services
│   └── service_locator.dart        builds the real ones, and the fakes for tests
├── screens/                        home, device info, gallery, map, profile, audio
└── widgets/                        feature card, app button, notice card
```
