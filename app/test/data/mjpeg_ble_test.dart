import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/crypto/crypto.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/mjpeg.dart';
import 'package:sconce/data/setup/ble_setup_transport.dart';

Uint8List jpeg(int n, int size) => Uint8List.fromList([0xff, 0xd8, ...List.filled(size - 4, n), 0xff, 0xd9]);

List<int> part(Uint8List frame, {bool withLength = true}) => [
      ...latin1.encode('--frame\r\nContent-Type: image/jpeg\r\n${withLength ? 'Content-Length: ${frame.length}\r\n' : ''}\r\n'),
      ...frame,
      ...latin1.encode('\r\n'),
    ];

/// Splits bytes into awkward chunk sizes, as a network would.
Stream<List<int>> chunked(List<int> bytes, List<int> sizes) async* {
  var i = 0, k = 0;
  while (i < bytes.length) {
    final n = sizes[k++ % sizes.length];
    yield bytes.sublist(i, (i + n).clamp(0, bytes.length));
    i += n;
  }
}

void main() {
  group('MJPEG decoder', () {
    test('frames split across chunks, with Content-Length', () async {
      final frames = [jpeg(1, 500), jpeg(2, 1200), jpeg(3, 64)];
      final bytes = frames.expand(part).toList();
      final out = await chunked(bytes, [7, 333, 1, 90]).transform(const MjpegDecoder()).toList();
      expect(out.length, 3);
      for (var i = 0; i < 3; i++) {
        expect(out[i], frames[i]);
      }
    });

    test('frames without Content-Length use the JPEG end marker', () async {
      final frames = [jpeg(4, 300), jpeg(5, 301)];
      final bytes = frames.expand((f) => part(f, withLength: false)).toList();
      final out = await chunked(bytes, [50]).transform(const MjpegDecoder()).toList();
      expect(out, frames);
    });

    test('non-JPEG parts are dropped', () async {
      final bad = Uint8List.fromList(List.filled(40, 7));
      final bytes = [...part(bad), ...part(jpeg(6, 100))];
      final out = await Stream.value(bytes).transform(const MjpegDecoder()).toList();
      expect(out.length, 1);
    });
  });

  group('Bluetooth setup frames', () {
    test('length prefix, chunking and reassembly', () {
      final payload = utf8.encode(jsonEncode({'op': 'hello', 'body': {'x': 'y' * 500}}));
      final frame = FrameCodec.encode(payload);
      expect((frame[0] << 8) | frame[1], payload.length);
      final asm = FrameAssembler();
      final out = <Uint8List>[];
      for (final c in FrameCodec.chunk(frame, 20)) {
        out.addAll(asm.add(c));
      }
      expect(out.single, payload);
      // Two frames in one notification.
      final two = [...FrameCodec.encode([1, 2]), ...FrameCodec.encode([3])];
      expect(FrameAssembler().add(two), [
        [1, 2],
        [3],
      ]);
    });

    test('plain before auth, sealed after, errors decoded', () async {
      final app = SetupFrames();
      final hello = await app.request('hello', {'clientNonce': 'abc'});
      expect(jsonDecode(utf8.decode(hello.sublist(2))), {'op': 'hello', 'body': {'clientNonce': 'abc'}});

      final key = randomBytes(32);
      app.secure(key, 'stp_1');
      final sealed = await app.request('networks', {'setupId': 'stp_1'});
      final opened = await openSealed(key, sealed.sublist(2), 'stp_1');
      expect(jsonDecode(utf8.decode(opened))['op'], 'networks');

      // The hub answers sealed too; a 401 becomes an ApiError.
      final reply = await seal(key, utf8.encode(jsonEncode({'op': 'auth', 'status': 401, 'body': {'error': {'code': 'SETUP_PROOF_INVALID', 'message': 'no'}}})), 'stp_1');
      await expectLater(app.response(reply), throwsA(isA<ApiError>().having((e) => e.code, 'code', 'SETUP_PROOF_INVALID')));
      final ok = await seal(key, utf8.encode(jsonEncode({'op': 'status', 'status': 200, 'body': {'state': 'ready'}})), 'stp_1');
      expect((await app.response(ok))!['state'], 'ready');
    });
  });
}
