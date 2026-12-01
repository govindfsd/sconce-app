import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/app/providers.dart';
import 'package:sconce/data/errors.dart';
import 'package:sconce/data/hub/hub_client.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/relay/relay_api.dart';
import 'package:sconce/features/home/home_controller.dart';
import 'package:sconce/features/live/live_controller.dart';
import 'package:sconce/features/onboarding/onboarding_providers.dart';
import 'package:sconce/features/onboarding/setup_platform.dart';
import 'package:sconce/features/live/live_sources.dart';

import 'app_test_helpers.dart';

const hubId = 'HUB-1', camId = 'CAM-1';
final jpeg = File('../mock_hub/internal/assets/media/frames/001.jpg').readAsBytesSync();

class FakeSource implements LiveSource {
  FakeSource(this.script, {this.audio = false});
  final SourceScript script;
  final bool audio;
  final controller = StreamController<LivePicture>.broadcast();
  @override
  String get transport => audio ? 'webrtc' : 'mjpeg';
  @override
  Stream<LivePicture> get pictures => controller.stream;
  @override
  int get bytesReceived => script.bytes;

  @override
  Future<LiveSession?> start(String quality) async {
    script.starts++;
    script.current = this;
    final err = script.errors.isNotEmpty ? script.errors.removeAt(0) : null;
    if (err != null) throw err;
    return LiveSession(sessionId: 's${script.starts}', cameraId: camId, transport: 'mjpeg', quality: quality, estKbps: qualityKbps[quality]!);
  }

  void frame() {
    script.bytes += jpeg.length;
    controller.add(FramePicture(Uint8List.fromList(jpeg)));
  }

  @override
  Future<void> setQuality(String quality) async => script.qualities.add(quality);
  @override
  Future<void> stop() async => script.stops++;
  @override
  Future<void> setMic(bool on) async => script.mics.add(on);
}

class SourceScript {
  final mics = <bool>[];
  final errors = <Object>[];
  final qualities = <String>[];
  int starts = 0, stops = 0, bytes = 0;
  FakeSource? current;
}

class FakeClient extends HubClient {
  FakeClient(RelayApi relay)
      : super(
          hubId: hubId,
          pin: 'x',
          connector: HubConnector(relayBase: Uri.parse('http://relay.invalid'), auth: relay.auth, discovery: FixedDiscovery({})),
          tokens: HubTokens(relay, sid: 's'),
        );
  @override
  HubPath? get path => HubPath.local;
  @override
  Future<HubEndpoint> endpoint() async => HubEndpoint(base: Uri.parse('https://hub.invalid'), client: HttpClient(), path: HubPath.local);
  @override
  Future<void> reconnect() async {}
  @override
  Future<void> heartbeat(String sessionId) async {}

  static final sound = <String>[];
  @override
  Future<void> talk(String sessionId, {required bool on}) async => sound.add('talk:$on');
  @override
  Future<void> playSiren(String cameraId, {int seconds = 30}) async => sound.add('siren:$seconds');
  @override
  Future<void> playMessage(String cameraId, String messageId) async => sound.add('message:$messageId');
  @override
  Future<List<SpokenMessage>> messages() async => const [SpokenMessage(id: 'm1', name: 'Parcel at the gate', durationS: 4)];
}

class AllowAll implements PermissionGate {
  final asked = <AppPermission>[];
  @override
  Future<PermissionResult> status(AppPermission p) async => asked.contains(p) ? PermissionResult.granted : PermissionResult.denied;
  @override
  Future<PermissionResult> request(AppPermission p) async {
    asked.add(p);
    return PermissionResult.granted;
  }

  @override
  Future<void> openSettings() async {}
}

class FakeHome extends HomeController {
  FakeHome(super.hubId);
  @override
  Future<HomeState> build() async => const HomeState(
        hub: Hub(id: hubId, name: 'Home'),
        cameras: [Camera(id: camId, name: 'Front door', online: true, nightVision: true)],
        role: 'owner',
        path: HubPath.local,
      );
}

class FakeSaver implements MediaSaver {
  final images = <Uint8List>[];
  @override
  Future<void> saveImage(Uint8List jpeg, String name) async => images.add(jpeg);
  @override
  Future<void> saveVideo(String path) async {}
}

/// Advances both clocks: Riverpod finishes some provider futures on the real event loop,
/// which the widget-test fake clock alone does not run.
Future<void> advance(WidgetTester tester, [Duration d = const Duration(milliseconds: 100)]) async {
  final steps = (d.inMilliseconds / 100).ceil().clamp(1, 1000);
  for (var i = 0; i < steps; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await tester.pump(Duration(milliseconds: d.inMilliseconds ~/ steps));
  }
}

/// Advances until [ok] holds (both clocks), failing after [max] steps.
Future<void> advanceUntil(WidgetTester tester, bool Function() ok, {int max = 50}) async {
  for (var i = 0; i < max && !ok(); i++) {
    await advance(tester);
  }
  expect(ok(), isTrue);
}

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<(SourceScript, FakeSaver)> openLive(WidgetTester tester, {NetworkKind net = NetworkKind.wifi, List<Object> errors = const []}) async {
  phone(tester);
  final script = SourceScript()..errors.addAll(errors);
  final saver = FakeSaver();
  final overrides = <Override>[
    hubClientProvider.overrideWith((ref, id) async => FakeClient(ref.watch(relayApiProvider))),
    homeProvider(hubId).overrideWith(() => FakeHome(hubId)),
    networkKindProvider.overrideWith((ref) => Stream.value(net)),
    mediaSaverProvider.overrideWithValue(saver),
    permissionGateProvider.overrideWithValue(AllowAll()),
    liveTimingsProvider.overrideWithValue(const LiveTimings(stallAfter: Duration(milliseconds: 600), restartAfter: Duration(seconds: 30))),
    liveSourceFactoryProvider.overrideWithValue((client, cameraId, {required remote, required fallback, audio = false}) => FakeSource(script, audio: audio)),
  ];
  final auth = await pumpApp(tester, overrides: overrides);
  await auth.signUp(email: 'priya@example.com', password: 'password1', displayName: 'Priya');
  await tester.pumpAndSettle();
  unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/live/$hubId/$camId'));
  await advance(tester, const Duration(milliseconds: 300));
  return (script, saver);
}

void main() {
  testWidgets('sound: listen switches to WebRTC with audio; hold to talk; siren asks first; messages', (tester) async {
    FakeClient.sound.clear();
    final (script, _) = await openLive(tester);
    script.current!.frame();
    await tester.pump();
    final sound = find.byKey(const Key('sound-on'));
    await tester.scrollUntilVisible(sound, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(sound);
    await advance(tester, const Duration(milliseconds: 300));
    expect(script.current!.audio, isTrue, reason: 'restarted with audio');
    script.current!.frame();
    await tester.pump();

    // Hold to talk: microphone on and the talk turn taken; letting go gives both back.
    final talk = find.byKey(const Key('talk'));
    await tester.ensureVisible(talk);
    final g = await tester.startGesture(tester.getCenter(talk));
    await advance(tester, const Duration(milliseconds: 200));
    expect(find.text('Talking…'), findsOneWidget);
    expect(script.mics, [true]);
    await g.up();
    await advance(tester, const Duration(milliseconds: 200));
    expect(script.mics, [true, false]);
    expect(FakeClient.sound, ['talk:true', 'talk:false']);

    // Siren only after confirming.
    await tester.ensureVisible(find.byKey(const Key('siren')));
    await tester.tap(find.byKey(const Key('siren')));
    await advance(tester);
    expect(find.text('Sound the siren on Front door?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('siren-confirm')));
    await advance(tester);
    expect(FakeClient.sound.last, 'siren:30');

    // A recorded message.
    await tester.ensureVisible(find.byKey(const Key('message')));
    await tester.tap(find.byKey(const Key('message')));
    await advance(tester, const Duration(milliseconds: 400));
    await tester.tap(find.text('Parcel at the gate'));
    await advance(tester);
    expect(FakeClient.sound.last, 'message:m1');
  });

  testWidgets('playing at home: picture, night vision, path, quality, snapshot', (tester) async {
    final (script, saver) = await openLive(tester);
    expect(find.text('Connecting to the camera…'), findsOneWidget);
    script.current!.frame();
    await tester.pump();
    expect(find.text('Connecting to the camera…'), findsNothing);
    expect(find.text('Front door'), findsOneWidget);
    expect(find.text('Night vision'), findsOneWidget);
    expect(find.text('On home Wi-Fi'), findsWidgets);
    expect(find.text('Medium · about 4.5 MB a minute'), findsOneWidget);
    expect(find.textContaining('On mobile data'), findsNothing);

    await tester.tap(find.byKey(const Key('snapshot')));
    await advance(tester);
    expect(saver.images.single, jpeg);
    // The snack bar shows on every scaffold in the stack.
    expect(find.text('Saved to your photos'), findsWidgets);
  });

  testWidgets('on mobile data: starts Low, shows the cost, quality can be raised', (tester) async {
    final (script, _) = await openLive(tester, net: NetworkKind.mobile);
    script.current!.frame();
    await tester.pump();
    expect(find.text('Low · about 2.3 MB a minute'), findsOneWidget);
    expect(find.text('On mobile data · about 2.3 MB a minute'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quality')));
    await advance(tester, const Duration(milliseconds: 400));
    expect(find.text('High · about 9.0 MB a minute'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quality-high')));
    await advance(tester, const Duration(milliseconds: 500));
    expect(script.qualities, ['high']);
    expect(find.text('On mobile data · about 9.0 MB a minute'), findsOneWidget);
  });

  testWidgets('two views already open: says so, Try again works', (tester) async {
    final (script, _) = await openLive(tester, errors: [ApiError('STREAM_BUSY', status: 503)]);
    await advance(tester);
    expect(find.text('Two live views are already open. Try again in a moment.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('live-retry')));
    await advance(tester, const Duration(milliseconds: 300));
    script.current!.frame();
    await tester.pump();
    expect(find.textContaining('Two live views'), findsNothing);
    expect(script.starts, 2);
  });

  testWidgets('video stalls: last picture stays with "Reconnecting…"', (tester) async {
    final (script, _) = await openLive(tester);
    script.current!.frame();
    await tester.pump();
    await advance(tester, const Duration(seconds: 2));
    expect(find.text('Reconnecting…'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    script.current!.frame();
    await tester.pump();
    expect(find.text('Reconnecting…'), findsNothing);
  });

  testWidgets('leaving the screen or the app stops the stream', (tester) async {
    final (script, _) = await openLive(tester);
    script.current!.frame();
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await advanceUntil(tester, () => script.stops == 1);
    expect(find.text('Paused'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await advanceUntil(tester, () => script.starts == 2);

    await tester.pageBack();
    await advanceUntil(tester, () => script.stops == 2);
  });
}
