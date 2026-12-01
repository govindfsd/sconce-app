import 'dart:convert';
import 'dart:io';

import '../auth/auth_service.dart';
import '../errors.dart';
import '../models/models.dart';

/// Client for the relay API (docs/api-contract.md section 5).
class RelayApi {
  RelayApi({required this.baseUrl, required this.auth, HttpClient? client}) : _http = client ?? HttpClient() {
    _http.connectionTimeout = const Duration(seconds: 10);
  }

  /// For example `https://relay.example.com` (no `/v1`).
  final Uri baseUrl;
  final AuthService auth;
  final HttpClient _http;

  Uri _u(String path) => baseUrl.resolve('/v1$path');

  /// WebSocket URL for a relay path (tunnel, push stream).
  Uri wsUrl(String path) => _u(path).replace(scheme: baseUrl.scheme == 'https' ? 'wss' : 'ws');

  Future<Object?> _call(String method, String path, {Object? body, bool retried = false}) async {
    final token = await auth.idToken(forceRefresh: retried);
    final HttpClientResponse res;
    final String text;
    try {
      final req = await _http.openUrl(method, _u(path)).timeout(const Duration(seconds: 15));
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.add(utf8.encode(jsonEncode(body)));
      }
      res = await req.close().timeout(const Duration(seconds: 20));
      text = await utf8.decodeStream(res);
    } on SocketException {
      throw ApiError(ApiError.network);
    } on HttpException {
      throw ApiError(ApiError.network);
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) throw ApiError(ApiError.timeout);
      rethrow;
    }
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }
    final err = ApiError.fromResponse(res.statusCode, text);
    if (err.code == 'TOKEN_EXPIRED' && !retried) return _call(method, path, body: body, retried: true);
    throw err;
  }

  Map<String, dynamic> _map(Object? o) => o as Map<String, dynamic>;
  List<Map<String, dynamic>> _items(Object? o) => (_map(o)['items'] as List).cast<Map<String, dynamic>>();

  // ---- account ----
  Future<Profile> me() async => Profile.fromJson(_map(await _call('GET', '/me')));
  Future<Profile> updateMe({String? displayName, String? phone, EmergencyContact? emergencyContact}) async =>
      Profile.fromJson(_map(await _call('PATCH', '/me', body: {
        'displayName': ?displayName,
        'phone': ?phone,
        if (emergencyContact != null) 'emergencyContact': emergencyContact.toJson(),
      })));
  /// Uploads a profile photo (JPEG, at most 1 MB).
  Future<String> uploadPhoto(List<int> jpeg) async {
    final req = await _http.openUrl('PUT', _u('/me/photo')).timeout(const Duration(seconds: 15));
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${await auth.idToken()}');
    req.headers.contentType = ContentType('image', 'jpeg');
    req.add(jpeg);
    final res = await req.close().timeout(const Duration(seconds: 30));
    final text = await utf8.decodeStream(res);
    if (res.statusCode != 200) throw ApiError.fromResponse(res.statusCode, text);
    return (jsonDecode(text) as Map<String, dynamic>)['photoUrl'] as String;
  }

  Future<void> deletePhoto() => _call('DELETE', '/me/photo');

  /// A profile photo. Photos need sign-in, so they are fetched here rather than by an image widget.
  Future<List<int>> photo(String url) async {
    final u = Uri.parse(url);
    if (u.host != baseUrl.host || u.port != baseUrl.port) throw ApiError(ApiError.badResponse);
    final req = await _http.getUrl(u);
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${await auth.idToken()}');
    final res = await req.close();
    final bytes = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
    if (res.statusCode != 200) throw ApiError.fromResponse(res.statusCode, '');
    return bytes;
  }

  Future<void> registerDevice({required String deviceId, required String fcmToken, required String platform, String appVersion = ''}) =>
      _call('POST', '/me/devices', body: {'deviceId': deviceId, 'fcmToken': fcmToken, 'platform': platform, 'appVersion': appVersion});
  Future<void> removeDevice(String deviceId) => _call('DELETE', '/me/devices/$deviceId');

  /// Encrypted clip backups (contract 5.6). Works without the hub.
  Future<List<CloudClip>> backups(String hubId) async =>
      ((_map(await _call('GET', '/hubs/$hubId/backups'))['items'] as List?) ?? const []).map((j) => CloudClip.fromJson(j as Map<String, dynamic>)).toList();

  /// Downloads one backup: still sealed with the home key (the caller opens it).
  Future<List<int>> downloadBackup(String hubId, String id) async {
    final url = Uri.parse(_map(await _call('GET', '/hubs/$hubId/backups/$id/download'))['url'] as String);
    final c = HttpClient();
    try {
      final res = await (await c.getUrl(url).timeout(const Duration(seconds: 15))).close();
      final b = await res.fold<List<int>>(<int>[], (a, x) => a..addAll(x));
      if (res.statusCode != 200) throw ApiError(ApiError.badResponse, status: res.statusCode);
      return b;
    } finally {
      c.close(force: true);
    }
  }

  /// Arming by location (contract 7.12): only "home", "away" or "off", never the location.
  Future<void> setPresence(String hubId, {required String deviceId, required String state}) =>
      _call('PUT', '/hubs/$hubId/presence', body: {'deviceId': deviceId, 'state': state});
  Future<void> signOutEverywhere() => _call('POST', '/me/sessions/revoke-all');
  Future<void> deleteAccount() => _call('DELETE', '/me');

  // ---- hubs ----
  Future<List<MyHub>> myHubs() async => _items(await _call('GET', '/me/hubs')).map(MyHub.fromJson).toList();
  Future<MyHub> claim({required String hubId, required String claimCode, required List<int> setupNonce, required String name}) async {
    final r = _map(await _call('POST', '/hubs/claim', body: {
      'hubId': hubId,
      'claimCode': claimCode,
      'setupNonce': base64Encode(setupNonce),
      'name': name,
    }));
    return MyHub(hubId: r['hubId'] as String, name: r['name'] as String? ?? name, role: r['role'] as String, online: true);
  }

  Future<void> renameHub(String hubId, String name) => _call('PATCH', '/hubs/$hubId', body: {'name': name});
  Future<void> releaseHub(String hubId) => _call('DELETE', '/hubs/$hubId');

  /// A hub token (section 2.1): `(token, expiresAt)`.
  Future<(String, DateTime)> hubToken(String hubId, {required String sid, bool offline = false}) async {
    final r = _map(await _call('POST', '/hubs/$hubId/token', body: {'sid': sid, if (offline) 'offline': true}));
    return (r['token'] as String, DateTime.parse(r['expiresAt'] as String));
  }

  Future<List<IceServer>> iceServers() async =>
      (_map(await _call('GET', '/turn-credentials'))['iceServers'] as List).map((e) => IceServer.fromJson(e as Map<String, dynamic>)).toList();

  // ---- members and invites ----
  Future<List<Member>> members(String hubId) async => _items(await _call('GET', '/hubs/$hubId/members')).map(Member.fromJson).toList();
  Future<void> setRole(String hubId, String uid, String role) => _call('PATCH', '/hubs/$hubId/members/$uid', body: {'role': role});
  Future<void> removeMember(String hubId, String uid) => _call('DELETE', '/hubs/$hubId/members/$uid');
  Future<void> setNotifyHubOffline(String hubId, bool on) => _call('PATCH', '/hubs/$hubId/members/me', body: {'notifyHubOffline': on});
  Future<Invite> invite(String hubId, {required String email, required String role}) async =>
      Invite.fromJson(_map(await _call('POST', '/hubs/$hubId/invites', body: {'email': email, 'role': role})));
  Future<List<Invite>> hubInvites(String hubId) async => _items(await _call('GET', '/hubs/$hubId/invites')).map(Invite.fromJson).toList();
  Future<void> cancelInvite(String hubId, String inviteId) => _call('DELETE', '/hubs/$hubId/invites/$inviteId');
  Future<List<Invite>> myInvites() async => _items(await _call('GET', '/me/invites')).map(Invite.fromJson).toList();
  Future<MyHub> acceptInvite(String inviteId) async {
    final r = _map(await _call('POST', '/invites/$inviteId/accept'));
    return MyHub(hubId: r['hubId'] as String, name: r['name'] as String? ?? '', role: r['role'] as String);
  }

  Future<void> declineInvite(String inviteId) => _call('POST', '/invites/$inviteId/decline');

  /// Encrypted notification thumbnail.
  Future<List<int>> blob(String blobId) async {
    final req = await _http.getUrl(_u('/blobs/$blobId'));
    req.headers.set(HttpHeaders.authorizationHeader, 'Bearer ${await auth.idToken()}');
    final res = await req.close();
    final bytes = await res.fold<List<int>>(<int>[], (a, b) => a..addAll(b));
    if (res.statusCode != 200) throw ApiError.fromResponse(res.statusCode, utf8.decode(bytes, allowMalformed: true));
    return bytes;
  }

  void close() => _http.close(force: true);
}
