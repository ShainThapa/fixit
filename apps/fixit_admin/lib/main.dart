import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/admin_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final configured = await initSupabase(SupabaseConfig.fromEnvironment());

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        supabaseConfiguredProvider.overrideWithValue(configured),
      ],
      child: const AdminApp(),
    ),
  );
}



