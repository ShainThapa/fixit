// Downloads a CSV in the browser; elsewhere (tests, desktop) it is a no-op
// that returns false so the caller can copy to the clipboard instead.
export 'csv_download_stub.dart' if (dart.library.js_interop) 'csv_download_web.dart';
