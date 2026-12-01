// SIM data meter (contract 7.9): this month's use against the data pack, by day and by use;
// owner and admins set the pack size, when to warn, and the renewal day.
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/util/messages.dart';
import '../../core/util/units.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';
import 'device_settings_screens.dart' show say;

final simUsageProvider = FutureProvider.autoDispose.family<SimUsage, String>((ref, hubId) async {
  final c = await ref.watch(hubClientProvider(hubId).future);
  return c.simUsage();
});

const simLimits = [null, 1000000000, 2000000000, 3000000000, 5000000000, 10000000000];

class SimUsageScreen extends ConsumerWidget {
  const SimUsageScreen({super.key, required this.hubId});
  final String hubId;

  Future<void> _save(BuildContext context, WidgetRef ref, SimUsage u, {int? limit, bool clearLimit = false, int? warn, int? day}) async {
    final l = AppLocalizations.of(context);
    final app = ref.app; // refresh even if this screen closes meanwhile
    try {
      final c = await ref.read(hubClientProvider(hubId).future);
      await c.setSimSettings(limitBytes: clearLimit ? null : (limit ?? u.limitBytes), warnPercent: warn ?? u.warnPercent, resetDay: day ?? u.resetDay);
      app.invalidate(simUsageProvider(hubId));
      if (context.mounted) say(context, l.simSaved);
    } catch (e) {
      if (context.mounted) say(context, errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final st = ref.watch(simUsageProvider(hubId));
    final admin = ref.watch(homeProvider(hubId)).value?.canChangeMode ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l.simTitle)),
      body: switch (st) {
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(simUsageProvider(hubId))),
        AsyncData(:final value) => _body(context, ref, l, value, admin),
        _ => const LoadingView(),
      },
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, AppLocalizations l, SimUsage u, bool admin) {
    final t = Theme.of(context).textTheme;
    final limit = u.limitBytes;
    final frac = limit == null || limit == 0 ? null : (u.usedBytes / limit).clamp(0.0, 1.0);
    final warnFrac = u.warnPercent / 100;
    final color = frac == null ? Theme.of(context).colorScheme.primary : (frac >= 1 ? Theme.of(context).colorScheme.error : (frac >= warnFrac ? context.status.warning : context.status.armed));
    final fmt = DateFormat.MMMd(l.localeName);
    String day(String iso) => fmt.format(DateTime.parse(iso));
    final maxDay = u.daily.fold<int>(1, (m, d) => max(m, d.bytes));
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      Text(l.simIntro, style: t.bodyMedium),
      const SizedBox(height: 16),
      Text(limit == null ? l.simUsedNoLimit(dataSize(u.usedBytes)) : l.simUsedOf(dataSize(u.usedBytes), dataSize(limit)), key: const Key('sim-used'), style: t.headlineSmall),
      const SizedBox(height: 8),
      if (frac != null)
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: frac, minHeight: 14, color: color, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest),
        )
      else
        Text(l.simNoLimitHint, style: t.bodyMedium),
      const SizedBox(height: 6),
      Text(l.simPeriod(day(u.periodStart), day(u.periodEnd)), style: t.bodySmall),
      const SizedBox(height: 24),
      Text(l.simDaily, style: t.titleMedium),
      const SizedBox(height: 8),
      SizedBox(
        height: 96,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final d in u.daily)
            Expanded(
              child: Semantics(
                label: '${day(d.date)}: ${dataSize(d.bytes)}',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Container(height: max(2, 96 * d.bytes / maxDay), decoration: BoxDecoration(color: color.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(2))),
                ),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 24),
      Text(l.simByUse, style: t.titleMedium),
      for (final e in [('live', l.simUseLive, Icons.videocam_outlined), ('alerts', l.simUseAlerts, Icons.notifications_outlined), ('control', l.simUseControl, Icons.cloud_outlined), ('other', l.simUseOther, Icons.more_horiz)])
        if ((u.byUse[e.$1] ?? 0) > 0)
          ListTile(contentPadding: EdgeInsets.zero, leading: Icon(e.$3), title: Text(e.$2), trailing: Text(dataSize(u.byUse[e.$1]!))),
      const SizedBox(height: 16),
      Text(l.simSettings, style: t.titleMedium),
      if (!admin)
        Padding(padding: const EdgeInsets.only(top: 8), child: Text(l.simAdminOnly, style: t.bodyMedium))
      else ...[
        const SizedBox(height: 8),
        Text(l.simLimit),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final v in simLimits)
            ChoiceChip(
              key: Key('sim-limit-${v ?? 0}'),
              label: Text(v == null ? l.simNoLimit : dataSize(v)),
              selected: u.limitBytes == v,
              onSelected: (_) => _save(context, ref, u, limit: v, clearLimit: v == null),
            ),
        ]),
        const SizedBox(height: 16),
        Text(l.simWarnAt(u.warnPercent)),
        Slider(
          key: const Key('sim-warn'),
          value: u.warnPercent.toDouble(),
          min: 50,
          max: 95,
          divisions: 9,
          label: '${u.warnPercent}%',
          onChanged: limit == null ? null : (_) {},
          onChangeEnd: limit == null ? null : (v) => _save(context, ref, u, warn: v.round()),
        ),
        ListTile(
          key: const Key('sim-reset-day'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.simResetDay(u.resetDay)),
          trailing: const Icon(Icons.edit_calendar_outlined),
          onTap: () async {
            final d = await showDialog<int>(
              context: context,
              builder: (c) => SimpleDialog(
                title: Text(l.simResetDay(u.resetDay)),
                children: [
                  SizedBox(
                    width: 280,
                    height: 320,
                    child: GridView.count(crossAxisCount: 7, children: [
                      for (var i = 1; i <= 28; i++) TextButton(key: Key('day-$i'), onPressed: () => Navigator.pop(c, i), child: Text('$i')),
                    ]),
                  ),
                ],
              ),
            );
            if (d != null && context.mounted) await _save(context, ref, u, day: d);
          },
        ),
      ],
    ]);
  }
}
