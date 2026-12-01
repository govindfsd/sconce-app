import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../data/rules/rules.dart' show allDays;
import '../../l10n/gen/app_localizations.dart';
import '../events/event_text.dart' show timeText;
import '../home/home_screen.dart' show modeName;
import 'alert_widgets.dart';
import 'alerts_controller.dart';

String scheduleSummary(BuildContext context, AppLocalizations l, Schedule s) => switch (presetOf(s)) {
      SchedulePreset.always => l.schedAlways,
      SchedulePreset.night => l.schedNight,
      SchedulePreset.weekdayDaytime => l.schedWeekdays,
      SchedulePreset.custom => s.windows.length == 1
          ? '${s.windows.first.days.map((d) => dayName(l, d)).join(', ')} · ${clockText(context, s.windows.first.start)}–${clockText(context, s.windows.first.end)}'
          : l.schedSummaryCustom(s.windows.length),
    };

class CameraAlertsScreen extends ConsumerWidget {
  const CameraAlertsScreen({super.key, required this.hubId, required this.cameraId});
  final String hubId, cameraId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = cameraAlertsProvider((hubId, cameraId));
    final s = ref.watch(p);
    return Scaffold(
      appBar: AppBar(title: Text(s.value == null ? l.settingsCameras : l.camAlertsTitle(s.value!.camera.name))),
      body: switch (s) {
        AsyncData(:final value) => _Body(state: value, controller: ref.read(p.notifier), hubId: hubId),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(p)),
        _ => const LoadingView(),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.controller, required this.hubId});
  final CameraAlertsState state;
  final CameraAlertsController controller;
  final String hubId;

  String _statusText(BuildContext context, AppLocalizations l, AlertStatus st) => switch (st) {
        AlertsOn() => l.statusOn,
        CameraOffline() => l.statusOffline,
        CameraPrivate() => l.statusPrivate,
        AlertsSwitchedOff() => l.statusSwitchedOff,
        NotInMode(:final mode) => l.statusNotInMode(modeName(l, mode)),
        OutsideSchedule() => l.statusOutsideSchedule,
        SnoozedUntil(:final until) => l.statusSnoozed(timeText(context, until)),
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = state.alerts;
    final edit = state.canEdit;
    final st = state.status(clock.now());
    final on = st is AlertsOn;
    final snoozeOptions = <(int, String)>[(0, l.camSnoozeOff), (30, l.camSnooze30), (60, l.camSnooze60), (120, l.camSnooze120), (480, l.camSnooze480)];
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Card(
          child: ListTile(
            key: const Key('alert-status'),
            leading: Icon(on ? Icons.notifications_active_outlined : Icons.notifications_off_outlined, color: on ? context.status.armed : context.status.offline),
            title: Text(_statusText(context, l, st)),
          ),
        ),
      ),
      if (!edit) const ReadOnlyNote(),
      SwitchListTile(
        key: const Key('alerts-enabled'),
        title: Text(l.camAlertsSwitch),
        value: a.enabled,
        onChanged: edit ? (v) => saveOrSay(context, () => controller.setEnabled(v)) : null,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(l.camAlertsSensitivity, style: Theme.of(context).textTheme.titleMedium),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SegmentedButton<String>(
          key: const Key('sensitivity'),
          segments: [
            ButtonSegment(value: 'low', label: Text(l.camSensLow)),
            ButtonSegment(value: 'medium', label: Text(l.camSensMedium)),
            ButtonSegment(value: 'high', label: Text(l.camSensHigh)),
          ],
          selected: {a.sensitivity},
          showSelectedIcon: false,
          onSelectionChanged: edit && a.enabled ? (v) => saveOrSay(context, () => controller.setSensitivity(v.first)) : null,
        ),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 8), child: Text(l.camAlertsSensitivityHint, style: Theme.of(context).textTheme.bodyMedium)),
      ListTile(
        key: const Key('schedule'),
        title: Text(l.camAlertsWhen),
        subtitle: Text(scheduleSummary(context, l, a.schedule)),
        trailing: edit ? const Icon(Icons.chevron_right) : null,
        enabled: a.enabled,
        onTap: edit ? () => context.push('/settings/camera/$hubId/${state.camera.id}/schedule') : null,
      ),
      ListTile(
        key: const Key('zones'),
        title: Text(l.zonesTitle),
        subtitle: Text(a.zones.isEmpty ? l.zonesTileNone : l.zonesTileCount(a.zones.length)),
        trailing: edit ? const Icon(Icons.chevron_right) : null,
        enabled: a.enabled,
        onTap: edit ? () => context.push('/settings/camera/$hubId/${state.camera.id}/zones') : null,
      ),
      const Divider(height: 24),
      ListTile(
        key: const Key('snooze'),
        title: Text(l.camAlertsSnooze),
        subtitle: Text(state.snoozedUntil != null && state.snoozedUntil!.isAfter(clock.now())
            ? l.camSnoozedUntil(timeText(context, state.snoozedUntil!))
            : l.camAlertsSnoozeHint),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final v = await showModalBottomSheet<int>(
            context: context,
            showDragHandle: true,
            builder: (c) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final o in snoozeOptions) ListTile(key: Key('snooze-${o.$1}'), title: Text(o.$2), onTap: () => Navigator.pop(c, o.$1)),
              ]),
            ),
          );
          if (v != null && context.mounted) await saveOrSay(context, () => controller.snooze(v));
        },
      ),
    ]);
  }
}

/// Presets, or a list of time ranges with days.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key, required this.hubId, required this.cameraId});
  final String hubId, cameraId;
  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  Schedule? _draft;
  bool _saving = false;

  Future<void> _save() async {
    final d = _draft!;
    setState(() => _saving = true);
    final p = cameraAlertsProvider((widget.hubId, widget.cameraId));
    var ok = false;
    await saveOrSay(context, () async {
      await ref.read(p.notifier).setSchedule(d);
      ok = true;
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(cameraAlertsProvider((widget.hubId, widget.cameraId)));
    final current = s.value?.alerts.schedule;
    if (current == null) return Scaffold(appBar: AppBar(title: Text(l.schedTitle)), body: const LoadingView());
    final d = _draft ??= current;
    final preset = presetOf(d);
    final problems = d.enabled ? d.windows.map(checkWindow).toList() : const <WindowProblem?>[];
    final valid = problems.every((p) => p == null) && (!d.enabled || d.windows.isNotEmpty);
    final presets = <(SchedulePreset, String)>[
      (SchedulePreset.always, l.schedAlways),
      (SchedulePreset.night, l.schedNight),
      (SchedulePreset.weekdayDaytime, l.schedWeekdays),
      (SchedulePreset.custom, l.schedCustom),
    ];
    // A custom schedule that happens to equal a preset is still being edited as custom.
    final shown = _custom ? SchedulePreset.custom : preset;

    return Scaffold(
      appBar: AppBar(title: Text(l.schedTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(key: const Key('schedule-save'), onPressed: valid && !_saving ? _save : null, child: Text(l.commonSave)),
        ),
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(l.schedIntro, style: Theme.of(context).textTheme.bodyLarge)),
        RadioGroup<SchedulePreset>(
          groupValue: shown,
          onChanged: (p) => setState(() {
            _custom = p == SchedulePreset.custom;
            _draft = scheduleFor(p!, d);
          }),
          child: Column(children: [
            for (final p in presets) RadioListTile<SchedulePreset>(key: Key('preset-${p.$1.name}'), value: p.$1, title: Text(p.$2)),
          ]),
        ),
        if (shown == SchedulePreset.custom) ...[
          for (var i = 0; i < d.windows.length; i++)
            _WindowCard(
              key: Key('window-$i'),
              window: d.windows[i],
              problem: problems.length > i ? problems[i] : null,
              canRemove: d.windows.length > 1,
              onChanged: (w) => setState(() => _draft = d.copyWith(windows: [...d.windows]..[i] = w)),
              onRemove: () => setState(() => _draft = d.copyWith(windows: [...d.windows]..removeAt(i))),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              key: const Key('add-range'),
              onPressed: d.windows.length >= 14 ? null : () => setState(() => _draft = d.copyWith(windows: [...d.windows, const Window(days: allDays, start: '22:00', end: '06:00')])),
              icon: const Icon(Icons.add),
              label: Text(l.schedAddRange),
            ),
          ),
        ],
      ]),
    );
  }

  bool _custom = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(cameraAlertsProvider((widget.hubId, widget.cameraId))).value?.alerts.schedule;
    _custom = s != null && presetOf(s) == SchedulePreset.custom;
  }
}

class _WindowCard extends StatelessWidget {
  const _WindowCard({super.key, required this.window, required this.problem, required this.canRemove, required this.onChanged, required this.onRemove});
  final Window window;
  final WindowProblem? problem;
  final bool canRemove;
  final ValueChanged<Window> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final overnight = window.end.compareTo(window.start) <= 0 && window.start != window.end;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final d in allDays)
                FilterChip(
                  key: Key('day-$d'),
                  label: Text(dayName(l, d)),
                  selected: window.days.contains(d),
                  showCheckmark: false,
                  onSelected: (on) => onChanged(window.copyWith(days: allDays.where((x) => x == d ? on : window.days.contains(x)).toList())),
                ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: _TimeField(
                  key: const Key('range-from'),
                  label: l.schedFrom,
                  value: window.start,
                  onChanged: (v) => onChanged(window.copyWith(start: v)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimeField(
                  key: const Key('range-to'),
                  label: l.schedTo,
                  value: window.end,
                  onChanged: (v) => onChanged(window.copyWith(end: v)),
                ),
              ),
            ]),
            if (overnight) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.schedOvernight, style: Theme.of(context).textTheme.bodyMedium)),
            if (problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(problem == WindowProblem.noDays ? l.schedNoDays : l.schedSameTimes, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            if (canRemove) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: onRemove, child: Text(l.schedRemove))),
          ]),
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({super.key, required this.label, required this.value, required this.onChanged});
  final String label, value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56), alignment: Alignment.centerLeft),
        onPressed: () async {
          final v = await pickClock(context, value);
          if (v != null) onChanged(v);
        },
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          Text(clockText(context, value), style: Theme.of(context).textTheme.titleMedium),
        ]),
      );
}
