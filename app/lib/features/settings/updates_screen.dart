// Firmware updates for the hub and cameras (contract 7.10): what is available, then progress
// with a plain "do not unplug" warning until it is done.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_controller.dart';
import 'device_settings_screens.dart' show say;

class UpdatesController extends AsyncNotifier<Updates> {
  UpdatesController(this.hubId);
  final String hubId;
  Timer? _poll;

  @override
  Future<Updates> build() async {
    ref.onDispose(() => _poll?.cancel());
    final c = await ref.watch(hubClientProvider(hubId).future);
    // Progress arrives on the real-time channel; while running we also ask every few seconds,
    // because the hub drops off for a minute when it restarts.
    unawaited(ref.watch(hubRealtimeProvider(hubId).future).then((rt) {
      final sub = rt.messages.where((m) => m.type == 'update.progress').listen((m) {
        final u = m.data['updates'];
        if (ref.mounted && u is Map<String, dynamic>) _set(Updates.fromJson(u)); // contract 7.7: {updates}
      });
      ref.onDispose(sub.cancel);
    }).catchError((Object _) {}));
    final u = await c.updates();
    _schedule(u);
    return u;
  }

  void _set(Updates u) {
    state = AsyncData(u);
    _schedule(u);
  }

  void _schedule(Updates u) {
    _poll?.cancel();
    if (!u.running) return;
    _poll = Timer(const Duration(seconds: 3), () async {
      try {
        final c = await ref.read(hubClientProvider(hubId).future);
        if (ref.mounted) _set(await c.updates());
      } catch (_) {
        if (ref.mounted) _schedule(u); // the hub is restarting: keep asking
      }
    });
  }

  Future<void> install() async {
    final c = await ref.read(hubClientProvider(hubId).future);
    final u = await c.installUpdates();
    if (ref.mounted) _set(u);
  }
}

final updatesProvider = AsyncNotifierProvider.autoDispose.family<UpdatesController, Updates, String>(UpdatesController.new);

class UpdatesScreen extends ConsumerWidget {
  const UpdatesScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final st = ref.watch(updatesProvider(hubId));
    final admin = ref.watch(homeProvider(hubId)).value?.canChangeMode ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l.updTitle)),
      body: switch (st) {
        AsyncError(:final error) when !st.hasValue => ErrorView(error: error, onRetry: () => ref.invalidate(updatesProvider(hubId))),
        _ when st.hasValue => _body(context, ref, l, st.value!, admin),
        _ => const LoadingView(),
      },
    );
  }

  String _name(AppLocalizations l, Updates u, String? target) =>
      target == 'hub' ? l.updHub : (u.targets.where((t) => t.target == target).firstOrNull?.name ?? '');

  Widget _body(BuildContext context, WidgetRef ref, AppLocalizations l, Updates u, bool admin) {
    final t = Theme.of(context).textTheme;
    if (u.running) {
      final stage = switch (u.state) {
        'downloading' => l.updDownloading(u.percent),
        'installing' => l.updInstalling,
        _ => l.updRestarting,
      };
      return ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: ListTile(
            key: const Key('do-not-unplug'),
            leading: Icon(Icons.power_off_outlined, color: Theme.of(context).colorScheme.onErrorContainer),
            title: Text(l.updDoNotUnplug, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 24),
        Text(l.updUpdating(_name(l, u, u.current), u.done + 1, u.queue.isEmpty ? 1 : u.queue.length), style: t.titleLarge),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: u.state == 'downloading' ? u.percent / 100 : null, minHeight: 10),
        const SizedBox(height: 8),
        Text(stage, key: const Key('update-stage'), style: t.bodyLarge),
      ]);
    }
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      if (u.state == 'done')
        ListTile(leading: Icon(Icons.check_circle, color: context.status.armed), title: Text(l.updDone))
      else if (u.state == 'failed')
        ListTile(leading: Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error), title: Text(l.updFailed(u.error ?? '')))
      else if (!u.anyAvailable)
        ListTile(leading: Icon(Icons.check_circle_outline, color: context.status.armed), title: Text(l.updAllCurrent)),
      for (final x in u.targets)
        ListTile(
          key: Key('target-${x.target}'),
          leading: Icon(x.target == 'hub' ? Icons.router_outlined : Icons.videocam_outlined),
          title: Text(_name(l, u, x.target)),
          subtitle: Text(x.available == null ? l.updVersion(x.current) : '${l.updNew(x.current, x.available!.version)}\n${x.available!.notes}'),
          isThreeLine: x.available != null,
        ),
      const SizedBox(height: 16),
      if (u.anyAvailable)
        if (admin)
          FilledButton(
            key: const Key('update-now'),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: Text(l.updConfirmTitle),
                  content: Text(l.updConfirmBody),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.commonCancel)),
                    TextButton(key: const Key('update-confirm'), onPressed: () => Navigator.pop(d, true), child: Text(l.updNow)),
                  ],
                ),
              );
              if (ok != true) return;
              try {
                await ref.read(updatesProvider(hubId).notifier).install();
              } catch (e) {
                if (context.mounted) say(context, errorMessage(l, e));
              }
            },
            child: Text(l.updNow),
          )
        else
          Text(l.updAdminOnly, style: t.bodyMedium),
    ]);
  }
}
