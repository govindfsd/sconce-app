// Typed client for the hub API (docs/api-contract.md section 7). Screens and repositories
// use this; it hides tokens, retries and which path (local or relay) is in use.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../errors.dart';
import '../models/models.dart';
import '../relay/relay_api.dart';
import 'hub_connection.dart';

/// Caches short-lived hub tokens (section 2.1) and renews them before they expire.
class HubTokens {
  HubTokens(this.relay, {required this.sid});
  final RelayApi relay;

  /// Session ID for this app install (one per phone). Lets the hub end just this phone's streams.
  final String sid;
  final _cache = <String, (String, DateTime)>{};

  Future<String> get(String hubId, {bool force = false}) async {
    final c = _cache[hubId];
    if (!force && c != null && c.$2.isAfter(DateTime.now().add(const Duration(seconds: 30)))) return c.$1;
    final t = await relay.hubToken(hubId, sid: sid);
    _cache[hubId] = t;
    return t.$1;
  }

  void forget(String hubId) => _cache.remove(hubId);
  void clear() => _cache.clear();
}

class HubClient {
  HubClient({required this.hubId, required this.pin, required this.connector, required this.tokens});

  final String hubId;
  final String pin;
  final HubConnector connector;
  final HubTokens tokens;

  HubEndpoint? _ep;
  Future<HubEndpoint>? _opening;

  /// The current path, or null before the first call.
  HubPath? get path => _ep?.path;

  Future<HubEndpoint> endpoint() {
    final ep = _ep;
    if (ep != null) return Future.value(ep);
    return _opening ??= connector.open(hubId, pin).then((e) {
      _ep = e;
      _opening = null;
      return e;
    }, onError: (Object e) {
      _opening = null;
      throw e is ApiError ? e : ApiError(ApiError.network);
    });
  }

  /// Drops the current path; the next call chooses again (e.g. after the phone changed network).
  Future<void> reconnect() async {
    final old = _ep;
    _ep = null;
    await old?.close();
  }

  Future<void> close() => reconnect();

  /// Sends a request. On a stale token it renews once; on a dead path it reconnects once.
  Future<Object?> call(String method, String path, {Object? body, bool retried = false}) async {
    final res = await send(method, path, body: body, retried: retried);
    final text = await utf8.decodeStream(res);
    if (res.statusCode >= 200 && res.statusCode < 300) return text.isEmpty ? null : jsonDecode(text);
    throw ApiError.fromResponse(res.statusCode, text);
  }

  /// Low-level: returns the streamed response (for images, clips and MJPEG). Non-2xx
  /// auth failures are retried once with a new token.
  Future<HttpClientResponse> send(String method, String path, {Object? body, List<int>? rawBody, Map<String, String>? headers, bool retried = false}) async {
    final ep = await endpoint();
    final token = await tokens.get(hubId, force: retried);
    HttpClientResponse res;
    try {
      final req = await ep.client.openUrl(method, ep.url('/api/v1$path')).timeout(const Duration(seconds: 15));
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      headers?.forEach(req.headers.set);
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
      } else if (rawBody != null) {
        req.contentLength = rawBody.length;
        req.add(rawBody);
      }
      res = await req.close().timeout(const Duration(seconds: 20));
    } on HandshakeException {
      await reconnect();
      throw ApiError(ApiError.pinMismatch);
    } catch (e) {
      await reconnect();
      if (!retried) return send(method, path, body: body, rawBody: rawBody, headers: headers, retried: true);
      throw ApiError(e is TimeoutException ? ApiError.timeout : ApiError.network);
    }
    if (res.statusCode == 401 && !retried) {
      await res.drain<void>();
      tokens.forget(hubId);
      return send(method, path, body: body, rawBody: rawBody, headers: headers, retried: true);
    }
    return res;
  }

  /// Bytes of a binary resource (snapshot, thumbnail).
  Future<List<int>> bytes(String path) async {
    final res = await send('GET', path);
    final b = await res.fold<List<int>>(<int>[], (a, c) => a..addAll(c));
    if (res.statusCode != 200) throw ApiError.fromResponse(res.statusCode, utf8.decode(b, allowMalformed: true));
    return b;
  }

  Map<String, dynamic> _m(Object? o) => o as Map<String, dynamic>;
  List<Map<String, dynamic>> _items(Object? o) => (_m(o)['items'] as List).cast<Map<String, dynamic>>();

  // ---- hub ----
  Future<Hub> hub() async => Hub.fromJson(_m(await call('GET', '/hub')));
  Future<Hub> rename(String name) async => Hub.fromJson(_m(await call('PATCH', '/hub', body: {'name': name})));
  Future<({String keyId, List<int> key, Map<String, List<int>> all})> homeKey() async {
    final r = _m(await call('GET', '/home-key'));
    final all = <String, List<int>>{r['keyId'] as String: base64Decode(r['key'] as String)};
    for (final p in (r['previous'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      all[p['keyId'] as String] = base64Decode(p['key'] as String);
    }
    return (keyId: r['keyId'] as String, key: all[r['keyId']]!, all: all);
  }

  /// Home Wi-Fi details, only for setting up a camera. Never store them.
  Future<({String ssid, String password})> wifiForCameraSetup() async {
    final r = _m(await call('GET', '/setup/wifi'));
    return (ssid: r['ssid'] as String, password: r['password'] as String);
  }

  // ---- cameras ----
  Future<List<Camera>> cameras() async => _items(await call('GET', '/cameras')).map(Camera.fromJson).toList();
  Future<Camera> camera(String id) async => Camera.fromJson(_m(await call('GET', '/cameras/$id')));
  Future<Camera> adopt({required String cameraId, required String adoptionKey, required String name, required String place, String? placeLabel}) async =>
      Camera.fromJson(_m(await call('POST', '/cameras/adopt', body: {
        'cameraId': cameraId,
        'adoptionKey': adoptionKey,
        'name': name,
        'place': place,
        'placeLabel': ?placeLabel,
      })));
  Future<Camera> updateCamera(String id, {String? name, String? place, String? placeLabel, bool? privacy}) async =>
      Camera.fromJson(_m(await call('PATCH', '/cameras/$id', body: {'name': ?name, 'place': ?place, 'placeLabel': ?placeLabel, 'privacy': ?privacy})));
  Future<void> removeCamera(String id) => call('DELETE', '/cameras/$id');
  Future<List<int>> snapshot(String id, {int maxWidth = 640}) => bytes('/cameras/$id/snapshot?maxWidth=$maxWidth');
  Future<Alerts> alerts(String id) async => Alerts.fromJson(_m(await call('GET', '/cameras/$id/alerts')));
  Future<Alerts> setAlerts(String id, Alerts a) async => Alerts.fromJson(_m(await call('PUT', '/cameras/$id/alerts', body: a.toJson())));
  Future<DateTime?> snooze(String id, int minutes) async {
    final r = _m(await call('POST', '/cameras/$id/snooze', body: {'minutes': minutes}));
    final s = r['snoozedUntil'] as String?;
    return s == null ? null : DateTime.parse(s);
  }

  Future<HubEvent> record(String id, {int seconds = 15}) async =>
      HubEvent.fromJson(_m(await call('POST', '/cameras/$id/record', body: {'seconds': seconds})));

  // ---- modes and notification settings ----
  Future<String> mode() async => _m(await call('GET', '/mode'))['mode'] as String;
  Future<String> setMode(String mode) async => _m(await call('PUT', '/mode', body: {'mode': mode}))['mode'] as String;
  Future<Modes> modes() async => Modes.fromJson(_m(await call('GET', '/modes')));
  Future<void> setModeCameras(String mode, List<String> cameraIds) => call('PUT', '/modes/$mode', body: {'cameraIds': cameraIds});
  Future<NotificationPrefs> notificationPrefs() async => NotificationPrefs.fromJson(_m(await call('GET', '/me/notifications')));
  Future<NotificationPrefs> setNotificationPrefs(NotificationPrefs p) async =>
      NotificationPrefs.fromJson(_m(await call('PUT', '/me/notifications', body: p.toJson())));
  Future<List<Snooze>> snoozes() async => _items(await call('GET', '/me/snoozes')).map(Snooze.fromJson).toList();

  // ---- events and storage ----
  Future<({List<HubEvent> items, String? next})> events({
    List<String>? cameraIds,
    List<String>? types,
    List<String>? labels,
    DateTime? from,
    DateTime? to,
    bool importantOnly = false,
    String? cursor,
    int limit = 50,
  }) async {
    final q = <String>[
      'limit=$limit',
      ...?cameraIds?.map((c) => 'cameraId=${Uri.encodeQueryComponent(c)}'),
      if (types != null && types.isNotEmpty) 'type=${types.join(',')}',
      if (labels != null && labels.isNotEmpty) 'label=${labels.join(',')}',
      if (from != null) 'from=${Uri.encodeQueryComponent(from.toUtc().toIso8601String())}',
      if (to != null) 'to=${Uri.encodeQueryComponent(to.toUtc().toIso8601String())}',
      if (importantOnly) 'important=true',
      if (cursor != null) 'cursor=${Uri.encodeQueryComponent(cursor)}',
    ];
    final r = _m(await call('GET', '/events?${q.join('&')}'));
    return (items: (r['items'] as List).map((e) => HubEvent.fromJson(e as Map<String, dynamic>)).toList(), next: r['nextCursor'] as String?);
  }

  Future<HubEvent> event(String id) async => HubEvent.fromJson(_m(await call('GET', '/events/$id')));
  Future<HubEvent> markImportant(String id, bool important) async =>
      HubEvent.fromJson(_m(await call('PATCH', '/events/$id', body: {'important': important})));
  Future<void> deleteEvent(String id) => call('DELETE', '/events/$id');
  Future<List<int>> eventThumbnail(String id) => bytes('/events/$id/thumb.jpg');
  Future<Storage> storage() async => Storage.fromJson(_m(await call('GET', '/storage')));

  // ---- live view ----
  Future<LiveSession> startLive(String cameraId, {required String transport, String quality = 'low', String? sdpOffer, bool audio = false}) async =>
      LiveSession.fromJson(_m(await call('POST', '/cameras/$cameraId/live', body: {
        'transport': transport,
        'quality': quality,
        'sdpOffer': ?sdpOffer,
        if (audio) 'audio': true,
      })));

  // ---- cloud backup (7.13) ----
  Future<BackupSettings> backup() async => BackupSettings.fromJson(_m(await call('GET', '/backup')));
  Future<BackupSettings> setBackup({required bool enabled}) async => BackupSettings.fromJson(_m(await call('PUT', '/backup', body: {'enabled': enabled})));

  // ---- arming by location (7.12) ----
  Future<AutoArm> autoArm() async => AutoArm.fromJson(_m(await call('GET', '/auto-arm')));
  Future<AutoArm> setAutoArm({required bool enabled, required bool disarmOnArrival}) async =>
      AutoArm.fromJson(_m(await call('PUT', '/auto-arm', body: {'enabled': enabled, 'disarmOnArrival': disarmOnArrival})));

  // ---- SMS fallback (7.11) ----
  Future<SmsSettings> sms() async => SmsSettings.fromJson(_m(await call('GET', '/sms')));
  Future<SmsSettings> setSms({required bool enabled, required List<SmsNumber> numbers}) async =>
      SmsSettings.fromJson(_m(await call('PUT', '/sms', body: {'enabled': enabled, 'numbers': [for (final n in numbers) n.toJson()]})));
  Future<int> testSms() async => (_m(await call('POST', '/sms/test'))['sent'] as num).toInt();

  // ---- firmware updates (7.10) ----
  Future<Updates> updates() async => Updates.fromJson(_m(await call('GET', '/updates')));
  Future<Updates> installUpdates([List<String> targets = const []]) async =>
      Updates.fromJson(_m(await call('POST', '/updates/install', body: {'targets': targets})));

  // ---- SIM data (7.9) ----
  Future<SimUsage> simUsage() async => SimUsage.fromJson(_m(await call('GET', '/sim/usage')));
  Future<SimUsage> setSimSettings({required int? limitBytes, required int warnPercent, required int resetDay}) async =>
      SimUsage.fromJson(_m(await call('PUT', '/sim/usage-settings', body: {'limitBytes': limitBytes, 'warnPercent': warnPercent, 'resetDay': resetDay})));

  // ---- activity log (7.8) ----

  /// Newest first; pass the previous page's `nextBefore` to get older entries.
  Future<({List<ActivityEntry> items, String? nextBefore})> activity({String? before, int limit = 50}) async {
    final q = before == null ? '' : '&before=${Uri.encodeQueryComponent(before)}';
    final r = _m(await call('GET', '/activity?limit=$limit$q'));
    return (
      items: ((r['items'] as List?) ?? const []).map((j) => ActivityEntry.fromJson(j as Map<String, dynamic>)).toList(),
      nextBefore: r['nextBefore'] as String?,
    );
  }

  // ---- sound (7.6a) ----

  /// Takes (or gives back) the talk turn. Throws ApiError TALK_BUSY while someone else talks.
  Future<void> talk(String sessionId, {required bool on}) => call('POST', '/live/$sessionId/talk', body: {'on': on});
  Future<void> playSiren(String cameraId, {int seconds = 30}) => call('POST', '/cameras/$cameraId/sound', body: {'sound': 'siren', 'seconds': seconds});
  Future<void> playMessage(String cameraId, String messageId) => call('POST', '/cameras/$cameraId/sound', body: {'sound': 'message', 'messageId': messageId});
  Future<void> stopSound(String cameraId) => call('DELETE', '/cameras/$cameraId/sound');
  Future<List<SpokenMessage>> messages() async =>
      ((_m(await call('GET', '/messages'))['items'] as List?) ?? const []).map((j) => SpokenMessage.fromJson(j as Map<String, dynamic>)).toList();
  Future<List<int>> messageAudio(String id) => bytes('/messages/$id/audio');
  Future<void> deleteMessage(String id) => call('DELETE', '/messages/$id');

  /// Uploads a recording (AAC in MP4, at most 15 s).
  Future<SpokenMessage> addMessage({required String name, required double durationS, required List<int> audio}) async {
    final res = await send('POST', '/messages?name=${Uri.encodeQueryComponent(name)}&durationS=${durationS.toStringAsFixed(1)}',
        headers: {'Content-Type': 'audio/mp4'}, rawBody: audio);
    final text = await utf8.decodeStream(res);
    if (res.statusCode != 201) throw ApiError.fromResponse(res.statusCode, text);
    return SpokenMessage.fromJson(_m(jsonDecode(text)));
  }
  Future<void> heartbeat(String sessionId) => call('POST', '/live/$sessionId/heartbeat');
  Future<LiveSession> setLiveQuality(String sessionId, String quality) async =>
      LiveSession.fromJson(_m(await call('PATCH', '/live/$sessionId', body: {'quality': quality})));
  Future<void> stopLive(String sessionId) async {
    try {
      await call('DELETE', '/live/$sessionId');
    } on ApiError catch (e) {
      if (e.code != 'NOT_FOUND') rethrow;
    }
  }
}
