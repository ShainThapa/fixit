import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Gives up connecting after 10 s. Without this, an unreachable server (e.g.
/// 10.0.2.2 on a real phone, or the computer being off) hangs for minutes
/// before the app can show its offline message.
http.Client createHttpClient() => IOClient(HttpClient()..connectionTimeout = const Duration(seconds: 10));
