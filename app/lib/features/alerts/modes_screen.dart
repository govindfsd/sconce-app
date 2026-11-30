import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/state_views.dart';
import '../../l10n/gen/app_localizations.dart';
import '../home/home_screen.dart' show modeName;
import 'alert_widgets.dart';
import 'alerts_controller.dart';

class ModesScreen extends ConsumerWidget {
  const ModesScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = modesProvider(hubId);
    final s = ref.watch(p);
    return Scaffold(
      appBar: AppBar(title: Text(l.modesTitle)),
      body: switch (s) {
        AsyncData(:final value) => _Body(state: value, controller: ref.read(p.notifier)),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(p)),
        _ => const LoadingView(),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.controller});
  final ModesState state;
  final ModesController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    if (state.cameras.isEmpty) {
      return EmptyView(icon: Icons.videocam_outlined, title: l.modesNoCameras, body: l.modesIntro);
    }
    final hints = {'home': l.modesHomeHint, 'away': l.modesAwayHint, 'night': l.modesNightHint};
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(l.modesIntro, style: t.bodyLarge)),
      if (!state.canEdit) const ReadOnlyNote(),
      for (final mode in ['home', 'away', 'night']) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            Semantics(header: true, child: Text(modeName(l, mode), style: t.titleLarge)),
            if (state.mode == mode) ...[const SizedBox(width: 8), Chip(label: Text(l.modesNow), visualDensity: VisualDensity.compact)],
          ]),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 2, 16, 4), child: Text(hints[mode]!, style: t.bodyMedium)),
        for (final c in state.cameras)
          SwitchListTile(
            key: Key('mode-$mode-${c.id}'),
            title: Text(c.name),
            value: state.modes.of(mode)!.cameraIds.contains(c.id),
            onChanged: state.canEdit ? (v) => saveOrSay(context, () => controller.setCamera(mode, c.id, v)) : null,
          ),
      ],
    ]);
  }
}
