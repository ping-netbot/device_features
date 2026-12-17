import 'package:image_picker/image_picker.dart';

import '../models/picked_image.dart';
import 'gallery_service.dart';

/// The real implementation, backed by image_picker's multi image picker.
class PluginGalleryService implements GalleryService {
  PluginGalleryService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<List<PickedImage>> pickImages() async {
    // pickMultiImage opens the gallery, lets the user select several images and returns
    // them only after the selection is confirmed.
    final List<XFile> files = await _picker.pickMultiImage();
    return files
        .map((XFile file) => PickedImage(path: file.path, name: file.name))
        .toList(growable: false);
  }
}
