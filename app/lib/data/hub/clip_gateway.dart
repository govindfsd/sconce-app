// Lets the phone's video player (AVPlayer / ExoPlayer) play clips from the hub.
//
// Those players fetch a URL themselves, so they cannot pin the hub's certificate or add the
// hub token. This serves http://127.0.0.1:<port>/<secret>/clip/<eventId> on the phone and
// forwards each request (including Range, for seeking) through [HubClient], which does both.
// The random secret in the path stops other apps on the phone from using the port.
import 'dart:async';
import 'dart:io';

import '../crypto/crypto.dart';
import 'hub_client.dart';

class ClipGateway {
  ClipGateway._(this._server, this._secret, this._client);

  final HttpServer _server;
  final String _secret;
  final HubClient _client;

  static Future<ClipGateway> start(HubClient client) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final g = ClipGateway._(server, base32Encode(randomBytes(15)).toLowerCase(), client);
    server.listen((req) => unawaited(g._handle(req)));
    return g;
  }

  /// URL the video player opens for [eventId].
  Uri clipUrl(String eventId) => Uri(scheme: 'http', host: '127.0.0.1', port: _server.port, path: '/$_secret/clip/$eventId');

  static final _eventId = RegExp(r'^[A-Za-z0-9_\-]{1,64}$');

  Future<void> _handle(HttpRequest req) async {
    final parts = req.uri.pathSegments;
    final res = req.response;
    if (req.method != 'GET' && req.method != 'HEAD' ||
        parts.length != 3 ||
        parts[0] != _secret ||
        parts[1] != 'clip' ||
        !_eventId.hasMatch(parts[2])) {
      res.statusCode = HttpStatus.notFound;
      await res.close();
      return;
    }
    try {
      final range = req.headers.value(HttpHeaders.rangeHeader);
      final upstream = await _client.send('GET', '/events/${parts[2]}/clip.mp4', headers: {
        HttpHeaders.rangeHeader: ?range,
      });
      res.statusCode = upstream.statusCode;
      for (final h in [HttpHeaders.contentTypeHeader, HttpHeaders.contentLengthHeader, HttpHeaders.contentRangeHeader, HttpHeaders.acceptRangesHeader]) {
        final v = upstream.headers.value(h);
        if (v != null) res.headers.set(h, v);
      }
      res.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      if (req.method == 'HEAD') {
        await upstream.drain<void>();
        await res.close();
      } else {
        await upstream.pipe(res);
      }
    } catch (_) {
      try {
        res.statusCode = HttpStatus.badGateway;
        await res.close();
      } catch (_) {}
    }
  }

  Future<void> close() => _server.close(force: true);
}
