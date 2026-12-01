import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../l10n/gen/app_localizations.dart';
import '../events/event_text.dart';
import 'push.dart';

/// The newest alert, shown at the top of the app while it is open. With Firebase, the same
/// notices also arrive as system notifications when the app is closed.
class NoticeBanner extends ConsumerWidget {
  const NoticeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesProvider);
    if (notices.isEmpty) return const SizedBox.shrink();
    final n = notices.first;
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: _NoticeCard(key: ObjectKey(n), notice: n),
        ),
      ),
    );
  }
}

class _NoticeCard extends ConsumerStatefulWidget {
  const _NoticeCard({super.key, required this.notice});
  final Notice notice;
  @override
  ConsumerState<_NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends ConsumerState<_NoticeCard> {
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _hide = Timer(const Duration(seconds: 20), _dismiss);
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _dismiss() {
    if (mounted) ref.read(noticesProvider.notifier).dismiss(widget.notice);
  }

  void _go(String location) {
    _dismiss();
    openFromOutside(ref.read(routerProvider), location);
  }

  Future<void> _away(EventNotice n) async {
    _dismiss();
    try {
      final c = await ref.read(hubClientProvider(n.hubId).future);
      await c.setMode('away');
    } catch (_) {}
  }

  Future<void> _snooze(EventNotice n) async {
    _dismiss();
    try {
      final c = await ref.read(hubClientProvider(n.hubId).future);
      await c.snooze(n.cameraId!, 30);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final n = widget.notice;
    final (Widget leading, String title, String body, VoidCallback? onTap, List<Widget> actions) = switch (n) {
      EventNotice() => (
          n.thumbnail == null
              ? Icon(eventIcon(n.type), size: 32)
              : ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(n.thumbnail!, width: 88, height: 50, fit: BoxFit.cover)),
          l.noticeTitle(n.cameraName ?? l.evHub, eventWhat(l, n.type, n.labels)),
          l.noticeAt(timeText(context, n.startedAt)),
          () => _go('/event/${n.hubId}/${n.eventId}'),
          [
            if (n.type == 'everyone_left' && (ref.watch(myHubsProvider).value?.where((h) => h.hubId == n.hubId).firstOrNull?.role ?? 'viewer') != 'viewer')
              TextButton(key: const Key('notice-away'), onPressed: () => _away(n), child: Text(l.noticeSwitchAway)),
            if (n.cameraId != null) TextButton(key: const Key('notice-live'), onPressed: () => _go('/live/${n.hubId}/${n.cameraId}'), child: Text(l.noticeViewLive)),
            if (n.cameraId != null) TextButton(key: const Key('notice-snooze'), onPressed: () => _snooze(n), child: Text(l.noticeSnooze)),
          ],
        ),
      HubOnlineNotice(:final online) => (
          Icon(online ? Icons.cloud_done_outlined : Icons.cloud_off_outlined, size: 32),
          online ? l.noticeHubOnline : l.noticeHubOffline,
          online ? '' : l.noticeHubOfflineBody,
          null,
          const <Widget>[],
        ),
    };
    return Semantics(
      liveRegion: true,
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: InkWell(
          key: const Key('notice'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 4, 4),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: t.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      if (body.isNotEmpty) Text(body, style: t.bodyMedium),
                    ]),
                  ),
                  // No tooltip: the banner sits above the navigator, which has no overlay for one.
                  IconButton(key: const Key('notice-dismiss'), icon: Icon(Icons.close, semanticLabel: l.noticeDismiss), onPressed: _dismiss),
                ]),
                if (actions.isNotEmpty) Wrap(alignment: WrapAlignment.end, children: actions),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
