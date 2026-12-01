// The activity log (contract 7.8): who watched live, who changed what, new phones. Owner and
// admins only. The hub names people by ID; names come from the home's member list.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../events/event_text.dart' show dayText, timeText;
import '../home/home_controller.dart';
import '../home/home_screen.dart' show modeName;

class ActivityState {
  const ActivityState({required this.items, required this.nextBefore, required this.names, this.loadingMore = false, this.moreError});
  final List<ActivityEntry> items;
  final String? nextBefore;
  final Map<String, String> names; // uid → name
  final bool loadingMore;
  final Object? moreError;
}

class ActivityController extends AsyncNotifier<ActivityState> {
  ActivityController(this.hubId);
  final String hubId;

  @override
  Future<ActivityState> build() async {
    final c = await ref.watch(hubClientProvider(hubId).future);
    final page = await c.activity();
    final names = <String, String>{};
    try {
      for (final m in await ref.read(relayApiProvider).members(hubId)) {
        names[m.uid] = m.displayName.isNotEmpty ? m.displayName : m.email;
      }
    } catch (_) {
      // Without names the log still reads ("Someone").
    }
    return ActivityState(items: page.items, nextBefore: page.nextBefore, names: names);
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || s.nextBefore == null || s.loadingMore) return;
    state = AsyncData(ActivityState(items: s.items, nextBefore: s.nextBefore, names: s.names, loadingMore: true));
    try {
      final c = await ref.read(hubClientProvider(hubId).future);
      final page = await c.activity(before: s.nextBefore);
      if (!ref.mounted) return;
      state = AsyncData(ActivityState(items: [...s.items, ...page.items], nextBefore: page.nextBefore, names: s.names));
    } catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(ActivityState(items: s.items, nextBefore: s.nextBefore, names: s.names, moreError: e));
    }
  }
}

final activityProvider = AsyncNotifierProvider.autoDispose.family<ActivityController, ActivityState, String>(ActivityController.new);

/// One plain sentence per entry.
String activityText(AppLocalizations l, ActivityEntry a, {required String who, required String camera}) {
  final d = a.detail;
  return switch (a.kind) {
    'live_viewed' => d['remote'] == 'true' ? l.actLiveRemote(who, camera) : l.actLive(who, camera),
    'talked' => l.actTalked(who, camera),
    'siren' => l.actSiren(who, camera),
    'message_played' => l.actMessagePlayed(who, d['name'] ?? '', camera),
    'privacy_on' => l.actPrivacyOn(who, camera),
    'privacy_off' => l.actPrivacyOff(who, camera),
    'camera_renamed' => l.actCameraRenamed(who, d['name'] ?? camera),
    'alerts_changed' => l.actAlertsChanged(who, camera),
    'zones_changed' => l.actZonesChanged(who, camera),
    'mode_changed' => l.actModeChanged(who, modeName(l, d['mode'] ?? '')),
    'modes_changed' => l.actModesChanged(who, modeName(l, d['mode'] ?? '')),
    'hub_renamed' => l.actHubRenamed(who, d['name'] ?? ''),
    'message_added' => l.actMessageAdded(who, d['name'] ?? ''),
    'message_removed' => l.actMessageRemoved(who, d['name'] ?? ''),
    'member_joined' => l.actMemberJoined(who),
    'member_role' => l.actMemberRole(who, d['role'] == 'admin' ? l.roleAdmin : l.roleViewer),
    'member_left' => l.actMemberLeft(who),
    'new_phone' => l.actNewPhone(who),
    _ => l.actOther(who),
  };
}

IconData activityIcon(String kind) => switch (kind) {
      'live_viewed' => Icons.videocam_outlined,
      'talked' => Icons.mic_none,
      'siren' => Icons.campaign_outlined,
      'message_played' || 'message_added' || 'message_removed' => Icons.record_voice_over_outlined,
      'privacy_on' => Icons.videocam_off_outlined,
      'privacy_off' => Icons.videocam_outlined,
      'mode_changed' || 'modes_changed' => Icons.shield_outlined,
      'member_joined' || 'member_role' || 'member_left' => Icons.people_outline,
      'new_phone' => Icons.phone_android,
      _ => Icons.tune,
    };

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = activityProvider(hubId);
    final st = ref.watch(p);
    final cameras = {for (final c in ref.watch(homeProvider(hubId)).value?.cameras ?? const <Camera>[]) c.id: c.name};
    return Scaffold(
      appBar: AppBar(title: Text(l.activityTitle)),
      body: switch (st) {
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(p)),
        AsyncData(:final value) when value.items.isEmpty => EmptyView(icon: Icons.history, title: l.activityEmpty, body: l.activityIntro),
        AsyncData(:final value) => RefreshIndicator(
            onRefresh: () => ref.refresh(p.future),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: value.items.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) return Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 4), child: Text(l.activityIntro, style: Theme.of(context).textTheme.bodyMedium));
                if (i == value.items.length + 1) {
                  if (value.nextBefore == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      if (value.moreError != null) Text(errorMessage(l, value.moreError!)),
                      OutlinedButton(
                        key: const Key('activity-more'),
                        onPressed: value.loadingMore ? null : () => ref.read(p.notifier).loadMore(),
                        child: Text(l.activityOlder),
                      ),
                    ]),
                  );
                }
                final a = value.items[i - 1];
                final prev = i > 1 ? value.items[i - 2] : null;
                final now = DateTime.now();
                final day = dayText(context, l, a.at, now);
                final newDay = prev == null || dayText(context, l, prev.at, now) != day;
                final who = value.names[a.uid] ?? l.activitySomeone;
                final camera = a.cameraId == null ? '' : (cameras[a.cameraId] ?? l.activityRemovedCamera);
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (newDay) Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text(day, style: Theme.of(context).textTheme.titleSmall)),
                  ListTile(
                    key: Key('activity-${a.id}'),
                    leading: Icon(activityIcon(a.kind)),
                    title: Text(activityText(l, a, who: who, camera: camera)),
                    trailing: Text(timeText(context, a.at)),
                  ),
                ]);
              },
            ),
          ),
        _ => const LoadingView(),
      },
    );
  }
}
