import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import '../widgets/feature_card.dart';
import '../widgets/notice_card.dart';
import 'audio_screen.dart';
import 'device_info_screen.dart';
import 'gallery_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';

/// The home screen: one card per device feature, and the profile icon that asks for the
/// fingerprint before it opens the profile page.
class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.services, super.key});

  final AppServices services;

  /// Asks for the fingerprint and opens the profile only when it succeeds.
  Future<void> _openProfile(BuildContext context) async {
    final bool available = await services.biometrics.isAvailable();
    if (!context.mounted) {
      return;
    }
    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No fingerprint is enrolled on this device.'),
        ),
      );
      return;
    }
    final bool passed = await services.biometrics.authenticate(
      reason: 'Confirm your fingerprint to open the profile',
    );
    if (!context.mounted) {
      return;
    }
    if (!passed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The fingerprint was not confirmed.')),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => const ProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device features'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _openProfile(context),
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            const NoticeCard(
              title: 'Built for a phone',
              message:
                  'These features read real hardware. On a desktop they open but report '
                  'that the capability is not available.',
              icon: Icons.phone_android,
            ),
            FeatureCard(
              icon: Icons.memory,
              title: 'Device info',
              subtitle: 'Model and OS version, read at runtime',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      DeviceInfoScreen(services: services),
                ),
              ),
            ),
            FeatureCard(
              icon: Icons.photo_library_outlined,
              title: 'My gallery',
              subtitle: 'Pick several images from the device gallery',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      GalleryScreen(services: services),
                ),
              ),
            ),
            FeatureCard(
              icon: Icons.map_outlined,
              title: 'Google Map',
              subtitle: 'A red marker on Cairo Governorate',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const MapScreen(),
                ),
              ),
            ),
            FeatureCard(
              icon: Icons.fingerprint,
              title: 'Voice recorder',
              subtitle: 'Record a note and play it back',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      AudioScreen(services: services),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
