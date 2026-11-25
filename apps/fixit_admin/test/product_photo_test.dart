import 'dart:typed_data';

import 'package:fixit_admin/src/data/admin_api.dart';
import 'package:fixit_admin/src/ui/product_photo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_admin_api.dart';

void main() {
  Future<(FakeAdminApi, ValueNotifier<String?>)> pump(
    WidgetTester tester,
    ({Uint8List bytes, String name, String? mimeType})? picked, {
    String? initial,
  }) async {
    final api = FakeAdminApi();
    final path = ValueNotifier<String?>(initial);
    addTearDown(path.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminApiProvider.overrideWithValue(api),
          pickProductImageProvider.overrideWithValue(() async => picked),
        ],
        child: MaterialApp(
          home: Scaffold(body: ProductPhotoField(path: path)),
        ),
      ),
    );
    return (api, path);
  }

  testWidgets('picking a photo uploads it to product-images and sets the path', (tester) async {
    final (api, path) = await pump(tester, (bytes: Uint8List(2048), name: 'tap.jpg', mimeType: 'image/jpeg'));
    await tester.tap(find.text('Upload photo'));
    await tester.pump();
    expect(api.uploads, hasLength(1));
    expect(api.uploads.single.$1, 'product-images');
    expect(api.uploads.single.$2, matches(RegExp(r'^products/\d+\.jpg$')));
    expect(path.value, api.uploads.single.$2);
    await tester.pump();
    expect(find.text('Replace'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets('a photo over 1 MB is refused with a message', (tester) async {
    final (api, path) = await pump(tester, (bytes: Uint8List(1024 * 1024 + 1), name: 'big.png', mimeType: null));
    await tester.tap(find.text('Upload photo'));
    await tester.pump();
    expect(api.uploads, isEmpty);
    expect(path.value, isNull);
    expect(find.textContaining('over 1 MB'), findsOneWidget);
  });

  testWidgets('a non-image file is refused', (tester) async {
    final (api, _) = await pump(tester, (bytes: Uint8List(10), name: 'notes.pdf', mimeType: 'application/pdf'));
    await tester.tap(find.text('Upload photo'));
    await tester.pump();
    expect(api.uploads, isEmpty);
    expect(find.text('Use a JPG, PNG or WebP image.'), findsOneWidget);
  });

  testWidgets('remove clears the photo', (tester) async {
    final (_, path) = await pump(tester, null, initial: 'products/1.jpg');
    await tester.tap(find.text('Remove'));
    await tester.pump();
    expect(path.value, isNull);
    expect(find.text('Upload photo'), findsOneWidget);
  });
}
