import 'package:fixit_core/fixit_core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Picks photos from the camera or gallery. Images are resized to at most
/// 1280 px and re-encoded at 70% quality, which keeps typical phone photos
/// well under 500 KB (spec: compress before upload on slow data).
abstract final class PhotoPicker {
  static final _picker = ImagePicker();

  static Future<List<PickedPhoto>> pick(BuildContext context, {int max = 4}) async {
    if (max <= 0) return const [];
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.takePhoto),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.chooseFromGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return const [];
    final files = source == ImageSource.camera
        ? [?await _picker.pickImage(source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 70)]
        : max == 1
        ? [?await _picker.pickImage(source: source, maxWidth: 1280, maxHeight: 1280, imageQuality: 70)]
        : await _picker.pickMultiImage(maxWidth: 1280, maxHeight: 1280, imageQuality: 70, limit: max);
    return [for (final f in files.take(max)) PickedPhoto(name: f.name, bytes: await f.readAsBytes())];
  }
}

/// Row of picked photo thumbnails with remove buttons, plus an add tile.
class PhotoStrip extends StatelessWidget {
  const PhotoStrip({super.key, required this.photos, required this.onAdd, required this.onRemove, this.max = 4});
  final List<PickedPhoto> photos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = Theme.of(context).colorScheme.primary;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < photos.length; i++)
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  photos[i].bytes,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.photoNumber(i + 1),
                ),
              ),
              Positioned(
                right: -10,
                top: -10,
                child: IconButton(
                  tooltip: l10n.removePhoto,
                  onPressed: () => onRemove(i),
                  icon: const CircleAvatar(
                    radius: 11,
                    backgroundColor: Colors.black87,
                    child: Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        if (photos.length < max)
          Semantics(
            button: true,
            label: l10n.addPhotos,
            excludeSemantics: true,
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primary.withValues(alpha: 0.4)),
                  color: primary.withValues(alpha: 0.06),
                ),
                child: Icon(Icons.add_a_photo_outlined, color: primary),
              ),
            ),
          ),
      ],
    );
  }
}
