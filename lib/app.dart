import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/app_services.dart';

/// The app shell. The services are injected so the tests and the capture tests run
/// without real hardware.
class DeviceFeaturesApp extends StatelessWidget {
  const DeviceFeaturesApp({required this.services, super.key});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Device features',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5AAC)),
      ),
      home: HomeScreen(services: services),
    );
  }
}
