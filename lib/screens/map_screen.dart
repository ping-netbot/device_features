import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/notice_card.dart';

/// Phase 3: a full screen Google Map with a red marker on Cairo Governorate.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  /// The Cairo Governorate marker: 30.0444 N, 31.2357 E.
  static const LatLng cairo = LatLng(30.0444, 31.2357);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  Widget build(BuildContext context) {
    // The map needs a Google Maps API key in the Android manifest. Without it the widget
    // still builds, the tiles stay grey, and the notice below explains why.
    final bool isAndroidOrIos = Platform.isAndroid || Platform.isIOS;
    return Scaffold(
      appBar: AppBar(title: const Text('Google Map')),
      body: Stack(
        children: <Widget>[
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: MapScreen.cairo,
              zoom: 11,
            ),
            markers: <Marker>{
              Marker(
                markerId: const MarkerId('cairo'),
                position: MapScreen.cairo,
                infoWindow: const InfoWindow(title: 'Cairo Governorate'),
                // Red is the hue the brief asks for.
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed,
                ),
              ),
            },
            myLocationButtonEnabled: false,
          ),
          if (!isAndroidOrIos)
            const Align(
              alignment: Alignment.bottomCenter,
              child: NoticeCard(
                title: 'The map needs an Android or iOS device',
                message: 'The map widget only renders on a phone. On desktop it stays blank.',
                icon: Icons.map_outlined,
              ),
            ),
        ],
      ),
    );
  }
}
