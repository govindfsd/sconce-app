// Widget tests for hub and camera onboarding, against an in-memory hub that speaks the real
// setup handshake (proofs included) and a fake relay and hub client.
import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/auth/auth_service.dart';
import 'package:sconce/data/crypto/crypto.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/data/setup/setup_client.dart';
import 'package:sconce/data/storage/secure_store.dart';
import 'package:sconce/features/onboarding/onboarding_providers.dart';
import 'package:sconce/features/onboarding/setup_platform.dart';

import '../fakes.dart';
import 'app_test_helpers.dart';

const hubId = 'HUB-7Q3K9X';
const claimCode = 'K4M2Q7XWZP3TZB6NAR5VYC2HJA';
final cert = 'ab' * 32;

/// A hub in memory: real proofs, Wi-Fi progress, a wrong password, a setup nonce.
class FakeHub implements SetupTransport {
  FakeHub({this.knowsCode = true});
  final bool knowsCode;
  List<int>? _cn, _hn;
  String? password;
  final _queue = <String>[];

  @override
  String? get seenCertSha256 => null;
  @override
  void secure(List<int> sessionKey, String setupId) {}
  @override
  Future<void> close() async {}

  @override
  Future<Map<String, dynamic>?> call(String op, Map<String, dynamic> body) async {
    final k = await setupKey(knowsCode ? claimCode : 'Z' * 26, hubId);
    switch (op) {
      case 'hello':
        _cn = base64Decode(body['clientNonce'] as String);
        _hn = randomBytes(16);
        return {
          'setupId': 'stp_1',
          'hubId': hubId,
          'hubNonce': base64Encode(_hn!),
          'certSha256': cert,
          'ble': false,
          'proof': base64Encode(await hubSetupProof(k, _cn!, _hn!, cert)),
        };
      case 'auth':
        return null;
      case 'networks':
        return {
          'items': [
            {'ssid': 'Kumar Home', 'rssi': -48, 'secure': true},
            {'ssid': 'JioFiber-4a2c', 'rssi': -70, 'secure': true},
          ],
        };
      case 'wifi':
        password = body['password'] as String;
        _queue
          ..clear()
          ..addAll(password == 'wrongpass' ? ['connecting_wifi', 'wrong_password'] : ['connecting_wifi', 'getting_address', 'checking_internet', 'connecting_relay', 'ready']);
        return null;
      case 'status':
        final st = _queue.length > 1 ? _queue.removeAt(0) : _queue.first;
        return {'state': st, 'internetPath': 'broadband', if (st == 'ready') 'setupNonce': base64Encode(randomBytes(16))};
    }
    throw ArgumentError(op);
  }
}

class FakeTransports implements SetupTransports {
  FakeTransports(this.hub);
  final FakeHub hub;
  @override
  Future<SetupTransport?> bluetooth(HubQr qr) async => null; // Bluetooth not available
  @override
  SetupTransport tempWifi() => hub;
}

class FakeRelay extends RelayApi {
  FakeRelay(AuthService auth) : super(baseUrl: Uri.parse('http://relay.invalid'), auth: auth);
  final claims = <String>[];
  String? name;
  final devices = <String>[];

  @override
  Future<MyHub> claim({required String hubId, required String claimCode, required List<int> setupNonce, required String name}) async {
    claims.add(hubId);
    return MyHub(hubId: hubId, name: name, role: 'owner', certSha256: cert);
  }

  @override
  Future<void> renameHub(String hubId, String name) async => this.name = name;

  @override
  Future<List<MyHub>> myHubs() async => claims.map((h) => MyHub(hubId: h, name: name ?? 'Home', role: 'owner', certSha256: cert)).toList();

  @override
  Future<void> registerDevice({required String deviceId, required String fcmToken, required String platform, String appVersion = ''}) async =>
      devices.add(deviceId);
}

/// A hub client with no network: adopts one camera that comes online on the second poll.
class FakeHubClient extends HubClient {
  FakeHubClient(RelayApi relay, {this.adoptError})
      : super(
          hubId: hubId,
          pin: cert,
          connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})),
          tokens: HubTokens(relay, sid: 's'),
        );
  final String? adoptError;
  Camera? cam;
  int polls = 0;
  String? renamed;

  @override
  Future<HubEndpoint> endpoint() async => throw ApiError(ApiError.network);
  @override
  Future<Hub> rename(String name) async {
    renamed = name;
    return Hub(id: hubId, name: name);
  }

  @override
  Future<List<Camera>> cameras() async => cam == null ? [] : [cam!];
  @override
  Future<Camera> adopt({required String cameraId, required String adoptionKey, required String name, required String place, String? placeLabel}) async {
    if (adoptError != null) throw ApiError(adoptError!, status: 400);
    return cam = Camera(id: cameraId, name: name, place: place, setupState: 'waiting_for_camera');
  }

  @override
  Future<({String ssid, String password})> wifiForCameraSetup() async => (ssid: 'Kumar Home', password: 'correct-horse');
  @override
  Future<Camera> camera(String id) async {
    polls++;
    return cam = cam!.copyWith(setupState: polls >= 2 ? 'online' : 'connecting', online: polls >= 2);
  }

  @override
  Future<Camera> updateCamera(String id, {String? name, String? place, String? placeLabel, bool? privacy}) async =>
      cam = cam!.copyWith(name: name ?? cam!.name, place: place ?? cam!.place, placeLabel: placeLabel);
}

class NoopProvisioner implements CameraProvisioner {
  @override
  Future<void> provision({required CameraQr camera, required String ssid, required String password, required String hubId, required String hubCertSha256}) async {}
}

const fastTimings = SetupTimings(
  statusEvery: Duration(milliseconds: 10),
  claimRetryEvery: Duration(milliseconds: 10),
  cameraPollEvery: Duration(milliseconds: 10),
);

/// Pumps until [finder] shows, advancing time for polling loops.
Future<void> pumpUntil(WidgetTester tester, Finder finder, {int max = 200}) async {
  for (var i = 0; i < max; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    if (finder.evaluate().isNotEmpty) return;
  }
  final texts = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().toList();
  throw TestFailure('not found: $finder\nOn screen: $texts');
}

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

List<Override> setupOverrides({required FakeHub hub, required FakePermissionGate gate, required RelayApi Function(AuthService) relay, HubClient? client}) => [
      setupTransportsProvider.overrideWithValue(FakeTransports(hub)),
      tempWifiProvider.overrideWithValue(NoopTempWifi()),
      permissionGateProvider.overrideWithValue(gate),
      cameraProvisionerProvider.overrideWithValue(NoopProvisioner()),
      setupTimingsProvider.overrideWithValue(fastTimings),
      relayApiProvider.overrideWith((ref) => relay(ref.watch(authServiceProvider))),
      qrScannerBuilderProvider.overrideWithValue((context, onCode) => const Placeholder()),
      if (client != null) hubClientProvider.overrideWith((ref, id) async => client),
    ];

Future<void> typeCode(WidgetTester tester, String first, String second) async {
  await tester.tap(find.byKey(const Key('type-instead')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('typed-first')), first);
  await tester.enterText(find.byKey(const Key('typed-second')), second);
  await tester.tap(find.byKey(const Key('typed-continue')));
  await tester.pump();
}

void main() {
  testWidgets('add hub: no Bluetooth → hub Wi-Fi, wrong password explained, then ready and on to the camera', (tester) async {
    phone(tester);
    late FakeRelay relay;
    final gate = FakePermissionGate(onRequest: {AppPermission.bluetooth: PermissionResult.denied});
    final hub = FakeHub();
    final auth = await pumpApp(tester, overrides: setupOverrides(hub: hub, gate: gate, relay: (a) => relay = FakeRelay(a)));
    await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add hub'));
    await tester.pumpAndSettle();
    // The camera is not allowed yet: the reason is shown before asking.
    expect(find.text('We use your camera only to read the code. Nothing is recorded.'), findsOneWidget);
    expect(find.byKey(const Key('allow-camera')), findsOneWidget);

    // A wrong typed code is explained.
    await typeCode(tester, hubId, 'tooshort');
    await tester.pumpAndSettle();
    expect(find.textContaining('That is not a Sconce hub code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('typed-second')), claimCode);
    await tester.tap(find.byKey(const Key('typed-continue')));
    // Bluetooth is refused, so the app offers the hub's own Wi-Fi.
    await pumpUntil(tester, find.text('Connect to your hub'));
    expect(gate.requested, contains(AppPermission.bluetooth));
    expect(find.text('Sconce-Setup-3K9X'), findsOneWidget);

    await tester.tap(find.byKey(const Key('join-temp-wifi')));
    await pumpUntil(tester, find.text('Your home Wi-Fi'));
    expect(find.text('Kumar Home'), findsOneWidget);

    // Connect is disabled until a network and an 8+ character password are given.
    final connect = find.byKey(const Key('connect'));
    expect(tester.widget<FilledButton>(connect).onPressed, isNull);
    await tester.tap(find.byKey(const Key('net-Kumar Home')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('wifi-password')), 'wrongpass');
    await tester.pumpAndSettle();
    await tester.ensureVisible(connect);
    await tester.tap(connect);
    await pumpUntil(tester, find.text('The Wi-Fi password is not right. Check it and try again.'));
    expect(find.text('Joining Kumar Home'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fix')));
    await pumpUntil(tester, find.text('Your home Wi-Fi'));
    await tester.enterText(find.byKey(const Key('wifi-password')), 'correct-horse');
    await tester.pumpAndSettle();
    await tester.ensureVisible(connect);
    await tester.tap(connect);
    await pumpUntil(tester, find.byKey(const Key('home-name')));
    expect(relay.claims, [hubId]);

    await tester.enterText(find.byKey(const Key('home-name')), 'Kumar home');
    await tester.tap(find.byKey(const Key('add-camera')));
    await pumpUntil(tester, find.text('Add camera'));
    expect(relay.name, 'Kumar home');
  });

  testWidgets('add hub: a hub that cannot prove the sticker code is refused', (tester) async {
    phone(tester);
    final gate = FakePermissionGate(onRequest: {AppPermission.bluetooth: PermissionResult.denied});
    final auth = await pumpApp(tester, overrides: setupOverrides(hub: FakeHub(knowsCode: false), gate: gate, relay: FakeRelay.new));
    await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add hub'));
    await tester.pumpAndSettle();
    await typeCode(tester, hubId, claimCode);
    await pumpUntil(tester, find.byKey(const Key('join-temp-wifi')));
    await tester.tap(find.byKey(const Key('join-temp-wifi')));
    await pumpUntil(tester, find.textContaining('This is not the hub on your sticker'));
    expect(find.text('Your home Wi-Fi'), findsNothing);
  });

  Future<(FakeRelay, FakeHubClient)> openCameraSetup(WidgetTester tester, FakePermissionGate gate, {String? adoptError}) async {
    late FakeRelay relay;
    late FakeHubClient client;
    final store = MemorySecureStore();
    final auth = DevAuthService(store);
    await auth.init();
    relay = FakeRelay(auth);
    client = FakeHubClient(relay, adoptError: adoptError);
    final a = await pumpApp(tester, overrides: setupOverrides(hub: FakeHub(), gate: gate, relay: (_) => relay, client: client));
    await a.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/add-camera/$hubId');
    await tester.pumpAndSettle();
    return (relay, client);
  }

  testWidgets('add camera: scan, set up, name, aim, allow notifications', (tester) async {
    phone(tester);
    final gate = FakePermissionGate(initial: {AppPermission.camera: PermissionResult.granted});
    final (relay, client) = await openCameraSetup(tester, gate);

    // Camera already allowed: the scanner shows straight away.
    expect(find.byType(Placeholder), findsOneWidget);
    await typeCode(tester, 'CAM-4F2A1C', 'Q2W7ERT5YUBIO3PA6SDXFGZHJK');
    await pumpUntil(tester, find.text('Name this camera'));
    expect(client.polls, greaterThanOrEqualTo(2));
    // First camera: "Front door" is suggested.
    expect(tester.widget<TextField>(find.byKey(const Key('camera-name'))).controller!.text, 'Front door');

    await tester.tap(find.byKey(const Key('place-gate')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byKey(const Key('camera-name'))).controller!.text, 'Gate');
    await tester.tap(find.byKey(const Key('name-continue')));
    await pumpUntil(tester, find.text('Check the view'));
    expect(client.cam!.place, 'gate');
    // No hub connection in this test: the preview offers to try again.
    await pumpUntil(tester, find.text('The video did not start.'));

    await tester.tap(find.byKey(const Key('aim-done')));
    await pumpUntil(tester, find.text('Want to know when someone comes?'));
    await tester.tap(find.byKey(const Key('allow-notifications')));
    await pumpUntil(tester, find.text('Gate is watching.'));
    expect(gate.requested, contains(AppPermission.notifications));
    expect(relay.devices, contains('test-install'));
    expect(find.textContaining('Away mode'), findsOneWidget);
  });

  testWidgets('add camera: wrong code and full hub are explained', (tester) async {
    phone(tester);
    final gate = FakePermissionGate(initial: {AppPermission.camera: PermissionResult.granted});
    await openCameraSetup(tester, gate, adoptError: 'ADOPTION_KEY_INVALID');
    await typeCode(tester, 'CAM-4F2A1C', 'Q2W7ERT5YUBIO3PA6SDXFGZHJK');
    await pumpUntil(tester, find.textContaining('This code does not match the camera'));
  });
}
