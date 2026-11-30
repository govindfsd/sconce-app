// Real-time channel (docs/api-contract.md section 7.7): one WebSocket per hub, resumed by
// sequence number, reconnected with backoff, token refreshed in place.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../models/models.dart';
import 'hub_client.dart';

enum RealtimeState { connecting, connected, waiting, signedOut }

class HubRealtime {
  HubRealtime(this.client);
  final HubClient client;

  final _messages = StreamController<HubMessage>.broadcast();
  final _state = StreamController<RealtimeState>.broadcast();
  WebSocket? _ws;
  Timer? _authTimer;
  bool _running = false;
  int _lastSeq = 0;
  int _attempt = 0;
  RealtimeState _current = RealtimeState.waiting;

  /// Messages, including `resync` (refetch everything) and `subscribed`.
  Stream<HubMessage> get messages => _messages.stream;
  Stream<RealtimeState> get states => _state.stream;
  RealtimeState get state => _current;

  void _set(RealtimeState s) {
    _current = s;
    _state.add(s);
  }

  void start() {
    if (_running) return;
    _running = true;
    unawaited(_loop());
  }

  Future<void> stop() async {
    _running = false;
    _authTimer?.cancel();
    await _ws?.close();
    _ws = null;
  }

  Future<void> dispose() async {
    await stop();
    await _messages.close();
    await _state.close();
  }

  Future<void> _loop() async {
    while (_running) {
      _set(RealtimeState.connecting);
      int? closeCode;
      try {
        final ep = await client.endpoint();
        final token = await client.tokens.get(client.hubId);
        final url = ep.url('/api/v1/ws').replace(scheme: 'wss');
        final ws = await WebSocket.connect(url.toString(),
                headers: {HttpHeaders.authorizationHeader: 'Bearer $token'}, customClient: ep.client)
            .timeout(const Duration(seconds: 12));
        _ws = ws;
        ws.pingInterval = const Duration(seconds: 25);
        ws.add(jsonEncode({'type': 'subscribe', 'since': _lastSeq}));
        _set(RealtimeState.connected);
        _attempt = 0;
        _scheduleAuth();
        await for (final raw in ws) {
          if (raw is! String) continue;
          final m = HubMessage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          if (m.type == 'subscribed') {
            // A hub that restarted counts from zero again.
            final hubSeq = (m.data['seq'] as num?)?.toInt() ?? 0;
            if (hubSeq < _lastSeq) _lastSeq = 0;
          }
          if (m.seq > 0) _lastSeq = m.seq;
          _messages.add(m);
        }
        closeCode = ws.closeCode;
      } catch (_) {
        await client.reconnect();
      }
      _authTimer?.cancel();
      _ws = null;
      if (!_running) break;
      if (closeCode == 4001) {
        // Access ended (removed, signed out everywhere). Stop until the app signs in again.
        _set(RealtimeState.signedOut);
        _running = false;
        break;
      }
      if (closeCode == 4008) client.tokens.forget(client.hubId);
      _set(RealtimeState.waiting);
      final delay = Duration(milliseconds: min(30000, 500 * pow(2, _attempt++).toInt()) + Random().nextInt(400));
      await Future<void>.delayed(delay);
    }
  }

  /// Sends a fresh token on the open socket before the current one expires.
  void _scheduleAuth() {
    _authTimer?.cancel();
    _authTimer = Timer.periodic(const Duration(seconds: 200), (_) async {
      try {
        final t = await client.tokens.get(client.hubId, force: true);
        _ws?.add(jsonEncode({'type': 'auth', 'token': t}));
      } catch (_) {}
    });
  }
}
