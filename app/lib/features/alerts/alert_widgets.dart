import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';

/// Runs a save; if it fails, says so in plain words (the controller has already put the
/// screen back to what the hub has).
Future<void> saveOrSay(BuildContext context, Future<void> Function() save) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context);
  try {
    await save();
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l.settingsSaveFailed)));
  }
}

/// "HH:MM" ⇄ TimeOfDay. "24:00" is shown as midnight.
TimeOfDay clockToTime(String s) {
  final p = s.split(':');
  final h = int.tryParse(p.first) ?? 0, m = int.tryParse(p.last) ?? 0;
  return TimeOfDay(hour: h % 24, minute: m);
}

String timeToClock(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String clockText(BuildContext context, String s) => MaterialLocalizations.of(context).formatTimeOfDay(clockToTime(s));

/// Asks for a time, starting from [current] ("HH:MM").
Future<String?> pickClock(BuildContext context, String current) async {
  final t = await showTimePicker(context: context, initialTime: clockToTime(current));
  return t == null ? null : timeToClock(t);
}

String dayName(AppLocalizations l, String d) => switch (d) {
      'mon' => l.dayMon,
      'tue' => l.dayTue,
      'wed' => l.dayWed,
      'thu' => l.dayThu,
      'fri' => l.dayFri,
      'sat' => l.daySat,
      _ => l.daySun,
    };

/// A note shown to members who can look but not change.
class ReadOnlyNote extends StatelessWidget {
  const ReadOnlyNote({super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(children: [
          const Icon(Icons.lock_outline, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(AppLocalizations.of(context).settingsOnlyAdmins)),
        ]),
      );
}
