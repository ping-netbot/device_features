import '../models/picked_image.dart';

/// Opens the device gallery. The real implementation uses image_picker; the tests use a
/// fake that returns prepared paths.
abstract class GalleryService {
  /// Opens the gallery for a multiple selection and returns what the user confirmed.
  Future<List<PickedImage>> pickImages();
}
