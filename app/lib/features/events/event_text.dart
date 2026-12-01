import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';

String labelText(AppLocalizations l, String label) => switch (label) {
      'person' => l.labelPerson,
      'vehicle' => l.labelVehicle,
      'animal' => l.labelAnimal,
      _ => label,
    };

/// What happened, using what the hub recognised when it could ("Vehicle" rather than "Movement").
String eventWhat(AppLocalizations l, String type, List<String> labels) {
  final known = labels.where((x) => const {'person', 'vehicle', 'animal'}.contains(x)).toList();
  if (type == 'motion' && known.isNotEmpty) return known.map((x) => labelText(l, x)).join(', ');
  return eventTypeText(l, type);
}

String eventTypeText(AppLocalizations l, String type) => switch (type) {
      'motion' => l.evMotion,
      'person' => l.evPerson,
      'tamper' => l.evTamper,
      'manual' => l.evManual,
      'camera_offline' => l.evCameraOffline,
      'camera_battery_low' => l.evCameraBatteryLow,
      'hub_on_battery' => l.evHubOnBattery,
      'hub_internet_lost' => l.evHubInternetLost,
      'storage_low' => l.evStorageLow,
      'sim_data_high' => l.evSimData,
      'everyone_left' => l.evEveryoneLeft,
      'auto_mode' => l.evAutoMode,
      _ => l.evUnknown,
    };

IconData eventIcon(String type) => switch (type) {
      'motion' => Icons.directions_walk,
      'person' => Icons.person_outline,
      'tamper' => Icons.back_hand_outlined,
      'manual' => Icons.fiber_manual_record_outlined,
      'camera_offline' => Icons.videocam_off_outlined,
      'camera_battery_low' => Icons.battery_alert_outlined,
      'hub_on_battery' => Icons.power_off_outlined,
      'hub_internet_lost' => Icons.signal_wifi_off,
      'storage_low' => Icons.sd_card_alert_outlined,
      'sim_data_high' => Icons.data_usage,
      'everyone_left' || 'auto_mode' => Icons.location_on_outlined,
      _ => Icons.notifications_none,
    };

/// "Front door", "Hub", or "Removed camera".
String eventSource(AppLocalizations l, HubEvent e, Map<String, String> cameras) {
  if (e.cameraId == null) return l.evHub;
  if (e.cameraRemoved) return cameras[e.cameraId] ?? l.evRemovedCamera;
  return cameras[e.cameraId] ?? l.evRemovedCamera;
}

String timeText(BuildContext context, DateTime t) => DateFormat.jm(Localizations.localeOf(context).toString()).format(t.toLocal());

/// "Today", "Yesterday", or "Mon 30 Nov".
String dayText(BuildContext context, AppLocalizations l, DateTime t, DateTime now) {
  final d = DateTime(t.toLocal().year, t.toLocal().month, t.toLocal().day);
  final today = DateTime(now.year, now.month, now.day);
  if (d == today) return l.eventsToday;
  if (d == today.subtract(const Duration(days: 1))) return l.eventsYesterday;
  return DateFormat('EEE d MMM', Localizations.localeOf(context).toString()).format(d);
}

String fullTimeText(BuildContext context, DateTime t) =>
    DateFormat('EEE d MMM y, ', Localizations.localeOf(context).toString()).add_jm().format(t.toLocal());
