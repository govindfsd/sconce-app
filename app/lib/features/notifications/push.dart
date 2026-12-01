// Receiving alerts (docs/api-contract.md section 7.3).
//
// A push carries only an encrypted payload and a thumbnail ID. The phone decrypts it with the
// home key (which only member phones and the hub hold), fetches and decrypts the thumbnail, and
// writes the text itself. Development builds receive pushes from the mock relay's push stream;
// release builds will receive the same data messages from Firebase Cloud Messaging.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/auth/auth_service.dart';
import '../../data/crypto/crypto.dart';
import '../../data/relay/relay_api.dart';
import '../../data/storage/secure_store.dart';

/// What a push said, after decrypting.
sealed class Notice {
  const Notice(this.hubId);
  final String hubId;
}

class EventNotice extends Notice {
  const EventNotice({
    required String hubId,
    required this.eventId,
    required this.type,
    required this.cameraId,
    required this.cameraName,
    required this.startedAt,
    this.thumbnail,
    this.labels = const [],
  }) : super(hubId);
  final String eventId, type;

  /// What the hub recognised (Phase 3): person, vehicle, animal.
  final List<String> labels;
  final String? cameraId, cameraName;
  final DateTime startedAt;
  final Uint8List? thumbnail;
}

/// Sent by the relay itself when it loses (or regains) contact with a hub.
class HubOnlineNotice extends Notice {
  const HubOnlineNotice(super.hubId, {required this.online});
  final bool online;
}

/// Source of push data messages (string maps, exactly as FCM delivers them).
abstract class PushReceiver {
  Stream<Map<String, String>> get messages;
  void start();
  Future<void> stop();

  /// The token to register with the relay (`POST /me/devices`).
  Future<String> token(String installId);

  /// Fires when [token] changed and needs registering again.
  Stream<void> get tokenChanges;
}

/// Development: the mock relay's push stream (`GET /v1/dev/push-stream`), reconnected with backoff.
class DevPushReceiver implements PushReceiver {
  DevPushReceiver(this.relay, this.auth);
  final RelayApi relay;
  final AuthService auth;
  final _out = StreamController<Map<String, String>>.broadcast();
  WebSocket? _ws;
  bool _running = false;

  @override
  Stream<Map<String, String>> get messages => _out.stream;

  @override
  Future<String> token(String installId) async => 'dev-$installId';

  @override
  Stream<void> get tokenChanges => const Stream.empty();

  @override
  void start() {
    if (_running) return;
    _running = true;
    unawaited(_loop());
  }

  Future<void> _loop() async {
    var attempt = 0;
    while (_running) {
      try {
        final ws = await WebSocket.connect(relay.wsUrl('/dev/push-stream').toString(),
            headers: {HttpHeaders.authorizationHeader: 'Bearer ${await auth.idToken()}'}).timeout(const Duration(seconds: 10));
        _ws = ws;
        attempt = 0;
        await for (final raw in ws) {
          if (raw is! String) continue;
          final rec = jsonDecode(raw) as Map<String, dynamic>;
          _out.add((rec['data'] as Map).map((k, v) => MapEntry('$k', '$v')));
        }
      } catch (_) {}
      _ws = null;
      if (!_running) break;
      await Future<void>.delayed(Duration(milliseconds: min(30000, 500 * pow(2, attempt++).toInt())));
    }
  }

  @override
  Future<void> stop() async {
    _running = false;
    await _ws?.close();
  }
}

typedef HomeKeyFetch = Future<({String keyId, List<int> key, Map<String, List<int>> all})> Function(String hubId);

/// Home keys by hub and key ID, kept in secure storage; fetched from the hub when unknown.
/// Kept ahead of time ([refresh]) so a push that arrives while the app is closed can be read
/// without reaching the hub.
class HomeKeys {
  HomeKeys(this._store, this._fetch);
  final SecureStore _store;
  final HomeKeyFetch _fetch;
  static const _index = 'homekey.index';

  Future<List<int>?> key(String hubId, String keyId) async {
    final saved = await _store.read('homekey.$hubId.$keyId');
    if (saved != null) return base64Decode(saved);
    // A new key (someone left the home): ask the hub for the current ones.
    return (await refresh(hubId))[keyId];
  }

  Future<void> _queue = Future.value();

  /// Runs [f] after every earlier key-list change (the list is read and rewritten).
  Future<T> _serial<T>(Future<T> Function() f) {
    final next = _queue.then((_) => f());
    _queue = next.then((_) {}, onError: (_) {});
    return next;
  }

  /// Fetches and saves the hub's current and previous keys.
  Future<Map<String, List<int>>> refresh(String hubId) => _serial(() => _refresh(hubId));

  Future<Map<String, List<int>>> _refresh(String hubId) async {
    final k = await _fetch(hubId);
    final names = {...await _names()};
    for (final e in k.all.entries) {
      await _store.write('homekey.$hubId.${e.key}', base64Encode(e.value));
      names.add('homekey.$hubId.${e.key}');
    }
    await _store.write(_index, jsonEncode(names.toList()));
    return k.all;
  }

  /// Forgets every key (signing out: this phone must no longer read the home's alerts).
  Future<void> clear() => _serial(_clear);

  Future<void> _clear() async {
    for (final n in await _names()) {
      await _store.delete(n);
    }
    await _store.delete(_index);
  }

  Future<List<String>> _names() async {
    final raw = await _store.read(_index);
    return raw == null ? const [] : (jsonDecode(raw) as List).cast<String>();
  }
}

/// Turns push data into a [Notice]. Returns null for anything it cannot read (wrong key,
/// tampered with, unknown kind): the person then sees only the plain fallback text.
Future<Notice?> decodePush(Map<String, String> data, {required HomeKeys keys, required Future<List<int>> Function(String blobId) blob}) async {
  final hubId = data['hubId'];
  if (hubId == null || data['v'] != '1') return null;
  switch (data['kind']) {
    case 'hub_offline':
      return HubOnlineNotice(hubId, online: false);
    case 'hub_online':
      return HubOnlineNotice(hubId, online: true);
    case 'event':
      final eventId = data['eventId'], keyId = data['keyId'], enc = data['enc'];
      if (eventId == null || keyId == null || enc == null) return null;
      try {
        final key = await keys.key(hubId, keyId);
        if (key == null) return null;
        final content = jsonDecode(utf8.decode(await openSealed(key, base64Decode(enc), '$hubId|$eventId'))) as Map<String, dynamic>;
        Uint8List? thumb;
        final blobId = data['blobId'];
        if (blobId != null) {
          try {
            thumb = await openSealed(key, await blob(blobId), '$hubId|$eventId|thumb');
          } catch (_) {
            // The text still shows without a picture.
          }
        }
        return EventNotice(
          hubId: hubId,
          eventId: eventId,
          type: content['type'] as String? ?? 'motion',
          labels: ((content['labels'] as List?) ?? const []).whereType<String>().toList(),
          cameraId: content['cameraId'] as String?,
          cameraName: content['cameraName'] as String?,
          startedAt: DateTime.tryParse(content['startedAt'] as String? ?? '') ?? DateTime.now(),
          thumbnail: thumb,
        );
      } catch (_) {
        return null;
      }
  }
  return null;
}

/// Development: the mock's push stream. With Firebase (AUTH=firebase), main.dart overrides this
/// with Firebase Cloud Messaging.
final pushReceiverProvider = Provider<PushReceiver>((ref) {
  final r = DevPushReceiver(ref.watch(relayApiProvider), ref.watch(authServiceProvider));
  ref.onDispose(r.stop);
  return r;
});

final homeKeysProvider = Provider<HomeKeys>((ref) => HomeKeys(ref.watch(secureStoreProvider), (hubId) async {
      final c = await ref.read(hubClientProvider(hubId).future);
      return c.homeKey();
    }));

/// The alert currently shown in the app (newest first), and what to do with it.
class NoticeController extends Notifier<List<Notice>> {
  StreamSubscription<Map<String, String>>? _sub;
  StreamSubscription<void>? _tokens;

  @override
  List<Notice> build() {
    final user = ref.watch(authUserProvider).value;
    final receiver = ref.watch(pushReceiverProvider);
    ref.onDispose(() {
      _sub?.cancel();
      _tokens?.cancel();
    });
    if (user == null) {
      unawaited(receiver.stop());
      return const [];
    }
    receiver.start();
    _sub = receiver.messages.listen((data) async {
      final n = await decodePush(data, keys: ref.read(homeKeysProvider), blob: ref.read(relayApiProvider).blob);
      if (n != null && ref.mounted) state = [n, ...state.take(4)];
    });
    unawaited(_register());
    _tokens = receiver.tokenChanges.listen((_) => _register());
    unawaited(_keepKeys());
    return const [];
  }

  /// Saves each home's keys now, so alerts that arrive while the app is closed can be read.
  Future<void> _keepKeys() async {
    try {
      final hubs = await ref.read(myHubsProvider.future);
      for (final h in hubs) {
        try {
          await ref.read(homeKeysProvider).refresh(h.hubId);
        } catch (_) {
          // Hub unreachable now; the next start tries again.
        }
      }
    } catch (_) {}
  }

  /// Keeps this phone registered for pushes (the token can change; the relay forgets
  /// devices after "sign out of all phones").
  Future<void> _register() async {
    try {
      final id = ref.read(installIdProvider);
      await ref.read(relayApiProvider).registerDevice(
            deviceId: id,
            fcmToken: await ref.read(pushReceiverProvider).token(id),
            platform: Platform.isIOS ? 'ios' : 'android',
          );
    } catch (_) {
      // Retried at the next start.
    }
  }

  void dismiss(Notice n) => state = state.where((x) => !identical(x, n)).toList();
}

final noticesProvider = NotifierProvider<NoticeController, List<Notice>>(NoticeController.new);
