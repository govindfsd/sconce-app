// Alert settings: each member's notification choices, each camera's alert settings, and which
// cameras alert in each mode (docs/api-contract.md sections 7.2, 7.3 and 9).
import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/hub/hub_client.dart';
import '../../data/models/models.dart';
import '../../data/rules/rules.dart';
import '../../data/rules/timezone.dart';

/// Why a camera would or would not alert right now. Shown on the camera alerts screen.
sealed class AlertStatus {
  const AlertStatus();
}

class AlertsOn extends AlertStatus {
  const AlertsOn();
}

class CameraOffline extends AlertStatus {
  const CameraOffline();
}

class CameraPrivate extends AlertStatus {
  const CameraPrivate();
}

class AlertsSwitchedOff extends AlertStatus {
  const AlertsSwitchedOff();
}

class NotInMode extends AlertStatus {
  const NotInMode(this.mode);
  final String mode;
}

class OutsideSchedule extends AlertStatus {
  const OutsideSchedule();
}

class SnoozedUntil extends AlertStatus {
  const SnoozedUntil(this.until);
  final DateTime until;
}

/// Same order the hub applies (contract section 9), so the explanation matches what happens.
AlertStatus alertStatus({
  required Camera camera,
  required Alerts alerts,
  required String mode,
  required Modes modes,
  required DateTime? snoozedUntil,
  required DateTime now,
  required HubZone zone,
}) {
  if (camera.privacy) return const CameraPrivate();
  if (!camera.online) return const CameraOffline();
  if (!alerts.enabled) return const AlertsSwitchedOff();
  if (!(modes.of(mode)?.cameraIds.contains(camera.id) ?? false)) return NotInMode(mode);
  if (!armed(cameraId: camera.id, alerts: alerts, mode: mode, modes: modes, at: now, zone: zone)) return const OutsideSchedule();
  if (snoozedUntil != null && snoozedUntil.isAfter(now)) return SnoozedUntil(snoozedUntil);
  return const AlertsOn();
}

bool _canEdit(String role) => role == 'owner' || role == 'admin';

Future<String> _role(Ref ref, String hubId) async =>
    (await ref.watch(myHubsProvider.future)).where((h) => h.hubId == hubId).firstOrNull?.role ?? 'viewer';

/// Refetches when the hub says something relevant changed (another phone edited it).
Future<void> _refreshOn(Ref ref, String hubId, Set<String> types, void Function() refresh) async {
  final rt = await ref.watch(hubRealtimeProvider(hubId).future);
  final sub = rt.messages.where((m) => types.contains(m.type) || m.type == 'resync').listen((_) => refresh());
  ref.onDispose(sub.cancel);
}

// ---------------------------------------------------------------------------
// Notifications (per member)

class NotificationsState {
  const NotificationsState({required this.prefs, required this.personDetection, this.labels = const []});
  final NotificationPrefs prefs;
  final bool personDetection;

  /// What the hub can recognise (Phase 3); empty hides the label choices.
  final List<String> labels;

  NotificationsState withPrefs(NotificationPrefs p) => NotificationsState(prefs: p, personDetection: personDetection, labels: labels);
}

class NotificationsController extends AsyncNotifier<NotificationsState> {
  NotificationsController(this.hubId);
  final String hubId;
  late HubClient _client;

  @override
  Future<NotificationsState> build() async {
    _client = await ref.watch(hubClientProvider(hubId).future);
    final (prefs, hub) = await (_client.notificationPrefs(), _client.hub()).wait;
    return NotificationsState(prefs: prefs, personDetection: hub.features.person, labels: hub.features.labels);
  }

  /// Shows the change at once; puts it back and rethrows if the hub refuses.
  Future<void> _save(NotificationPrefs next) async {
    final before = state.requireValue;
    state = AsyncData(before.withPrefs(next));
    try {
      final saved = await _client.setNotificationPrefs(next);
      if (ref.mounted) state = AsyncData(before.withPrefs(saved));
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> setType(String type, bool on) {
    final p = state.requireValue.prefs;
    return _save(p.copyWith(types: {...p.types, type: on}));
  }

  Future<void> setCritical(bool on) => _save(state.requireValue.prefs.copyWith(critical: on));

  Future<void> setLabel(String label, bool on) {
    final p = state.requireValue.prefs;
    return _save(p.copyWith(labels: {...p.labels, label: on}));
  }

  Future<void> setQuietHours(QuietHours q) => _save(state.requireValue.prefs.copyWith(quietHours: q));
}

final notificationsProvider = AsyncNotifierProvider.autoDispose.family<NotificationsController, NotificationsState, String>(NotificationsController.new);

// ---------------------------------------------------------------------------
// One camera's alerts

class CameraAlertsState {
  const CameraAlertsState({
    required this.camera,
    required this.alerts,
    required this.mode,
    required this.modes,
    required this.snoozedUntil,
    required this.zone,
    required this.role,
  });
  final Camera camera;
  final Alerts alerts;
  final String mode;
  final Modes modes;
  final DateTime? snoozedUntil;
  final HubZone zone;
  final String role;

  bool get canEdit => _canEdit(role);

  AlertStatus status(DateTime now) =>
      alertStatus(camera: camera, alerts: alerts, mode: mode, modes: modes, snoozedUntil: snoozedUntil, now: now, zone: zone);

  CameraAlertsState copy({Alerts? alerts, DateTime? snoozedUntil, bool clearSnooze = false}) => CameraAlertsState(
        camera: camera,
        alerts: alerts ?? this.alerts,
        mode: mode,
        modes: modes,
        snoozedUntil: clearSnooze ? null : (snoozedUntil ?? this.snoozedUntil),
        zone: zone,
        role: role,
      );
}

class CameraAlertsController extends AsyncNotifier<CameraAlertsState> {
  CameraAlertsController(this.key);
  final (String, String) key;
  String get hubId => key.$1;
  String get cameraId => key.$2;
  late HubClient _client;

  @override
  Future<CameraAlertsState> build() async {
    _client = await ref.watch(hubClientProvider(hubId).future);
    final role = await _role(ref, hubId);
    await _refreshOn(ref, hubId, {'alerts.updated', 'modes.updated', 'mode.changed', 'camera.updated'}, () {
      if (ref.mounted) ref.invalidateSelf();
    });
    final (camera, alerts, hub, modes, snoozes) = await (_client.camera(cameraId), _client.alerts(cameraId), _client.hub(), _client.modes(), _client.snoozes()).wait;
    final snooze = snoozes.where((s) => s.cameraId == cameraId && s.snoozedUntil.isAfter(clock.now())).firstOrNull;
    return CameraAlertsState(
      camera: camera,
      alerts: alerts,
      mode: hub.mode,
      modes: modes,
      snoozedUntil: snooze?.snoozedUntil,
      zone: HubZone.named(hub.timezone),
      role: role,
    );
  }

  Future<void> save(Alerts next) async {
    final before = state.requireValue;
    state = AsyncData(before.copy(alerts: next));
    try {
      final saved = await _client.setAlerts(cameraId, next);
      if (ref.mounted) state = AsyncData(before.copy(alerts: saved));
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> setEnabled(bool on) => save(state.requireValue.alerts.copyWith(enabled: on));
  Future<void> setSensitivity(String s) => save(state.requireValue.alerts.copyWith(sensitivity: s));
  Future<void> setSchedule(Schedule s) => save(state.requireValue.alerts.copyWith(schedule: s));

  /// Personal: silences this camera for this member only. 0 cancels.
  Future<void> snooze(int minutes) async {
    final until = await _client.snooze(cameraId, minutes);
    if (ref.mounted) state = AsyncData(state.requireValue.copy(snoozedUntil: until, clearSnooze: until == null));
  }
}

final cameraAlertsProvider =
    AsyncNotifierProvider.autoDispose.family<CameraAlertsController, CameraAlertsState, (String, String)>(CameraAlertsController.new);

// ---------------------------------------------------------------------------
// Modes

class ModesState {
  const ModesState({required this.modes, required this.cameras, required this.role, required this.mode});
  final Modes modes;
  final List<Camera> cameras;
  final String role;
  final String mode;
  bool get canEdit => _canEdit(role);
  ModesState withModes(Modes m) => ModesState(modes: m, cameras: cameras, role: role, mode: mode);
}

class ModesController extends AsyncNotifier<ModesState> {
  ModesController(this.hubId);
  final String hubId;
  late HubClient _client;

  @override
  Future<ModesState> build() async {
    _client = await ref.watch(hubClientProvider(hubId).future);
    final role = await _role(ref, hubId);
    await _refreshOn(ref, hubId, {'modes.updated', 'camera.updated', 'camera.removed', 'mode.changed'}, () {
      if (ref.mounted) ref.invalidateSelf();
    });
    final (modes, cameras, hub) = await (_client.modes(), _client.cameras(), _client.hub()).wait;
    return ModesState(modes: modes, cameras: cameras, role: role, mode: hub.mode);
  }

  Future<void> setCamera(String mode, String cameraId, bool on) async {
    final before = state.requireValue;
    final list = before.modes.of(mode)!.cameraIds;
    final next = on ? {...list, cameraId}.toList() : list.where((c) => c != cameraId).toList();
    final modes = switch (mode) {
      'home' => before.modes.copyWith(home: ModeList(cameraIds: next)),
      'away' => before.modes.copyWith(away: ModeList(cameraIds: next)),
      _ => before.modes.copyWith(night: ModeList(cameraIds: next)),
    };
    state = AsyncData(before.withModes(modes));
    try {
      await _client.setModeCameras(mode, next);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}

final modesProvider = AsyncNotifierProvider.autoDispose.family<ModesController, ModesState, String>(ModesController.new);

// ---------------------------------------------------------------------------
// Schedule presets

/// Ready-made schedules; anything else is "custom".
enum SchedulePreset { always, night, weekdayDaytime, custom }

const _night = Window(days: allDays, start: '22:00', end: '06:00');
const _weekdays = Window(days: ['mon', 'tue', 'wed', 'thu', 'fri'], start: '09:00', end: '18:00');

Schedule scheduleFor(SchedulePreset p, Schedule current) => switch (p) {
      SchedulePreset.always => const Schedule(enabled: false, windows: []),
      SchedulePreset.night => const Schedule(enabled: true, windows: [_night]),
      SchedulePreset.weekdayDaytime => const Schedule(enabled: true, windows: [_weekdays]),
      SchedulePreset.custom => Schedule(enabled: true, windows: current.enabled && current.windows.isNotEmpty ? current.windows : const [_night]),
    };

SchedulePreset presetOf(Schedule s) {
  if (!s.enabled) return SchedulePreset.always;
  if (s.windows.length == 1 && s.windows.first == _night) return SchedulePreset.night;
  if (s.windows.length == 1 && s.windows.first == _weekdays) return SchedulePreset.weekdayDaytime;
  return SchedulePreset.custom;
}

/// A problem with a time range the person typed, or null.
enum WindowProblem { noDays, sameTimes }

WindowProblem? checkWindow(Window w) {
  if (w.days.isEmpty) return WindowProblem.noDays;
  if (w.start == w.end) return WindowProblem.sameTimes;
  return null;
}
