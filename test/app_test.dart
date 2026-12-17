import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:device_features/app.dart';
import 'package:device_features/models/picked_image.dart';
import 'package:device_features/screens/audio_screen.dart';
import 'package:device_features/screens/device_info_screen.dart';
import 'package:device_features/screens/gallery_screen.dart';
import 'package:device_features/screens/home_screen.dart';
import 'package:device_features/screens/profile_screen.dart';
import 'package:device_features/services/app_services.dart';
import 'package:device_features/services/service_locator.dart';

AppServices _services({
  FakeBiometricService? biometrics,
  FakeGalleryService? gallery,
  FakeAudioService? audio,
}) {
  return AppServices(
    deviceInfo: const FakeDeviceInfoService(),
    gallery: gallery ?? FakeGalleryService(const <PickedImage>[]),
    biometrics: biometrics ?? FakeBiometricService(),
    audio: audio ?? FakeAudioService(),
  );
}

void main() {
  testWidgets('the home screen lists every device feature', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(DeviceFeaturesApp(services: _services()));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Device info'), findsOneWidget);
    expect(find.text('My gallery'), findsOneWidget);
    expect(find.text('Google Map'), findsOneWidget);
    expect(find.text('Voice recorder'), findsOneWidget);
  });

  testWidgets('the device info screen shows the model and the OS version', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: DeviceInfoScreen(services: _services())),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Pixel 6'), findsOneWidget);
    expect(find.textContaining('Android 14'), findsOneWidget);
  });

  testWidgets('picking images fills the gallery list', (
    WidgetTester tester,
  ) async {
    final FakeGalleryService gallery = FakeGalleryService(const <PickedImage>[
      PickedImage(path: '/tmp/one.jpg', name: 'one.jpg'),
      PickedImage(path: '/tmp/two.jpg', name: 'two.jpg'),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        home: GalleryScreen(services: _services(gallery: gallery)),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No images yet. Tap Pick Image to choose some.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Pick Image'));
    await tester.pumpAndSettle();

    expect(find.text('one.jpg'), findsOneWidget);
    expect(find.text('two.jpg'), findsOneWidget);
  });

  testWidgets('the profile opens only when the fingerprint succeeds', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DeviceFeaturesApp(
        services: _services(biometrics: FakeBiometricService(succeeds: true)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('a refused fingerprint keeps the profile closed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DeviceFeaturesApp(
        services: _services(biometrics: FakeBiometricService(succeeds: false)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.text('The fingerprint was not confirmed.'), findsOneWidget);
  });

  testWidgets('a device without an enrolled fingerprint says so', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      DeviceFeaturesApp(
        services: _services(biometrics: FakeBiometricService(available: false)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsNothing);
    expect(
      find.text('No fingerprint is enrolled on this device.'),
      findsOneWidget,
    );
  });

  testWidgets('recording reveals the play button and playback reports it', (
    WidgetTester tester,
  ) async {
    final FakeAudioService audio = FakeAudioService();
    await tester.pumpWidget(
      MaterialApp(
        home: AudioScreen(services: _services(audio: audio)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Play Audio'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Record Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Stop recording'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Stop recording'));
    await tester.pumpAndSettle();

    expect(find.text('Play Audio'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Play Audio'));
    await tester.pumpAndSettle();

    expect(audio.playedPath, '/tmp/fake-recording.m4a');
    expect(find.text('Playing the recording.'), findsOneWidget);
  });
}
