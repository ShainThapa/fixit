import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common/push.dart';
import 'router/app_router.dart';

class FixitApp extends ConsumerWidget {
  const FixitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    ref.watch(pushSyncProvider); // keeps this device's push token current
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: FixitTheme.light(),
      darkTheme: FixitTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
      // In-app text size (Settings) multiplies the system text scale.
      builder: (context, child) {
        if (settings.textScale == 1.0) return child!;
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1) * settings.textScale)),
          child: child!,
        );
      },
    );
  }
}
