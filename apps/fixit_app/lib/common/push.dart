import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../router/app_router.dart';
import '../router/app_stage.dart';

/// Push notifications (Firebase Cloud Messaging).
///
/// Every in-app notification is also pushed to the user's devices by the
/// `send-push` Edge Function. The app's part is small: after sign-in it asks
/// for permission and saves this device's token; on sign-out it drops the
/// token so the next user of the phone doesn't get the previous user's
/// messages; tapping a push opens the notifications screen. While the app is
/// open, the notifications list already updates live, so foreground pushes
/// are not shown again.

/// The bits of Firebase Messaging the app uses, so tests can fake them.
abstract interface class PushClient {
  /// Asks for permission (first time only) and returns this device's token,
  /// or null if the user said no or push isn't available here.
  Future<String?> requestPermissionAndToken();
  Stream<String> get tokenRefresh;
  Future<void> deleteToken();

  /// Fires when the user taps a push while the app is in the background.
  Stream<void> get opened;

  /// True if the app was launched by tapping a push.
  Future<bool> launchedFromPush();
}

/// Null until `main` has set up Firebase (and always null in tests that
/// don't override it), in which case push is simply off.
final pushClientProvider = Provider<PushClient?>((_) => null);

/// Keeps this device's token in sync with who is signed in. Watched by the
/// app root so it lives as long as the app.
final pushSyncProvider = Provider<void>((ref) {
  final client = ref.watch(pushClientProvider);
  if (client == null) return;

  StreamSubscription<String>? refresh;
  Future<void> register(String token) async {
    try {
      await ref.read(pushTokenRepositoryProvider).register(token, _platform);
    } on Object catch (e) {
      debugPrint('push: saving token failed: $e');
    }
  }

  Future<void> onUser(AppUser? user, AppUser? previous) async {
    if (user?.id == previous?.id) return;
    await refresh?.cancel();
    refresh = null;
    if (previous != null) {
      // Signed out (or switched user): retire this device's token. The next
      // send to it fails as "unregistered" and the server drops the row.
      try {
        await client.deleteToken();
      } on Object catch (e) {
        debugPrint('push: deleting token failed: $e');
      }
    }
    if (user == null) return;
    final token = await client.requestPermissionAndToken();
    if (token == null) return;
    await register(token);
    refresh = client.tokenRefresh.listen(register);
  }

  ref.listen<AsyncValue<AppUser?>>(
    authStateProvider,
    (prev, next) => onUser(next.value, prev?.value),
    fireImmediately: true,
  );

  void openNotifications() => ref.read(routerProvider).push(Routes.notifications);
  final opened = client.opened.listen((_) => openNotifications());
  unawaited(client.launchedFromPush().then((yes) => yes ? openNotifications() : null));

  ref.onDispose(() {
    opened.cancel();
    refresh?.cancel();
  });
});

String get _platform => kIsWeb
    ? 'web'
    : defaultTargetPlatform == TargetPlatform.iOS
    ? 'ios'
    : 'android';

/// The real client, backed by Firebase Messaging. Create it only after
/// `Firebase.initializeApp`.
///
/// Uses classic FCM registration tokens (getToken / onTokenRefresh /
/// deleteToken). firebase_messaging 17 marks these deprecated in favour of
/// Firebase Installation ID "direct send", but the send-push function targets
/// `message.token` in the FCM HTTP v1 API, which takes registration tokens.
// ignore_for_file: deprecated_member_use
class FirebasePushClient implements PushClient {
  FirebasePushClient(this._messaging);
  final FirebaseMessaging _messaging;

  /// Web push needs the "Web Push certificate" key from the Firebase console
  /// (Project settings → Cloud Messaging). Without it, web skips push.
  static const _vapidKey = String.fromEnvironment('FIREBASE_VAPID_KEY');

  @override
  Future<String?> requestPermissionAndToken() async {
    try {
      if (kIsWeb && _vapidKey.isEmpty) return null;
      final settings = await _messaging.requestPermission();
      final allowed =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      if (!allowed) return null;
      return await _messaging.getToken(vapidKey: kIsWeb ? _vapidKey : null);
    } on Object catch (e) {
      // e.g. iOS simulator without APNs, or a browser that blocks push.
      debugPrint('push: no token: $e');
      return null;
    }
  }

  @override
  Stream<String> get tokenRefresh => _messaging.onTokenRefresh;

  @override
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Stream<void> get opened => FirebaseMessaging.onMessageOpenedApp;

  @override
  Future<bool> launchedFromPush() async => (await _messaging.getInitialMessage()) != null;
}
