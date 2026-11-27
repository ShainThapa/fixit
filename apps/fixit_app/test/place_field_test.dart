import 'package:fixit_app/common/place_field.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  /// Pumps a PlaceField and returns a getter for the last (place, areaId).
  Future<(String, int?)? Function()> pumpField(WidgetTester tester) async {
    (String, int?)? last;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [catalogueRepositoryProvider.overrideWithValue(FakeCatalogueRepository())],
        child: MaterialApp(
          theme: FixitTheme.light(),
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Form(
              child: PlaceField(district: District.kathmandu, onChanged: (place, area) => last = (place, area)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return () => last;
  }

  testWidgets('a known place is suggested and fills in its service area', (tester) async {
    final last = await pumpField(tester);
    await tester.enterText(find.byKey(const ValueKey('place')), 'shanti');
    await tester.pumpAndSettle();

    expect(find.text('Shantinagar'), findsOneWidget);
    expect(find.text('Baneshwor area'), findsOneWidget, reason: 'suggestion shows its area');
    await tester.tap(find.text('Shantinagar'));
    await tester.pumpAndSettle();

    expect(last(), ('Shantinagar', 1));
    expect(find.text('Nearest service area'), findsNothing);
  });

  testWidgets('an unknown place asks for the nearest service area', (tester) async {
    final last = await pumpField(tester);
    await tester.enterText(find.byKey(const ValueKey('place')), 'Naya Basti');
    await tester.pumpAndSettle();

    expect(last(), ('Naya Basti', null), reason: 'no area until one is picked');
    expect(find.text('Nearest service area'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thamel').last);
    await tester.pumpAndSettle();

    expect(last(), ('Naya Basti', 2), reason: 'the typed name is kept');
  });
}
