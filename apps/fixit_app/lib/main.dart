import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'common/push.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final configured = await initSupabase(SupabaseConfig.fromEnvironment());
  final push = await _initPush();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        supabaseConfiguredProvider.overrideWithValue(configured),
        pushClientProvider.overrideWithValue(push),
      ],
      child: const FixitApp(),
    ),
  );
}

/// Starts Firebase for push notifications. If that fails (no network on
/// first launch, a platform without config) the app still runs, just
/// without push.
Future<PushClient?> _initPush() async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    return FirebasePushClient(FirebaseMessaging.instance);
  } on Object catch (e) {
    debugPrint('push: Firebase did not start: $e');
    return null;
  }
}
