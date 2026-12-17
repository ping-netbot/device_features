/// The device facts the app shows on the first screen.
class DeviceSummary {
  const DeviceSummary({
    required this.model,
    required this.systemVersion,
    required this.platform,
  });

  final String model;
  final String systemVersion;
  final String platform;

  /// The single line the centre of the page shows: model and OS version together.
  String get headline => '$model\n$systemVersion';
}

/// Reads the device facts. The real implementation uses device_info_plus; the tests use
/// a fake, which is why the screens never import the plugin directly.
abstract class DeviceInfoService {
  Future<DeviceSummary> read();
}
