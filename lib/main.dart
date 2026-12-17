import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/service_locator.dart';

/// Entry point. The services are built once, then handed to the app.
void main() {
  runApp(DeviceFeaturesApp(services: ServiceLocator.build()));
}
