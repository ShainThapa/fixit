import 'package:supabase_flutter/supabase_flutter.dart';

/// Saves this device's Firebase Cloud Messaging token for the signed-in
/// user, so the `send-push` Edge Function can reach it.
abstract interface class PushTokenRepository {
  /// [platform] is `android`, `ios` or `web`.
  Future<void> register(String token, String platform);
}

class SupabasePushTokenRepository implements PushTokenRepository {
  SupabasePushTokenRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> register(String token, String platform) =>
      _client.rpc<void>('register_push_token', params: {'p_token': token, 'p_platform': platform});
}
