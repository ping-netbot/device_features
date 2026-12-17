import 'audio_service.dart';
import 'biometric_service.dart';
import 'device_info_service.dart';
import 'gallery_service.dart';

/// Carries the four device services down the widget tree.
///
/// Every screen takes its service from here, so a screen never constructs a plugin and
/// the tests can inject fakes.
class AppServices {
  const AppServices({
    required this.deviceInfo,
    required this.gallery,
    required this.biometrics,
    required this.audio,
  });

  final DeviceInfoService deviceInfo;
  final GalleryService gallery;
  final BiometricService biometrics;
  final AudioService audio;
}
