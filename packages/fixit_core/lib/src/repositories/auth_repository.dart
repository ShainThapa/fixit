import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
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

  /// Whether the server has Google sign-in switched on. False when it can't
  /// be reached, so the button is only shown when it can work.
  Future<bool> isGoogleEnabled();

  /// Email + password sign-in (the main way in; demo accounts use it too).
  Future<void> signInWithPassword({required String email, required String password});

  /// Creates an email + password account. [role] is stored as sign-up
  /// metadata, as with [sendEmailOtp]. Returns true when the account is signed
  /// in straight away, false when the server wants the email confirmed first.
  Future<bool> signUpWithPassword({required String email, required String password, UserRole? role});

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
  Future<bool> isGoogleEnabled() async {
    // The auth server's public settings list which providers are switched on.
    final base = _client.rest.url.replaceFirst(RegExp(r'/rest/v1$'), '');
    try {
      final res = await http
          // auth.headers carries the apikey (rest.headers doesn't; the SDK adds it later).
          .get(Uri.parse('$base/auth/v1/settings'), headers: _client.auth.headers)
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        debugPrint('Auth settings returned ${res.statusCode}');
        return false;
      }
      final external = (jsonDecode(res.body) as Map<String, dynamic>)['external'];
      return external is Map && external['google'] == true;
    } on Object catch (e) {
      debugPrint('Could not read auth settings: $e');
      return false;
    }
  }

  @override
  Future<void> signInWithPassword({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<bool> signUpWithPassword({required String email, required String password, UserRole? role}) async {
    // The sign-up function creates the account already confirmed, so no
    // email is sent (Fixit doesn't verify email sign-ups), then we sign in.
    try {
      await _client.functions.invoke(
        'sign-up',
        body: {'email': email.trim(), 'password': password, 'role': role?.name},
      );
    } on FunctionException catch (e) {
      // Not deployed (e.g. a local stack without it): normal sign-up.
      if (e.status == 404) return _signUpWithAuth(email: email, password: password, role: role);
      final details = e.details;
      final message = details is Map && details['error'] != null ? '${details['error']}' : 'Could not create the account';
      throw AuthFailure(message);
    } on Exception catch (e) {
      debugPrint('Sign-up failed: $e');
      throw const AuthFailure(_offline, isNetwork: true);
    }
    await _guard(() => _auth.signInWithPassword(email: email.trim(), password: password));
    return true;
  }

  Future<bool> _signUpWithAuth({required String email, required String password, UserRole? role}) async {
    AuthResponse? res;
    await _guard(
      () async => res = await _auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: kIsWeb ? null : SupabaseConfig.mobileAuthRedirect,
        data: {if (role != null) 'role': role.name},
      ),
    );
    return res?.session != null;
  }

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
