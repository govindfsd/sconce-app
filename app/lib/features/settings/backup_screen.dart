// Cloud backup of important clips (Phase 3, contract 5.6 and 7.13). The owner turns it on; any
// member can list the cloud copies and save one to the phone, which opens it with the home key
// (so it works even when the hub is gone).
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/util/units.dart';
import '../../data/crypto/crypto.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../events/event_text.dart' show fullTimeText;
import '../home/home_controller.dart';
import '../live/live_controller.dart' show mediaSaverProvider, tempDirProvider;
import '../notifications/push.dart' show homeKeysProvider;
import 'device_settings_screens.dart' show confirmDialog, say;

final backupSettingsProvider = FutureProvider.autoDispose.family<BackupSettings, String>((ref, hubId) async {
  final c = await ref.watch(hubClientProvider(hubId).future);
  return c.backup();
});

final cloudClipsProvider = FutureProvider.autoDispose.family<List<CloudClip>, String>((ref, hubId) => ref.watch(relayApiProvider).backups(hubId));

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key, required this.hubId});
  final String hubId;

  Future<void> _set(BuildContext context, WidgetRef ref, bool on) async {
    final l = AppLocalizations.of(context);
    if (!on && !await confirmDialog(context, l.backupOffTitle, l.backupOffNote, l.backupOffAction)) return;
    try {
      await (await ref.read(hubClientProvider(hubId).future)).setBackup(enabled: on);
      if (!context.mounted) return; // left the screen; it reloads when opened again
      ref.invalidate(backupSettingsProvider(hubId));
      ref.invalidate(cloudClipsProvider(hubId));
    } catch (e) {
      if (context.mounted) say(context, errorMessage(l, e));
    }
  }

  /// Downloads, opens with the home key on this phone, and saves to the photo library.
  Future<void> _save(BuildContext context, WidgetRef ref, CloudClip c) async {
    final l = AppLocalizations.of(context);
    // Read everything now: the save carries on if the person leaves the screen meanwhile.
    final keys = ref.read(homeKeysProvider), relay = ref.read(relayApiProvider);
    final tempDir = ref.read(tempDirProvider), saver = ref.read(mediaSaverProvider);
    try {
      final List<int>? key;
      try {
        key = await keys.key(hubId, c.keyId);
      } catch (_) {
        if (context.mounted) say(context, l.backupNoKey);
        return;
      }
      if (key == null) {
        if (context.mounted) say(context, l.backupNoKey);
        return;
      }
      final sealed = await relay.downloadBackup(hubId, c.id);
      final clip = await openSealed(key, sealed, '$hubId|${c.eventId}|clip');
      final dir = await tempDir();
      final f = File('${dir.path}/sconce-${c.eventId}.mp4');
      try {
        await f.writeAsBytes(clip);
        await saver.saveVideo(f.path);
      } finally {
        // The opened clip must not stay on the phone outside the photo library.
        if (await f.exists()) await f.delete();
      }
      if (context.mounted) say(context, l.backupSaved);
    } catch (e) {
      if (context.mounted) say(context, errorMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(backupSettingsProvider(hubId));
    final clips = ref.watch(cloudClipsProvider(hubId));
    final owner = ref.watch(homeProvider(hubId)).value?.role == 'owner';
    final s = settings.value;
    return Scaffold(
      appBar: AppBar(title: Text(l.backupTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
        Text(l.backupIntro, style: t.bodyLarge),
        const SizedBox(height: 8),
        if (s != null) ...[
          SwitchListTile(
            key: const Key('backup-enabled'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.backupEnabled),
            subtitle: Text(l.backupUsage(s.clips, dataSize(s.usedBytes), dataSize(s.limitBytes))),
            value: s.enabled,
            onChanged: owner ? (v) => _set(context, ref, v) : null,
          ),
          if (!owner) Text(l.backupOwnerOnly, style: t.bodyMedium),
          if (s.full) Text(l.backupFull, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
          if (s.enabled) Text(l.backupOffNote, style: t.bodySmall),
        ] else if (settings.hasError)
          // The hub may be gone: the cloud copies below still work.
          Text(errorMessage(l, settings.error!), style: t.bodyMedium),
        const Divider(height: 32),
        Text(l.backupInCloud, style: t.titleMedium),
        switch (clips) {
          AsyncData(:final value) when value.isEmpty => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.backupUsage(0, dataSize(0), dataSize(s?.limitBytes ?? 1073741824)))),
          AsyncData(:final value) => Column(children: [
              for (final c in value)
                ListTile(
                  key: Key('cloud-${c.id}'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.cloud_done_outlined),
                  title: Text(fullTimeText(context, c.startedAt)),
                  subtitle: Text(dataSize(c.sizeBytes)),
                  trailing: TextButton(key: Key('save-${c.id}'), onPressed: () => _save(context, ref, c), child: Text(l.backupSave)),
                ),
            ]),
          AsyncError(:final error) => Text(errorMessage(l, error)),
          _ => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
        },
      ]),
    );
  }
}
