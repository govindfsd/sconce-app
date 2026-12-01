import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sconce/data/hub/hub_connection.dart';
import 'package:sconce/data/models/models.dart' hide Clip;
import 'package:sconce/features/home/home_controller.dart';
import 'package:sconce/features/home/home_screen.dart';
import 'package:sconce/features/live/grid_screen.dart';

import 'app_test_helpers.dart';

const _hub = Hub(
  id: 'HUB-DEV001',
  name: 'Home',
  mode: 'away',
  storage: StorageSummary(totalBytes: 100, usedBytes: 42),
  internet: Internet(path: 'broadband', relayConnected: true, sim: SimInfo(present: true, signal: 3)),
);

const _front = Camera(id: 'CAM-1', name: 'Front door', place: 'front_door', online: true, armed: true);
const _gate = Camera(id: 'CAM-2', name: 'Gate', place: 'gate', online: false, armed: false);

Widget _view(HomeState s, {ValueChanged<String>? onMode, VoidCallback? onAdd, Brightness b = Brightness.light}) => wrap(
      HomeView(state: s, snapshot: (_) => null, onMode: onMode ?? (_) {}, onCamera: (_) {}, onAddCamera: onAdd ?? () {}),
      brightness: b,
    );

/// A typical phone: 360 × 800 logical pixels.
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

final _list = find.byType(Scrollable).first;

void main() {
  testWidgets('two cameras or more: "See all cameras" opens the grid', (tester) async {
    phone(tester);
    var opened = 0;
    await tester.pumpWidget(wrap(HomeView(
      state: const HomeState(hub: _hub, cameras: [_front, _gate], role: 'viewer', path: HubPath.local),
      snapshot: (_) => null,
      onMode: (_) {},
      onCamera: (_) {},
      onAddCamera: () {},
      onGrid: () => opened++,
    )));
    await tester.tap(find.byKey(const Key('open-grid')));
    expect(opened, 1);
    await tester.pumpWidget(wrap(HomeView(
      state: const HomeState(hub: _hub, cameras: [_front], role: 'owner', path: HubPath.local),
      snapshot: (_) => null,
      onMode: (_) {},
      onCamera: (_) {},
      onAddCamera: () {},
      onGrid: () => opened++,
    )));
    expect(find.byKey(const Key('open-grid')), findsNothing);
  });

  test('the grid refreshes less often away from home (data costs money)', () {
    expect(gridEvery(HubPath.local), const Duration(seconds: 2));
    expect(gridEvery(HubPath.remote), const Duration(seconds: 10));
  });

  testWidgets('tiles show online/offline and whether alerts are on; hub status in one place', (tester) async {
    phone(tester);
    await tester.pumpWidget(_view(const HomeState(hub: _hub, cameras: [_front, _gate], role: 'owner', path: HubPath.local)));
    expect(find.text('Front door'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Alerts on'), findsOneWidget);
    expect(find.text('Alerts off'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('On home Wi-Fi'), 200, scrollable: _list);
    expect(find.text('Home internet'), findsOneWidget);
    expect(find.text('SIM signal 3 of 4'), findsOneWidget);
    expect(find.text('42% of storage used'), findsOneWidget);
    expect(find.text('On mains power'), findsOneWidget);
  });

  testWidgets('owner changes mode; viewer cannot', (tester) async {
    phone(tester);
    String? picked;
    await tester.pumpWidget(_view(const HomeState(hub: _hub, cameras: [_front], role: 'owner', path: null), onMode: (m) => picked = m));
    await tester.tap(find.text('Night'));
    expect(picked, 'night');

    picked = null;
    await tester.pumpWidget(_view(const HomeState(hub: _hub, cameras: [_front], role: 'viewer', path: null), onMode: (m) => picked = m));
    await tester.tap(find.text('Home'), warnIfMissed: false);
    expect(picked, isNull);
  });

  testWidgets('no cameras: explains the next step', (tester) async {
    phone(tester);
    var added = false;
    await tester.pumpWidget(_view(const HomeState(hub: _hub, cameras: [], role: 'owner', path: null), onAdd: () => added = true));
    expect(find.text('Add your first camera'), findsOneWidget);
    await tester.tap(find.text('Add camera'));
    expect(added, isTrue);
  });

  testWidgets('hub on backup power and on SIM is shown as a warning', (tester) async {
    phone(tester);
    final hub = _hub.copyWith(power: const Power(source: 'battery', minutesLeft: 95), internet: const Internet(path: 'sim'));
    await tester.pumpWidget(_view(HomeState(hub: hub, cameras: const [], role: 'owner', path: HubPath.remote), b: Brightness.dark));
    await tester.scrollUntilVisible(find.text('Through the internet'), 200, scrollable: _list);
    expect(find.text('On backup power, about 95 min left'), findsOneWidget);
    expect(find.text('Mobile data (SIM)'), findsOneWidget);
  });
}
