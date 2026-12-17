import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import '../services/device_info_service.dart';

/// Phase 1: the device model and the OS version, centred on the page.
class DeviceInfoScreen extends StatefulWidget {
  const DeviceInfoScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<DeviceInfoScreen> createState() => _DeviceInfoScreenState();
}

class _DeviceInfoScreenState extends State<DeviceInfoScreen> {
  late Future<DeviceSummary> _summary;

  @override
  void initState() {
    super.initState();
    // device_info_plus answers asynchronously, so the page waits for it.
    _summary = widget.services.deviceInfo.read();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device info')),
      body: SafeArea(
        child: Center(
          child: FutureBuilder<DeviceSummary>(
            future: _summary,
            builder:
                (BuildContext context, AsyncSnapshot<DeviceSummary> snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const CircularProgressIndicator();
                  }
                  final DeviceSummary? summary = snapshot.data;
                  if (summary == null) {
                    return const Text(
                      'The device information could not be read.',
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.phone_android,
                          size: 56,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          summary.headline,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  );
                },
          ),
        ),
      ),
    );
  }
}
