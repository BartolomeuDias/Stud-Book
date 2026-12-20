import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart';

void saveBytes(Uint8List bytes, String filename) {
  final blob = Blob([bytes.toJS].toJS);
  final url = URL.createObjectURL(blob);
  final anchor = HTMLAnchorElement()
    ..href = url
    ..download = filename;
  document.body!.append(anchor);
  anchor.click();
  anchor.remove();
  URL.revokeObjectURL(url);
}
