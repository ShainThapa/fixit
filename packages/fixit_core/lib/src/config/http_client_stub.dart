import 'package:http/http.dart' as http;

/// On web the browser applies its own connection timeout.
http.Client createHttpClient() => http.Client();
