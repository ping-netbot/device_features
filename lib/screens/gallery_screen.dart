import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/picked_image.dart';
import '../services/app_services.dart';
import '../widgets/app_button.dart';

/// Phase 2: the in-app gallery. A list of what the user picked, and a button that opens
/// the device gallery for a multiple selection.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final List<PickedImage> _images = <PickedImage>[];
  bool _isPicking = false;

  Future<void> _pickImages() async {
    setState(() {
      _isPicking = true;
    });
    try {
      final List<PickedImage> picked = await widget.services.gallery
          .pickImages();
      if (!mounted) {
        return;
      }
      setState(() {
        _images.addAll(picked);
        _isPicking = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isPicking = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The gallery could not be opened.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My gallery')),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: _images.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No images yet. Tap Pick Image to choose some.',
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _images.length,
                      itemBuilder: (BuildContext context, int index) {
                        final PickedImage image = _images[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.file(
                                  File(image.path),
                                  height: 160,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  // A missing file shows a placeholder instead of a red error box.
                                  errorBuilder:
                                      (
                                        BuildContext context,
                                        Object error,
                                        StackTrace? stackTrace,
                                      ) => Container(
                                        height: 160,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerHighest,
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.image_not_supported_outlined,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                image.name,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                label: 'Pick Image',
                icon: Icons.photo_library_outlined,
                isBusy: _isPicking,
                onPressed: _pickImages,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
