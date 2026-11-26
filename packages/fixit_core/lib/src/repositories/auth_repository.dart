import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/enums.dart';

/// The signed-in user, independent of the Supabase SDK types so the UI and
/// tests don't depend on them.
@immutable
class AppUser {
  const AppUser({required this.id, this.email});
  final String id;
  final String? email;

  @override
  bool operator ==(Object other) => other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// A user-facing auth failure (wrong code, network down, ...).
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.isNetwork = false});
  final String message;

  /// The server couldn't be reached; screens show their translated offline
  /// message instead of [message].
  final bool isNetwork;
  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  /// Emits the current user immediately, then on every sign-in/out.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  /// Emails a 6-digit code (and a magic link). [role] is stored as sign-up
  /// metadata the first time this email is used.
  Future<void> sendEmailOtp(String email, {UserRole? role});

  Future<void> verifyEmailOtp({required String email, required String code});

  Future<void> signInWithGoogle();

  /// For the seeded demo accounts (user testing, marking).
  Future<void> signInWithPassword({required String email, required String password});

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  static AppUser? _map(User? user) => user == null ? null : AppUser(id: user.id, email: user.email);

  @override
  Stream<AppUser?> authStateChanges() => _auth.onAuthStateChange.map((state) => _map(state.session?.user)).distinct();

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<void> sendEmailOtp(String email, {UserRole? role}) => _guard(
    () => _auth.signInWithOtp(
      email: email.trim(),
      emailRedirectTo: kIsWeb ? null : SupabaseConfig.mobileAuthRedirect,
      data: {if (role != null) 'role': role.name},
    ),
  );

  @override
  Future<void> verifyEmailOtp({required String email, required String code}) =>
      _guard(() => _auth.verifyOTP(email: email.trim(), token: code.trim(), type: OtpType.email));

  @override
  Future<void> signInWithGoogle() => _guard(
    () => _auth.signInWithOAuth(OAuthProvider.google, redirectTo: kIsWeb ? null : SupabaseConfig.mobileAuthRedirect),
  );

  @override
  Future<void> signInWithPassword({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  static const _offline = 'Could not reach Fixit. Check your connection and try again.';

  /// Turns SDK/network errors into [AuthFailure] with a readable message.
  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on AuthRetryableFetchException catch (e) {
      // The SDK's wrapper for network errors; its message is the raw
      // ClientException/SocketException text, not for users.
      debugPrint('Auth request failed: $e');
      throw const AuthFailure(_offline, isNetwork: true);
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on Exception catch (e) {
      debugPrint('Auth request failed: $e');
      throw const AuthFailure(_offline, isNetwork: true);
    }
  }
}
