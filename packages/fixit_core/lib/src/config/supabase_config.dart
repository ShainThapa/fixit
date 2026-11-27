import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'http_client.dart';

/// Connection settings for Supabase, read at build time.
///
/// Pass them with `flutter run --dart-define-from-file=.env` (see
/// `.env.example` at the repo root). Nothing secret lives in the repo: the
/// publishable key is public by design, and RLS protects the data.
class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.publishableKey});

  factory SupabaseConfig.fromEnvironment() => const SupabaseConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    publishableKey: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  final String url;
  final String publishableKey;

  bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  /// Deep link Supabase redirects to after Google sign-in on mobile.
  /// Registered in AndroidManifest.xml and Info.plist.
  static const mobileAuthRedirect = 'np.fixit.app://login-callback';
}

/// Starts Supabase once at app launch. Returns false (instead of throwing)
/// when the app was built without config, so the UI can explain what to do.
Future<bool> initSupabase(SupabaseConfig config) async {
  if (!config.isConfigured) return false;
  await Supabase.initialize(
    url: deviceReachableUrl(config.url),
    publishableKey: config.publishableKey,
    httpClient: createHttpClient(),
  );
  return true;
}

/// The Android emulator cannot reach the computer at 127.0.0.1/localhost (that
/// is the emulator itself); the host machine is 10.0.2.2 there. Rewrites the
/// local Supabase URL so `.env` works unchanged on web, iOS simulator and the
/// Android emulator. A real phone still needs the computer's LAN IP in `.env`.
String deviceReachableUrl(String url, {TargetPlatform? platform, bool isWeb = kIsWeb}) {
  if (isWeb || (platform ?? defaultTargetPlatform) != TargetPlatform.android) return url;
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.host != '127.0.0.1' && uri.host != 'localhost')) return url;
  return uri.replace(host: '10.0.2.2').toString();
}
