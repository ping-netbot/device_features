import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'device_info_service.dart';

/// The real implementation, backed by device_info_plus.
class PluginDeviceInfoService implements DeviceInfoService {
  PluginDeviceInfoService({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  @override
  Future<DeviceSummary> read() async {
    if (Platform.isAndroid) {
      final AndroidDeviceInfo info = await _plugin.androidInfo;
      return DeviceSummary(
        model: '${info.manufacturer} ${info.model}',
        systemVersion:
            'Android ${info.version.release} (SDK ${info.version.sdkInt})',
        platform: 'Android',
      );
    }
    if (Platform.isIOS) {
      final IosDeviceInfo info = await _plugin.iosInfo;
      return DeviceSummary(
        model: info.utsname.machine,
        systemVersion: '${info.systemName} ${info.systemVersion}',
        platform: 'iOS',
      );
    }
    // Any other platform still gets a page rather than a crash.
    final String version = WidgetsBinding.instance.platformDispatcher.locale
        .toString();
    return DeviceSummary(
      model: Platform.operatingSystem,
      systemVersion: Platform.operatingSystemVersion.isEmpty
          ? version
          : Platform.operatingSystemVersion,
      platform: Platform.operatingSystem,
    );
  }
}
