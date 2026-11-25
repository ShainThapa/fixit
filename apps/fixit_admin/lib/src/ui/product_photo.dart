import 'dart:typed_data';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/admin_api.dart';

const productImagesBucket = 'product-images';

/// The bucket accepts these types up to 1 MB (see the storage migration).
const _maxBytes = 1024 * 1024;
const _types = {'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png', 'webp': 'image/webp'};

/// Picks one image from the computer. Large photos are scaled to 1200 px and
/// re-encoded so they fit the bucket's size limit. Tests can replace this.
typedef PickProductImage = Future<({Uint8List bytes, String name, String? mimeType})?> Function();

Future<({Uint8List bytes, String name, String? mimeType})?> _pickWithImagePicker() async {
  final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1200, maxHeight: 1200, imageQuality: 80);
  if (f == null) return null;
  return (bytes: await f.readAsBytes(), name: f.name, mimeType: f.mimeType);
}

final pickProductImageProvider = Provider<PickProductImage>((ref) => _pickWithImagePicker);

/// Product photo in the product form: preview, upload/replace and remove.
/// The photo uploads as soon as it is picked; [path] holds the stored path,
/// which the form saves into `products.image_path`.
class ProductPhotoField extends ConsumerStatefulWidget {
  const ProductPhotoField({super.key, required this.path});
  final ValueNotifier<String?> path;

  @override
  ConsumerState<ProductPhotoField> createState() => _ProductPhotoFieldState();
}

class _ProductPhotoFieldState extends ConsumerState<ProductPhotoField> {
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    setState(() => _error = null);
    final picked = await ref.read(pickProductImageProvider)();
    if (picked == null || !mounted) return;
    final ext = picked.name.contains('.') ? picked.name.split('.').last.toLowerCase() : '';
    final type = picked.mimeType ?? _types[ext];
    if (type == null || !_types.containsValue(type)) {
      setState(() => _error = 'Use a JPG, PNG or WebP image.');
      return;
    }
    if (picked.bytes.length > _maxBytes) {
      setState(() => _error = 'That image is over 1 MB. Use a smaller photo.');
      return;
    }
    final fileExt = _types.entries.firstWhere((e) => e.value == type).key;
    final path = 'products/${DateTime.now().microsecondsSinceEpoch}.$fileExt';
    setState(() => _busy = true);
    try {
      await ref.read(adminApiProvider).upload(productImagesBucket, path, picked.bytes, contentType: type);
      widget.path.value = path;
    } on AppFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder<String?>(
      valueListenable: widget.path,
      builder: (context, path, _) {
        final placeholder = Container(
          width: 120,
          height: 120,
          alignment: Alignment.center,
          color: FixitColors.surfaceTint,
          child: const Icon(Icons.image_outlined, size: 36),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _busy
                    ? Container(
                        width: 120,
                        height: 120,
                        alignment: Alignment.center,
                        color: FixitColors.surfaceTint,
                        child: const CircularProgressIndicator(),
                      )
                    : path == null
                    ? placeholder
                    : Image.network(
                        ref.read(adminApiProvider).publicUrl(productImagesBucket, path),
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        semanticLabel: 'Product photo',
                        errorBuilder: (_, _, _) => placeholder,
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Product photo', style: theme.textTheme.titleSmall),
                    Text(
                      'JPG, PNG or WebP, up to 1 MB. Shown in the store.',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _busy ? null : _pick,
                          icon: const Icon(Icons.upload_outlined),
                          label: Text(path == null ? 'Upload photo' : 'Replace'),
                        ),
                        if (path != null)
                          TextButton.icon(
                            onPressed: _busy ? null : () => widget.path.value = null,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Remove'),
                          ),
                      ],
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_error!, style: TextStyle(color: FixitColors.error, fontSize: 13)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Small thumbnail for the products table.
class ProductThumb extends ConsumerWidget {
  const ProductThumb({super.key, required this.path});
  final String? path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final box = Container(
      width: 40,
      height: 40,
      color: FixitColors.surfaceTint,
      child: const Icon(Icons.image_outlined, size: 20),
    );
    return Align(
      alignment: Alignment.centerLeft,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: path == null
            ? box
            : Image.network(
                ref.read(adminApiProvider).publicUrl(productImagesBucket, path!),
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => box,
              ),
      ),
    );
  }
}
