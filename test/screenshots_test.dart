import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:device_features/models/picked_image.dart';
import 'package:device_features/screens/audio_screen.dart';
import 'package:device_features/screens/device_info_screen.dart';
import 'package:device_features/screens/gallery_screen.dart';
import 'package:device_features/screens/home_screen.dart';
import 'package:device_features/screens/profile_screen.dart';
import 'package:device_features/services/app_services.dart';
import 'package:device_features/services/service_locator.dart';

AppServices _services({FakeGalleryService? gallery}) {
  return AppServices(
    deviceInfo: const FakeDeviceInfoService(),
    gallery: gallery ?? FakeGalleryService(const <PickedImage>[]),
    biometrics: FakeBiometricService(),
    audio: FakeAudioService(),
  );
}

/// Loads the text and icon fonts so the captured images are readable.
Future<void> _loadFonts() async {
  final FontLoader textLoader = FontLoader('AppFont')
    ..addFont(_fontData('test/fonts/AppFont.ttf'));
  await textLoader.load();

  final FontLoader iconLoader = FontLoader('MaterialIcons')
    ..addFont(_fontData('test/fonts/MaterialIcons-Regular.otf'));
  await iconLoader.load();
}

Future<ByteData> _fontData(String path) async {
  final Uint8List bytes = await File(path).readAsBytes();
  return ByteData.view(bytes.buffer);
}

Widget _app(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'AppFont',
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5AAC)),
    ),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('capture the home screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(HomeScreen(services: _services())));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home.png'),
    );
  });

  testWidgets('capture the device info screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(DeviceInfoScreen(services: _services())));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/device_info.png'),
    );
  });

  testWidgets('capture the gallery after picking images', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    final FakeGalleryService gallery = FakeGalleryService(const <PickedImage>[
      PickedImage(path: '/tmp/m15111/sample/photo_1.png', name: 'photo_1.png'),
      PickedImage(path: '/tmp/m15111/sample/photo_2.png', name: 'photo_2.png'),
    ]);
    await tester.pumpWidget(
      _app(GalleryScreen(services: _services(gallery: gallery))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Pick Image'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/gallery.png'),
    );
  });

  testWidgets('capture the profile page', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(const ProfileScreen()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profile.png'),
    );
  });

  testWidgets('capture the audio screen with a recording', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(AudioScreen(services: _services())));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Record Audio'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Stop recording'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/audio.png'),
    );
  });
}
