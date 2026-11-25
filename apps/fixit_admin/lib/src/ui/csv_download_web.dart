import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Saves [csv] as a file through a temporary <a download> link.
bool downloadCsv(String filename, String csv) {
  // UTF-8 BOM so Excel shows Nepali text correctly.
  final blob = web.Blob(['﻿$csv'.toJS].toJS, web.BlobPropertyBag(type: 'text/csv;charset=utf-8'));
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  web.document.body!.append(a);
  a.click();
  a.remove();
  web.URL.revokeObjectURL(url);
  return true;
}
