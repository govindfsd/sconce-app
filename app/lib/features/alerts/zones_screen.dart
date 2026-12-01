// Activity zones: draw on the camera's picture where movement should alert and where it should
// be ignored. Shapes start as squares; drag the corners, add corners for odd shapes.
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/util/messages.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/models.dart' show Zone;
import '../../data/rules/zones.dart';
import '../../l10n/gen/app_localizations.dart';
import 'alerts_controller.dart';

class ZonesScreen extends ConsumerStatefulWidget {
  const ZonesScreen({super.key, required this.hubId, required this.cameraId});
  final String hubId, cameraId;
  @override
  ConsumerState<ZonesScreen> createState() => _ZonesScreenState();
}

class _ZonesScreenState extends ConsumerState<ZonesScreen> {
  List<Zone>? _zones; // being edited; null until loaded
  List<Zone> _saved = const [];
  String? _selected;
  bool _saving = false;
  Future<Uint8List>? _picture;

  @override
  void initState() {
    super.initState();
    _picture = () async {
      final c = await ref.read(hubClientProvider(widget.hubId).future);
      return Uint8List.fromList(await c.snapshot(widget.cameraId, maxWidth: 960));
    }();
  }

  bool get _changed => _zones != null && !_sameZones(_zones!, _saved);

  static bool _sameZones(List<Zone> a, List<Zone> b) => a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);

  void _update(Zone z) => setState(() => _zones = [for (final x in _zones!) x.id == z.id ? z : x]);

  Zone? get _current => _zones?.where((z) => z.id == _selected).firstOrNull;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final p = cameraAlertsProvider((widget.hubId, widget.cameraId));
    setState(() => _saving = true);
    try {
      await ref.read(p.notifier).save(ref.read(p).requireValue.alerts.copyWith(zones: _zones!));
      _saved = _zones!;
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(l, e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _rename(Zone z) async {
    final l = AppLocalizations.of(context);
    final c = TextEditingController(text: z.name);
    final name = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.zoneRename),
        content: TextField(key: const Key('zone-name'), controller: c, maxLength: 30, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l.commonCancel)),
          TextButton(key: const Key('zone-name-save'), onPressed: () => Navigator.pop(d, c.text.trim()), child: Text(l.commonSave)),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) _update(z.copyWith(name: name));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final st = ref.watch(cameraAlertsProvider((widget.hubId, widget.cameraId)));
    if (st.hasValue && _zones == null) {
      _saved = st.value!.alerts.zones;
      _zones = [..._saved];
      _selected = _zones!.firstOrNull?.id;
    }
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
            title: Text(l.zonesDiscardTitle),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.zonesKeepEditing)),
              TextButton(key: const Key('zones-discard'), onPressed: () => Navigator.pop(d, true), child: Text(l.zonesDiscard)),
            ],
          ),
        );
        if (leave == true && context.mounted) {
          setState(() => _zones = _saved);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.zonesTitle)),
        body: switch (st) {
          AsyncError(:final error) when _zones == null => ErrorView(error: error, onRetry: () => ref.invalidate(cameraAlertsProvider((widget.hubId, widget.cameraId)))),
          _ when _zones == null => const LoadingView(),
          _ => _editor(context, l),
        },
      ),
    );
  }

  Widget _editor(BuildContext context, AppLocalizations l) {
    final zones = _zones!;
    final z = _current;
    final t = Theme.of(context).textTheme;
    final hasAlert = zones.any((x) => x.kind == 'alert');
    return SafeArea(
      child: Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
            Text(zones.isEmpty ? l.zonesNone : (hasAlert ? l.zonesExplainAlert : l.zonesExplainIgnore), style: t.bodyLarge),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: FutureBuilder<Uint8List>(
                  future: _picture,
                  builder: (context, snap) => ZoneCanvas(
                    picture: snap.data,
                    pictureNote: snap.hasError ? l.zonesNoPicture : null,
                    zones: zones,
                    selected: _selected,
                    onSelect: (id) => setState(() => _selected = id),
                    onChanged: _update,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (z != null) Text(l.zonesDragHint, style: t.bodyMedium),
            const SizedBox(height: 12),
            for (final x in zones)
              _ZoneTile(
                zone: x,
                selected: x.id == _selected,
                onTap: () => setState(() => _selected = x.id),
                onKind: (k) => _update(x.copyWith(kind: k)),
                onRename: () => _rename(x),
                onAddCorner: x.points.length < maxZonePoints ? () => _update(addCorner(x)) : null,
                onDelete: () => setState(() {
                  _zones = zones.where((y) => y.id != x.id).toList();
                  if (_selected == x.id) _selected = _zones!.firstOrNull?.id;
                }),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('zone-add'),
              onPressed: zones.length >= maxZones
                  ? null
                  : () => setState(() {
                        final n = newZone(zones, l.zoneDefaultName(zones.length + 1));
                        _zones = [...zones, n];
                        _selected = n.id;
                      }),
              icon: const Icon(Icons.add),
              label: Text(zones.length >= maxZones ? l.zonesMax(maxZones) : l.zoneAdd),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton(key: const Key('zones-save'), onPressed: _changed && !_saving ? _save : null, child: Text(l.commonSave)),
        ),
      ]),
    );
  }
}

/// Colour per kind: alert areas in the "armed" green, ignored areas in grey.
Color zoneColor(BuildContext context, String kind) => kind == 'alert' ? context.status.armed : Theme.of(context).colorScheme.outline;

class _ZoneTile extends StatelessWidget {
  const _ZoneTile({
    required this.zone,
    required this.selected,
    required this.onTap,
    required this.onKind,
    required this.onRename,
    required this.onAddCorner,
    required this.onDelete,
  });
  final Zone zone;
  final bool selected;
  final VoidCallback onTap, onRename, onDelete;
  final VoidCallback? onAddCorner;
  final ValueChanged<String> onKind;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      key: Key('zone-${zone.id}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant, width: selected ? 2 : 1),
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(Icons.crop_square, color: zoneColor(context, zone.kind)),
              const SizedBox(width: 8),
              Expanded(child: Text(zone.name, style: Theme.of(context).textTheme.titleMedium)),
              IconButton(tooltip: l.zoneRename, onPressed: onRename, icon: const Icon(Icons.edit_outlined)),
              IconButton(key: Key('zone-delete-${zone.id}'), tooltip: l.zoneDelete, onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
            ]),
            if (selected) ...[
              SegmentedButton<String>(
                key: Key('zone-kind-${zone.id}'),
                segments: [
                  ButtonSegment(value: 'alert', label: Text(l.zoneKindAlert), icon: const Icon(Icons.notifications_active_outlined)),
                  ButtonSegment(value: 'ignore', label: Text(l.zoneKindIgnore), icon: const Icon(Icons.do_not_disturb_on_outlined)),
                ],
                selected: {zone.kind},
                showSelectedIcon: false,
                onSelectionChanged: (s) => onKind(s.first),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(key: const Key('zone-add-corner'), onPressed: onAddCorner, icon: const Icon(Icons.add_circle_outline), label: Text(l.zoneAddCorner)),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

/// The picture with the zones on top. The selected zone's corners can be dragged; tapping a
/// zone selects it; a long press on a corner removes it (a zone keeps at least three).
class ZoneCanvas extends StatelessWidget {
  const ZoneCanvas({
    super.key,
    required this.picture,
    required this.zones,
    required this.selected,
    required this.onSelect,
    required this.onChanged,
    this.pictureNote,
  });
  final Uint8List? picture;
  final String? pictureNote;
  final List<Zone> zones;
  final String? selected;
  final ValueChanged<String> onSelect;
  final ValueChanged<Zone> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final sel = zones.where((z) => z.id == selected).firstOrNull;
      return Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: picture != null
              ? Image.memory(picture!, fit: BoxFit.cover, gaplessPlayback: true)
              : ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: pictureNote == null
                      ? const Center(child: CircularProgressIndicator())
                      : Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(pictureNote!, textAlign: TextAlign.center))),
                ),
        ),
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) {
              final x = d.localPosition.dx / w, y = d.localPosition.dy / h;
              // Topmost zone under the finger.
              final hit = zones.reversed.where((z) => inPolygon(z.points, x, y)).firstOrNull;
              if (hit != null) onSelect(hit.id);
            },
            child: CustomPaint(
              painter: _ZonePainter(
                zones: zones,
                selected: selected,
                alert: zoneColor(context, 'alert'),
                ignore: zoneColor(context, 'ignore'),
                highlight: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
        if (sel != null)
          for (var i = 0; i < sel.points.length; i++)
            Positioned(
              left: sel.points[i][0] * w - 24,
              top: sel.points[i][1] * h - 24,
              child: Semantics(
                label: l.zoneCorner(i + 1),
                child: GestureDetector(
                  key: Key('corner-$i'),
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (d) {
                    final p = sel.points[i];
                    onChanged(moveCorner(sel, i, p[0] + d.delta.dx / w, p[1] + d.delta.dy / h));
                  },
                  onLongPress: () => onChanged(removeCorner(sel, i)),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
                          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black38)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ]);
    });
  }
}

class _ZonePainter extends CustomPainter {
  _ZonePainter({required this.zones, required this.selected, required this.alert, required this.ignore, required this.highlight});
  final List<Zone> zones;
  final String? selected;
  final Color alert, ignore, highlight;

  @override
  void paint(Canvas canvas, Size size) {
    for (final z in zones) {
      if (z.points.length < 3) continue;
      final path = Path()..moveTo(z.points[0][0] * size.width, z.points[0][1] * size.height);
      for (final p in z.points.skip(1)) {
        path.lineTo(p[0] * size.width, p[1] * size.height);
      }
      path.close();
      final c = z.kind == 'alert' ? alert : ignore;
      canvas.drawPath(path, Paint()..color = c.withValues(alpha: z.kind == 'alert' ? 0.28 : 0.55));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = z.id == selected ? 3 : 2
          ..color = z.id == selected ? highlight : c,
      );
    }
  }

  @override
  bool shouldRepaint(_ZonePainter old) => old.zones != zones || old.selected != selected;
}
