/// One image the user picked from the gallery.
///
/// The path is all the app needs to show it, and keeping it in a small model means the
/// screens do not depend on the picker package.
class PickedImage {
  const PickedImage({required this.path, required this.name});

  /// Absolute file path on the device.
  final String path;

  /// The file name, shown under the thumbnail.
  final String name;
}
