import 'package:supabase_flutter/supabase_flutter.dart';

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
  await Supabase.initialize(url: config.url, publishableKey: config.publishableKey);
  return true;
}
