import 'dart:async';

import 'package:fixit_app/common/push.dart';
import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePushClient implements PushClient {
  String? token = 'device-token-1';
  int deleted = 0;
  final refreshes = StreamController<String>.broadcast();

  @override
  Future<String?> requestPermissionAndToken() async => token;
  @override
  Stream<String> get tokenRefresh => refreshes.stream;
  @override
  Future<void> deleteToken() async => deleted++;
  @override
  Stream<void> get opened => const Stream.empty();
  @override
  Future<bool> launchedFromPush() async => false;
}

class _FakeTokens implements PushTokenRepository {
  final saved = <(String, String)>[];
  @override
  Future<void> register(String token, String platform) async => saved.add((token, platform));
}

void main() {
  late StreamController<AppUser?> auth;
  late _FakePushClient client;
  late _FakeTokens tokens;
  late ProviderContainer container;

  setUp(() {
    auth = StreamController<AppUser?>.broadcast();
    client = _FakePushClient();
    tokens = _FakeTokens();
    container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith((ref) => auth.stream),
        pushClientProvider.overrideWithValue(client),
        pushTokenRepositoryProvider.overrideWithValue(tokens),
      ],
    );
    container.listen(pushSyncProvider, (_, _) {}); // like the app root's watch
  });

  tearDown(() {
    container.dispose();
    auth.close();
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('signing in saves the device token; a refreshed token is saved too', () async {
    auth.add(const AppUser(id: 'u1'));
    await settle();
    await settle();
    expect(tokens.saved.map((t) => t.$1), ['device-token-1']);

    client.refreshes.add('device-token-2');
    await settle();
    expect(tokens.saved.map((t) => t.$1), ['device-token-1', 'device-token-2']);
  });

  test('signing out retires the token so the next user gets no old pushes', () async {
    auth.add(const AppUser(id: 'u1'));
    await settle();
    await settle();
    auth.add(null);
    await settle();
    expect(client.deleted, 1);

    client.refreshes.add('device-token-3');
    await settle();
    expect(tokens.saved.map((t) => t.$1), ['device-token-1'], reason: 'no saving while signed out');
  });

  test('permission refused: nothing is saved', () async {
    client.token = null;
    auth.add(const AppUser(id: 'u1'));
    await settle();
    await settle();
    expect(tokens.saved, isEmpty);
  });

  test('push is off when Firebase is not set up', () {
    final c = ProviderContainer(overrides: [pushTokenRepositoryProvider.overrideWithValue(tokens)]);
    addTearDown(c.dispose);
    c.listen(pushSyncProvider, (_, _) {}); // must not touch auth or Firebase
    expect(tokens.saved, isEmpty);
  });
}
