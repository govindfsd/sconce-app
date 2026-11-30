// Parses a `multipart/x-mixed-replace` MJPEG stream into JPEG frames.
// The camera has no video encoder, so on the home network the app shows these frames directly.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

class MjpegDecoder extends StreamTransformerBase<List<int>, Uint8List> {
  const MjpegDecoder({this.maxFrameBytes = 4 << 20});

  /// Frames larger than this are dropped (protects against a broken stream).
  final int maxFrameBytes;

  @override
  Stream<Uint8List> bind(Stream<List<int>> stream) async* {
    var buf = Uint8List(0);
    int? need; // body length from Content-Length, once headers are parsed
    var bodyStart = 0;

    await for (final chunk in stream) {
      buf = _concat(buf, chunk);
      while (true) {
        if (need == null) {
          final end = _indexOf(buf, const [13, 10, 13, 10]);
          if (end < 0) {
            if (buf.length > 64 << 10) buf = Uint8List(0); // garbage without headers
            break;
          }
          final headers = latin1.decode(buf.sublist(0, end)).toLowerCase();
          final m = RegExp(r'content-length:\s*(\d+)').firstMatch(headers);
          bodyStart = end + 4;
          if (m != null) {
            need = int.parse(m.group(1)!);
          } else {
            // No length: find the JPEG end marker instead.
            final eoi = _indexOf(buf, const [0xff, 0xd9], bodyStart);
            if (eoi < 0) break;
            need = eoi + 2 - bodyStart;
          }
        }
        if (buf.length < bodyStart + need) break;
        final frame = Uint8List.sublistView(buf, bodyStart, bodyStart + need);
        if (frame.length <= maxFrameBytes && frame.length > 2 && frame[0] == 0xff && frame[1] == 0xd8) {
          yield Uint8List.fromList(frame);
        }
        buf = Uint8List.fromList(buf.sublist(bodyStart + need));
        need = null;
      }
    }
  }

  static Uint8List _concat(Uint8List a, List<int> b) {
    final out = Uint8List(a.length + b.length);
    out.setAll(0, a);
    out.setAll(a.length, b);
    return out;
  }

  static int _indexOf(Uint8List hay, List<int> needle, [int from = 0]) {
    outer:
    for (var i = from; i <= hay.length - needle.length; i++) {
      for (var j = 0; j < needle.length; j++) {
        if (hay[i + j] != needle[j]) continue outer;
      }
      return i;
    }
    return -1;
  }
}
