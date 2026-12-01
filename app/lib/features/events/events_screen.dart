import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import 'event_text.dart';
import 'events_controller.dart';

/// Events tab: the first hub's timeline (one hub per account in the first version).
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hubs = ref.watch(myHubsProvider);
    return hubs.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(body: ErrorView(error: e, onRetry: () => ref.invalidate(myHubsProvider))),
      data: (list) => list.isEmpty
          ? Scaffold(
              appBar: AppBar(title: Text(l.eventsTitle)),
              body: EmptyView(icon: Icons.event_note_outlined, title: l.eventsEmptyTitle, body: l.homeEmptyBody, action: l.homeAddHub, onAction: () => context.push('/add-hub')),
            )
          : EventsTimeline(hubId: list.first.hubId),
    );
  }
}

class EventsTimeline extends ConsumerStatefulWidget {
  const EventsTimeline({super.key, required this.hubId});
  final String hubId;

  @override
  ConsumerState<EventsTimeline> createState() => _EventsTimelineState();
}

class _EventsTimelineState extends ConsumerState<EventsTimeline> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 600) ref.read(eventsProvider(widget.hubId).notifier).loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = eventsProvider(widget.hubId);
    final events = ref.watch(p);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.eventsTitle),
        actions: [
          IconButton(key: const Key('storage'), tooltip: l.eventsStorage, icon: const Icon(Icons.sd_storage_outlined), onPressed: () => context.push('/storage/${widget.hubId}')),
        ],
      ),
      body: switch (events) {
        AsyncData(:final value) => Column(children: [
            FilterBar(state: value, onChanged: ref.read(p.notifier).setFilter),
            if (value.reloading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.refresh(p.future),
                child: value.items.isEmpty
                    ? ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
                        const SizedBox(height: 48),
                        value.filter.isDefault
                            ? EmptyView(icon: Icons.event_note_outlined, title: l.eventsEmptyTitle, body: l.eventsEmptyBody)
                            : EmptyView(
                                icon: Icons.filter_alt_off_outlined,
                                title: l.eventsNoMatchTitle,
                                body: l.eventsNoMatchBody,
                                action: l.eventsClearFilters,
                                onAction: () => ref.read(p.notifier).setFilter(const EventFilter()),
                              ),
                      ])
                    : _List(controller: _scroll, state: value, hubId: widget.hubId),
              ),
            ),
          ]),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(p)),
        _ => const LoadingView(),
      },
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.controller, required this.state, required this.hubId});
  final ScrollController controller;
  final EventsState state;
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final now = clock.now();
    // Flatten into day headers and rows.
    final rows = <Object>[];
    String? lastDay;
    for (final e in state.items) {
      final d = dayText(context, l, e.startedAt, now);
      if (d != lastDay) {
        rows.add(d);
        lastDay = d;
      }
      rows.add(e);
    }
    final footer = state.loadingMore || state.moreError != null || state.hasMore;
    return ListView.builder(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: rows.length + (footer ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == rows.length) {
          if (state.moreError != null) {
            return ListTile(
              title: Text(l.eventsLoadMoreFailed),
              trailing: TextButton(onPressed: () => ref.read(eventsProvider(hubId).notifier).loadMore(), child: Text(l.commonTryAgain)),
            );
          }
          return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
        }
        final r = rows[i];
        if (r is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Semantics(header: true, child: Text(r, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary))),
          );
        }
        final e = r as HubEvent;
        return EventRow(event: e, hubId: hubId, source: eventSource(l, e, state.cameras), onTap: () => context.push('/event/$hubId/${e.id}'));
      },
    );
  }
}

class EventRow extends ConsumerWidget {
  const EventRow({super.key, required this.event, required this.hubId, required this.source, required this.onTap});
  final HubEvent event;
  final String hubId, source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final parts = [eventWhat(l, event.type, event.labels), timeText(context, event.startedAt), if (event.clip.available) l.evSeconds(event.clip.durationS)];
    Widget thumb;
    if (event.thumbnail) {
      final img = ref.watch(thumbnailProvider((hubId, event.id))).value;
      thumb = img == null ? ColoredBox(color: scheme.surfaceContainerHighest) : Image.memory(img, fit: BoxFit.cover, gaplessPlayback: true);
    } else {
      thumb = ColoredBox(color: scheme.surfaceContainerHighest, child: Icon(eventIcon(event.type), color: scheme.onSurfaceVariant));
    }
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 104, height: 58, child: thumb)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(source, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(parts.join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
            ]),
          ),
          if (event.important) Padding(padding: const EdgeInsets.only(left: 8), child: Icon(Icons.star, color: context.status.warning, semanticLabel: l.evImportant)),
        ]),
      ),
    );
  }
}

/// Filter chips: camera, day, kind, important.
class FilterBar extends ConsumerWidget {
  const FilterBar({super.key, required this.state, required this.onChanged});
  final EventsState state;
  final ValueChanged<EventFilter> onChanged;

  Future<T?> _pick<T>(BuildContext context, String title, List<(T, String)> options, T selected) => showModalBottomSheet<T>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => SafeArea(
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 8), child: Text(title, style: Theme.of(c).textTheme.titleLarge)),
              for (final o in options)
                ListTile(
                  key: Key('option-${o.$2}'),
                  title: Text(o.$2),
                  trailing: o.$1 == selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(c, o.$1),
                ),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final f = state.filter;
    final person = state.personDetection;
    final groups = <(TypeGroup, String)>[
      (TypeGroup.all, l.eventsAllKinds),
      (TypeGroup.motion, l.eventsGroupMotion),
      if (person || state.labels.contains('person')) (TypeGroup.person, l.eventsGroupPerson),
      if (state.labels.contains('vehicle')) (TypeGroup.vehicle, l.labelVehicle),
      if (state.labels.contains('animal')) (TypeGroup.animal, l.labelAnimal),
      (TypeGroup.camera, l.eventsGroupCamera),
      (TypeGroup.hub, l.eventsGroupHub),
      (TypeGroup.manual, l.eventsGroupManual),
    ];
    final days = <(DayRange, String)>[
      (DayRange.any, l.eventsAnyDay),
      (DayRange.today, l.eventsToday),
      (DayRange.yesterday, l.eventsYesterday),
      (DayRange.week, l.eventsLast7),
      (DayRange.day, l.eventsPickDay),
    ];
    final dayLabel = f.range == DayRange.day && f.day != null
        ? dayText(context, l, f.day!, clock.now())
        : days.firstWhere((d) => d.$1 == f.range).$2;
    final camLabel = f.cameraId == null ? l.eventsAllCameras : (state.cameras[f.cameraId] ?? l.evRemovedCamera);
    final groupLabel = groups.where((g) => g.$1 == f.group).firstOrNull?.$2 ?? l.eventsAllKinds;

    Widget chip(Key key, String label, bool active, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChip(key: key, label: Text(label), selected: active, onSelected: (_) => onTap(), showCheckmark: false, avatar: const Icon(Icons.arrow_drop_down, size: 18)),
        );

    // Wraps instead of scrolling sideways, so every filter is visible.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Wrap(runSpacing: 4, children: [
        chip(const Key('filter-camera'), camLabel, f.cameraId != null, () async {
          final opts = <(String?, String)>[(null, l.eventsAllCameras), for (final c in state.cameras.entries) (c.key, c.value)];
          final v = await _pick<String?>(context, l.evDetailCamera, opts, f.cameraId);
          if (context.mounted && opts.any((o) => o.$1 == v)) onChanged(v == null ? f.copy(clearCamera: true) : f.copy(cameraId: v));
        }),
        chip(const Key('filter-day'), dayLabel, f.range != DayRange.any, () async {
          final v = await _pick<DayRange>(context, l.evDetailTime, days, f.range);
          if (v == null || !context.mounted) return;
          if (v == DayRange.day) {
            final now = clock.now();
            final picked = await showDatePicker(context: context, firstDate: now.subtract(const Duration(days: 365)), lastDate: now, initialDate: f.day ?? now);
            if (picked != null) onChanged(f.copy(range: DayRange.day, day: picked));
          } else {
            onChanged(f.copy(range: v));
          }
        }),
        chip(const Key('filter-kind'), groupLabel, f.group != TypeGroup.all, () async {
          final v = await _pick<TypeGroup>(context, l.evDetailType, groups, f.group);
          if (v != null) onChanged(f.copy(group: v));
        }),
        FilterChip(
          key: const Key('filter-important'),
          label: Text(l.eventsImportantOnly),
          selected: f.importantOnly,
          onSelected: (v) => onChanged(f.copy(importantOnly: v)),
        ),
      ]),
    );
  }
}

/// Shared by the detail screen.
String eventErrorText(AppLocalizations l, Object e) => errorMessage(l, e);
