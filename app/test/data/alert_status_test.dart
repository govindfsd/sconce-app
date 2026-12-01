import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/rules/timezone.dart';
import 'package:sconce/features/alerts/alerts_controller.dart';

void main() {
  // Monday 30 Nov 2026, 14:00 in India.
  final now = DateTime.parse('2026-11-30T14:00:00+05:30');
  const cam = Camera(id: 'C', name: 'Front door', online: true);
  const modes = Modes(away: ModeList(cameraIds: ['C']), night: ModeList(cameraIds: ['C']));

  AlertStatus status({Camera camera = cam, Alerts alerts = const Alerts(), String mode = 'away', Modes m = modes, DateTime? snoozed}) =>
      alertStatus(camera: camera, alerts: alerts, mode: mode, modes: m, snoozedUntil: snoozed, now: now, zone: HubZone.india);

  test('reasons, in the order the hub applies them', () {
    expect(status(), isA<AlertsOn>());
    expect(status(camera: cam.copyWith(privacy: true, online: false)), isA<CameraPrivate>());
    expect(status(camera: cam.copyWith(online: false), alerts: const Alerts(enabled: false)), isA<CameraOffline>());
    expect(status(alerts: const Alerts(enabled: false), mode: 'home'), isA<AlertsSwitchedOff>());
    expect(status(mode: 'home'), isA<NotInMode>().having((s) => s.mode, 'mode', 'home'));
    const night = Alerts(schedule: Schedule(enabled: true, windows: [Window(days: ['mon'], start: '22:00', end: '06:00')]));
    expect(status(alerts: night), isA<OutsideSchedule>());
    final until = now.add(const Duration(minutes: 30));
    expect(status(snoozed: until), isA<SnoozedUntil>().having((s) => s.until, 'until', until));
    expect(status(snoozed: now.subtract(const Duration(minutes: 1))), isA<AlertsOn>());
  });

  test('schedule presets round-trip, custom keeps its ranges', () {
    for (final p in [SchedulePreset.always, SchedulePreset.night, SchedulePreset.weekdayDaytime]) {
      expect(presetOf(scheduleFor(p, const Schedule())), p);
    }
    const mine = Schedule(enabled: true, windows: [Window(days: ['sat', 'sun'], start: '08:00', end: '20:00')]);
    expect(presetOf(mine), SchedulePreset.custom);
    expect(scheduleFor(SchedulePreset.custom, mine), mine);
    expect(scheduleFor(SchedulePreset.custom, const Schedule()).windows, isNotEmpty);
  });

  test('time range checks', () {
    expect(checkWindow(const Window(days: [], start: '09:00', end: '18:00')), WindowProblem.noDays);
    expect(checkWindow(const Window(days: ['mon'], start: '09:00', end: '09:00')), WindowProblem.sameTimes);
    expect(checkWindow(const Window(days: ['mon'], start: '22:00', end: '06:00')), isNull);
  });
}
