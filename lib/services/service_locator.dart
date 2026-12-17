import '../models/picked_image.dart';
import 'app_services.dart';
import 'biometric_service.dart';
import 'device_info_service.dart';
import 'gallery_service.dart';
import 'audio_service.dart';
import 'plugin_audio_service.dart';
import 'plugin_biometric_service.dart';
import 'plugin_device_info_service.dart';
import 'plugin_gallery_service.dart';

/// Builds the real services once at start up. The widget tests build their own fakes.
class ServiceLocator {
  const ServiceLocator._();

  static AppServices build() {
    return AppServices(
      deviceInfo: PluginDeviceInfoService(),
      gallery: PluginGalleryService(),
      biometrics: PluginBiometricService(),
      audio: PluginAudioService(),
    );
  }
}

/// The fake services used by the tests and by the capture tests.
class FakeBiometricService implements BiometricService {
  FakeBiometricService({this.available = true, this.succeeds = true});

  final bool available;
  final bool succeeds;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate({required String reason}) async => succeeds;
}

/// A device info fake with a fixed answer.
class FakeDeviceInfoService implements DeviceInfoService {
  const FakeDeviceInfoService();

  @override
  Future<DeviceSummary> read() async => const DeviceSummary(
    model: 'Pixel 6',
    systemVersion: 'Android 14 (SDK 34)',
    platform: 'Android',
  );
}

/// A gallery fake that returns the images it was given.
class FakeGalleryService implements GalleryService {
  FakeGalleryService(this.images);

  final List<PickedImage> images;

  @override
  Future<List<PickedImage>> pickImages() async => images;
}

/// An audio fake that records a fixed path and reports playback.
class FakeAudioService implements AudioService {
  bool isRecording = false;
  String? playedPath;

  @override
  Future<bool> startRecording() async {
    isRecording = true;
    return true;
  }

  @override
  Future<String?> stopRecording() async {
    isRecording = false;
    return '/tmp/fake-recording.m4a';
  }

  @override
  Future<void> play(String path) async {
    playedPath = path;
  }

  @override
  Future<void> stopPlayback() async {}
}
