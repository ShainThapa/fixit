import 'package:fixit_core/fixit_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const local = 'http://127.0.0.1:54321';

  test('Android emulator reaches the host at 10.0.2.2', () {
    expect(deviceReachableUrl(local, platform: TargetPlatform.android, isWeb: false), 'http://10.0.2.2:54321');
    expect(deviceReachableUrl('http://localhost:54321', platform: TargetPlatform.android, isWeb: false),
        'http://10.0.2.2:54321');
  });

  test('web, iOS, LAN IPs and hosted URLs are left alone', () {
    expect(deviceReachableUrl(local, platform: TargetPlatform.android, isWeb: true), local);
    expect(deviceReachableUrl(local, platform: TargetPlatform.iOS, isWeb: false), local);
    expect(deviceReachableUrl('http://192.168.1.22:54321', platform: TargetPlatform.android, isWeb: false),
        'http://192.168.1.22:54321');
    expect(deviceReachableUrl('https://abc.supabase.co', platform: TargetPlatform.android, isWeb: false),
        'https://abc.supabase.co');
  });
}
