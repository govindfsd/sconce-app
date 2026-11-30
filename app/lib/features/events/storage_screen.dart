import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import 'events_controller.dart';

/// Says honestly how many days fit and when old clips go (brief: Events).
class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(storageProvider(hubId));
    return Scaffold(
      appBar: AppBar(title: Text(l.storageTitle)),
      body: switch (s) {
        AsyncData(:final value) => StorageView(storage: value),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(storageProvider(hubId))),
        _ => const LoadingView(),
      },
    );
  }
}

class StorageView extends StatelessWidget {
  const StorageView({super.key, required this.storage});
  final Storage storage;

  static String gb(int bytes) => (bytes / 1e9).toStringAsFixed(bytes < 10e9 ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = storage;
    final days = s.retention.estimatedDays;
    final failing = s.cardHealth == 'failing';
    final used = s.totalBytes == 0 ? 0.0 : s.usedBytes / s.totalBytes;
    final oldest = s.retention.oldestClipAt;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(days == null ? l.storageDaysUnknown : l.storageDays(days), style: t.headlineSmall),
      const SizedBox(height: 8),
      Text(l.storagePolicy(s.policy.cleanupAtPercent, s.policy.cleanupToPercent), style: t.bodyLarge),
      const SizedBox(height: 16),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(value: used.clamp(0, 1), minHeight: 10, semanticsLabel: l.storageUsed),
      ),
      const SizedBox(height: 16),
      Card(
        child: Column(children: [
          ListTile(title: Text(l.storageUsed), trailing: Text(l.storageUsedValue(gb(s.usedBytes), gb(s.totalBytes)))),
          if (oldest != null)
            ListTile(title: Text(l.storageOldest), trailing: Text(DateFormat('d MMM', Localizations.localeOf(context).toString()).format(oldest.toLocal()))),
          ListTile(title: Text(l.storageImportant), trailing: Text(l.storageUsedValue(gb(s.importantBytes), gb(s.importantLimitBytes)))),
          ListTile(
            title: Text(l.storageHealth),
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(failing ? l.storageHealthFailing : l.storageHealthGood,
                  textAlign: TextAlign.end, style: TextStyle(color: failing ? Theme.of(context).colorScheme.error : context.status.armed)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.home_outlined),
        const SizedBox(width: 12),
        Expanded(child: Text(l.storageWhere, style: t.bodyLarge)),
      ]),
    ]);
  }
}
