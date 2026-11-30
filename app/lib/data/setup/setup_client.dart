// Hub setup (docs/api-contract.md section 4): claim-code handshake, Wi-Fi details, progress.
// The transport is either Bluetooth or the hub's temporary Wi-Fi; both carry the same requests.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../crypto/crypto.dart';
import '../errors.dart';
import '../models/models.dart';

/// What the hub's sticker QR code says.
class HubQr {
  const HubQr(this.hubId, this.claimCode);
  final String hubId;
  final String claimCode;

  /// Parses `sconce://hub?v=1&id=…&c=…`. Returns null for anything else.
  static HubQr? parse(String raw) {
    final u = Uri.tryParse(raw.trim());
    if (u == null || u.scheme != 'sconce' || u.host != 'hub') return null;
    final id = u.queryParameters['id'], c = u.queryParameters['c'];
    if (id == null || c == null || !RegExp(r'^[A-Z2-7]{26}$').hasMatch(c.toUpperCase())) return null;
    return HubQr(id, c.toUpperCase());
  }
}

/// What a camera's QR code says.
class CameraQr {
  const CameraQr(this.cameraId, this.adoptionKey);
  final String cameraId;
  final String adoptionKey;

  static CameraQr? parse(String raw) {
    final u = Uri.tryParse(raw.trim());
    if (u == null || u.scheme != 'sconce' || u.host != 'cam') return null;
    final id = u.queryParameters['id'], k = u.queryParameters['k'];
    if (id == null || k == null || k.length < 16) return null;
    return CameraQr(id, k.toUpperCase());
  }
}

/// One request/response carrier for setup messages.
abstract class SetupTransport {
  /// Sends [op] (`hello`, `auth`, `networks`, `wifi`, `status`) and returns the JSON body.
  Future<Map<String, dynamic>?> call(String op, Map<String, dynamic> body);

  /// SHA-256 of the TLS certificate seen, when the transport is HTTPS (else null).
  String? get seenCertSha256;

  /// Called once `auth` succeeds. Bluetooth seals every later frame with [sessionKey];
  /// HTTPS needs nothing (TLS already protects it).
  void secure(List<int> sessionKey, String setupId) {}

  Future<void> close();
}

/// Setup over HTTPS: the temporary Wi-Fi network (`https://192.168.4.1`), or the mock.
class HttpSetupTransport implements SetupTransport {
  HttpSetupTransport(this.base) {
    // Before `hello` the certificate is unknown; we record it and check it against the
    // hub's proof. After that only that certificate is accepted.
    _client.badCertificateCallback = (cert, host, port) {
      final seen = _sha(cert.der);
      if (_pin != null) return seen == _pin;
      _seen = seen;
      return true;
    };
  }

  final Uri base;
  final _client = HttpClient(context: SecurityContext(withTrustedRoots: false))..connectionTimeout = const Duration(seconds: 8);
  String? _seen;
  String? _pin;

  static String _sha(List<int> der) => sha256HexSync(der);

  @override
  String? get seenCertSha256 => _seen;

  /// After a verified `hello`, accept only this certificate.
  void pin(String sha) => _pin = sha;

  @override
  Future<Map<String, dynamic>?> call(String op, Map<String, dynamic> body) async {
    final (method, path) = switch (op) {
      'hello' => ('POST', '/setup/v1/hello'),
      'auth' => ('POST', '/setup/v1/auth'),
      'networks' => ('GET', '/setup/v1/networks?setupId=${body['setupId']}'),
      'wifi' => ('POST', '/setup/v1/wifi'),
      'status' => ('GET', '/setup/v1/status?setupId=${body['setupId']}'),
      _ => throw ArgumentError(op),
    };
    try {
      final req = await _client.openUrl(method, base.resolve(path)).timeout(const Duration(seconds: 10));
      if (method == 'POST') {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
      }
      final res = await req.close().timeout(const Duration(seconds: 10));
      final text = await utf8.decodeStream(res);
      if (res.statusCode >= 300) throw ApiError.fromResponse(res.statusCode, text);
      return text.isEmpty ? null : jsonDecode(text) as Map<String, dynamic>;
    } on ApiError {
      rethrow;
    } on HandshakeException {
      throw ApiError(ApiError.pinMismatch);
    } catch (e) {
      throw ApiError(e is TimeoutException ? ApiError.timeout : ApiError.network);
    }
  }

  @override
  void secure(List<int> sessionKey, String setupId) {}

  @override
  Future<void> close() async => _client.close(force: true);
}

/// Progress of the hub joining Wi-Fi.
class SetupStatus {
  const SetupStatus(this.state, {this.internetPath, this.setupNonce});
  final String state;
  final String? internetPath;
  final List<int>? setupNonce;

  static const failures = {'wrong_password', 'network_not_found', 'no_address', 'no_internet', 'relay_unreachable'};
  bool get isReady => state == 'ready';
  bool get isFailure => failures.contains(state);
  bool get isDone => isReady || isFailure;
}

/// Thrown when the hub cannot prove it knows the claim code: not the hub on the sticker.
class NotOurHubError implements Exception {
  const NotOurHubError();
}

/// Runs the setup conversation with one hub.
class SetupSession {
  SetupSession(this.qr, this.transport);
  final HubQr qr;
  final SetupTransport transport;

  String? _setupId;

  /// Pinned certificate fingerprint, known after [handshake].
  String? certSha256;
  bool ble = false;

  /// `hello` then `auth`. Throws [NotOurHubError] if the hub's proof is wrong.
  Future<void> handshake() async {
    final k = await setupKey(qr.claimCode, qr.hubId);
    final clientNonce = randomBytes(16);
    final hello = (await transport.call('hello', {'clientNonce': base64Encode(clientNonce)}))!;
    final hubNonce = base64Decode(hello['hubNonce'] as String);
    final cert = hello['certSha256'] as String;
    final proof = base64Decode(hello['proof'] as String);
    if (hello['hubId'] != qr.hubId || !bytesEqual(proof, await hubSetupProof(k, clientNonce, hubNonce, cert))) {
      throw const NotOurHubError();
    }
    final seen = transport.seenCertSha256;
    if (seen != null && seen != cert) throw const NotOurHubError();
    if (transport is HttpSetupTransport) (transport as HttpSetupTransport).pin(cert);
    certSha256 = cert;
    ble = hello['ble'] as bool? ?? false;
    _setupId = hello['setupId'] as String;
    await transport.call('auth', {'setupId': _setupId, 'proof': base64Encode(await appSetupProof(k, hubNonce, clientNonce))});
    transport.secure(await setupSessionKey(k, clientNonce, hubNonce), _setupId!);
  }

  Future<List<WifiNetwork>> networks() async {
    final r = await transport.call('networks', {'setupId': _setupId});
    return (r!['items'] as List).map((e) => WifiNetwork.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> sendWifi({required String ssid, required String password, bool hidden = false}) =>
      transport.call('wifi', {'setupId': _setupId, 'ssid': ssid, 'password': password, 'hidden': hidden});

  Future<SetupStatus> status() async {
    final r = (await transport.call('status', {'setupId': _setupId}))!;
    final n = r['setupNonce'] as String?;
    return SetupStatus(r['state'] as String, internetPath: r['internetPath'] as String?, setupNonce: n == null ? null : base64Decode(n));
  }

  /// Polls status every second until done or [timeout] (contract: up to 90 s).
  Stream<SetupStatus> watch({Duration every = const Duration(seconds: 1), Duration timeout = const Duration(seconds: 90)}) async* {
    final end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      SetupStatus s;
      try {
        s = await status();
      } on ApiError catch (e) {
        if (e.isOffline) {
          await Future<void>.delayed(every);
          continue;
        }
        rethrow;
      }
      yield s;
      if (s.isDone) return;
      await Future<void>.delayed(every);
    }
    yield const SetupStatus('timeout');
  }
}
