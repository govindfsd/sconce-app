// Arming and notification rules, docs/api-contract.md section 9.
// The hub decides; the app uses these to explain what will happen (schedule editor,
// "this camera will not alert right now"). Test vectors: contract/fixtures/rules_cases.json.
import '../models/models.dart';
import 'timezone.dart';

const _dayNames = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

/// Weekday names in schedule order (Monday first).
const allDays = _dayNames;

/// Event types that need the camera to be armed.
const securityTypes = {'motion', 'person', 'tamper'};

/// Event types muted during quiet hours.
const quietTypes = {'motion', 'person', 'storage_low', 'camera_battery_low', 'sim_data_high'};

/// Parses "HH:MM" into minutes after midnight; "24:00" is allowed. Returns null if invalid.
int? parseClock(String s) {
  final m = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final h = int.parse(m.group(1)!), min = int.parse(m.group(2)!);
  if (h > 24 || min > 59 || (h == 24 && min != 0)) return null;
  return h * 60 + min;
}

String _dayOf(HubTime t) => _dayNames[t.weekday - 1];
String _dayBefore(HubTime t) => _dayNames[(t.weekday + 5) % 7];

/// Whether hub-local time [t] falls in window [w]. A window whose end is not after its start
/// runs past midnight and belongs to its start day.
bool windowContains(Window w, HubTime t) {
  final start = parseClock(w.start), end = parseClock(w.end);
  if (start == null || end == null) return false;
  final tod = t.minuteOfDay;
  if (end > start) return w.days.contains(_dayOf(t)) && tod >= start && tod < end;
  return (w.days.contains(_dayOf(t)) && tod >= start) || (w.days.contains(_dayBefore(t)) && tod < end);
}

/// Whether security alerts can fire for the camera at [at].
bool armed({
  required String cameraId,
  required Alerts alerts,
  required String mode,
  required Modes modes,
  required DateTime at,
  required HubZone zone,
}) {
  if (!alerts.enabled) return false;
  final list = modes.of(mode);
  if (list == null || !list.cameraIds.contains(cameraId)) return false;
  if (!alerts.schedule.enabled) return true;
  final local = zone.toLocal(at);
  return alerts.schedule.windows.any((w) => windowContains(w, local));
}

/// Whether a member is told about an event of [type] from [cameraId] (null for hub events).
/// Movement the hub recognised alerts when any of its labels is wanted (missing counts as yes).
bool labelsWanted(List<String> labels, Map<String, bool> want) => labels.any((l) => want[l] ?? true);

bool shouldNotify({
  required String type,
  List<String> labels = const [],
  required String? cameraId,
  required bool isArmed,
  required NotificationPrefs prefs,
  required List<Snooze> snoozes,
  required DateTime at,
  required HubZone zone,
}) {
  if (type == 'manual' || prefs.types[type] != true) return false;
  if (labels.isNotEmpty && !labelsWanted(labels, prefs.labels)) return false;
  if (securityTypes.contains(type) && !isArmed) return false;
  if (cameraId != null && snoozes.any((s) => s.cameraId == cameraId && s.snoozedUntil.isAfter(at))) return false;
  if (prefs.quietHours.enabled && quietTypes.contains(type)) {
    final w = Window(days: allDays, start: prefs.quietHours.start, end: prefs.quietHours.end);
    if (windowContains(w, zone.toLocal(at))) return false;
  }
  return true;
}
