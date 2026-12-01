import 'package:fixit_app/common/widgets.dart';
import 'package:fixit_app/features/pro/presentation/job_screens.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

void main() {
  setUp(() => FixitTheme.useGoogleFonts = false);

  testWidgets('pro rates a customer: dialog closes cleanly and the rating is sent', (tester) async {
    final pro = FakeProRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [proRepositoryProvider.overrideWithValue(pro)],
        child: MaterialApp(
          theme: FixitTheme.light(),
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => showRateCustomer(context, ref, fakeProJob()),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('4 stars'));
    await tester.enterText(find.byType(TextField), 'Friendly and clear');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(pro.ratings.single, (rating: 4, body: 'Friendly and clear'));
    expect(find.text('Thanks for the rating'), findsOneWidget);
  });

  testWidgets('text dialogs (report, cancel job, reject claim) close cleanly', (tester) async {
    String? result = 'not set';
    await tester.pumpWidget(
      MaterialApp(
        theme: FixitTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showTextDialog(
                context,
                title: 'Report a problem',
                body: 'Tell us what went wrong.',
                hint: 'What happened?',
                confirm: 'Send',
                cancel: 'Cancel',
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Pro left early');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(result, 'Pro left early');

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull, reason: 'cancel returns null');
  });
}
