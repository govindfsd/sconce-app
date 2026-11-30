// The one place that knows HOW the app reaches a hub (docs/api-contract.md sections 1, 3, 5.5).
// Everything above this layer sees a pinned HTTPS base URL and does not care whether it is
// the hub on the home network, the hub through the relay, or the mock.
import 'dart:async';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

import '../auth/auth_service.dart';
import '../crypto/crypto.dart';

/// How the app is reaching the hub right now. Shown in live view.
enum HubPath { local, remote }

/// A pinned HTTPS endpoint for one hub.
class HubEndpoint {
  HubEndpoint({required this.base, required this.client, required this.path, this.onClose});

  /// e.g. `https://192.168.1.20:443` (local) or `https://127.0.0.1:53411` (remote, via the tunnel bridge).
  final Uri base;
  final HttpClient client;
  final HubPath path;
  final Future<void> Function()? onClose;

  Uri url(String pathAndQuery) => base.resolve(pathAndQuery);

  Future<void> close() async {
    client.close(force: true);
    await onClose?.call();
  }
}

/// SHA-256 of a certificate's DER, lowercase hex: the pinned value.
Future<String> certSha256(List<int> der) async {
  final h = await Sha256().hash(der);
  return h.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// An HttpClient that trusts exactly one certificate fingerprint.
///
/// With no trusted roots, every certificate fails normal validation and reaches
/// `badCertificateCallback`, where we accept only the pinned one. The callback is sync,
/// so the fingerprint is computed with a sync SHA-256.
HttpClient pinnedClient(String pin, {void Function(String seen)? onMismatch}) {
  final c = HttpClient(context: SecurityContext(withTrustedRoots: false))
    ..connectionTimeout = const Duration(seconds: 6)
    ..idleTimeout = const Duration(seconds: 20)
    ..maxConnectionsPerHost = 4;
  c.badCertificateCallback = (cert, host, port) {
    final seen = sha256HexSync(cert.der);
    if (seen == pin.toLowerCase()) return true;
    onMismatch?.call(seen);
    return false;
  };
  return c;
}


/// Where a hub can be found on the home network, from mDNS or the last good connection.
class LocalAddress {
  const LocalAddress(this.host, this.port);
  final String host;
  final int port;
  @override
  String toString() => '$host:$port';
}

/// Finds hubs on the home network. Production: mDNS (`_sconce._tcp`), see discovery.dart.
abstract class HubDiscovery {
  /// The current address of [hubId], or null if it is not visible on this network.
  Future<LocalAddress?> find(String hubId, {Duration timeout = const Duration(seconds: 2)});
}

/// For tests and the emulator: a fixed address.
class FixedDiscovery implements HubDiscovery {
  FixedDiscovery(this.addresses);
  final Map<String, LocalAddress> addresses;
  @override
  Future<LocalAddress?> find(String hubId, {Duration timeout = const Duration(seconds: 2)}) async => addresses[hubId];
}

/// Opens connections to hubs, choosing local or remote automatically.
class HubConnector {
  HubConnector({required this.relayBase, required this.auth, required this.discovery, this.preferRemote = false});

  /// Relay base URL (http(s)://host:port).
  final Uri relayBase;
  final AuthService auth;
  final HubDiscovery discovery;

  /// Testing switch: skip the local path.
  bool preferRemote;

  /// Opens the best path to [hubId]. Local wins when the hub answers with the pinned
  /// certificate within a short time; otherwise the relay tunnel.
  Future<HubEndpoint> open(String hubId, String pin) async {
    if (!preferRemote) {
      final addr = await discovery.find(hubId);
      if (addr != null) {
        final ep = await _tryLocal(addr, pin);
        if (ep != null) return ep;
      }
    }
    return openRemote(hubId, pin);
  }

  Future<HubEndpoint?> _tryLocal(LocalAddress addr, String pin) async {
    final client = pinnedClient(pin);
    final base = Uri(scheme: 'https', host: addr.host, port: addr.port);
    try {
      // Any answer over the pinned TLS proves it is our hub; 401 is expected without a token.
      final req = await client.getUrl(base.resolve('/api/v1/hub')).timeout(const Duration(milliseconds: 1500));
      final res = await req.close().timeout(const Duration(milliseconds: 1500));
      await res.drain<void>();
      return HubEndpoint(base: base, client: pinnedClient(pin), path: HubPath.local);
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// Joins one loopback TCP connection to one relay tunnel. Either side closing closes the
  /// other; errors from a side that already closed are expected and ignored.
  Future<void> _bridge(Socket socket, Uri tunnelUrl, Set<Socket> open) async {
    open.add(socket);
    var closed = false;
    void shut([WebSocket? ws]) {
      if (closed) return;
      closed = true;
      open.remove(socket);
      socket.destroy();
      unawaited(ws?.close());
    }

    unawaited(socket.done.then((_) {}, onError: (Object _) {}));
    WebSocket ws;
    try {
      ws = await WebSocket.connect(tunnelUrl.toString(), headers: {
        HttpHeaders.authorizationHeader: 'Bearer ${await auth.idToken()}',
      }).timeout(const Duration(seconds: 12));
    } catch (_) {
      shut();
      return;
    }
    ws.pingInterval = const Duration(seconds: 30);
    socket.listen(
      (data) {
        if (!closed) ws.add(data);
      },
      onDone: () => shut(ws),
      onError: (Object _) => shut(ws),
      cancelOnError: true,
    );
    ws.listen(
      (data) {
        if (closed || data is! List<int>) return;
        try {
          socket.add(data);
        } catch (_) {
          shut(ws);
        }
      },
      onDone: () => shut(ws),
      onError: (Object _) => shut(ws),
      cancelOnError: true,
    );
  }

  /// Opens the relay path: a loopback TCP bridge where each connection becomes one relay
  /// tunnel. TLS runs from this app to the hub inside it, checked against [pin], so the
  /// relay only ever sees encrypted bytes.
  Future<HubEndpoint> openRemote(String hubId, String pin) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final tunnelUrl = relayBase
        .replace(scheme: relayBase.scheme == 'https' ? 'wss' : 'ws')
        .resolve('/v1/hubs/$hubId/tunnel');
    final open = <Socket>{};
    final sub = server.listen((socket) => unawaited(_bridge(socket, tunnelUrl, open)));
    return HubEndpoint(
      base: Uri(scheme: 'https', host: '127.0.0.1', port: server.port),
      client: pinnedClient(pin),
      path: HubPath.remote,
      onClose: () async {
        await sub.cancel();
        await server.close();
        // Copy: destroying a socket removes it from [open] through its done handler.
        for (final s in open.toList()) {
          s.destroy();
        }
      },
    );
  }
}
