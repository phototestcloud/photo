import 'dart:typed_data';

void downloadBytes(Uint8List bytes, String fileName) {
  throw UnsupportedError("Web download is only available on web targets.");
}
