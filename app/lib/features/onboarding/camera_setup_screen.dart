// Add camera: one route, one screen per step of [CameraSetupController].
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/auth_screens.dart' show FormErrorBanner;
import '../home/home_controller.dart';
import '../live/live_preview.dart';
import 'camera_setup_controller.dart';
import 'setup_widgets.dart';

String cameraFailureText(AppLocalizations l, CameraFailure f) => switch (f) {
      CameraFailure.invalidCode => l.camInvalidCode,
      CameraFailure.wrongCode => l.camWrongCode,
      CameraFailure.hubFull => l.camHubFull,
      CameraFailure.alreadyAdded => l.camAlreadyAdded,
      CameraFailure.wrongWifiPassword => l.camFailWifi,
      CameraFailure.hubNotFound => l.camFailHub,
      CameraFailure.timeout => l.camFailTimeout,
      CameraFailure.provisioningUnavailable => l.camFailProvisioning,
      CameraFailure.hubOffline => l.errorHubOffline,
      CameraFailure.forbidden => l.camForbidden,
      CameraFailure.other => l.errorGeneric,
    };

class CameraSetupScreen extends ConsumerWidget {
  const CameraSetupScreen({super.key, required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = cameraSetupProvider(hubId);
    final s = ref.watch(p);
    final c = ref.read(p.notifier);
    final l = AppLocalizations.of(context);
    void close() {
      ref.invalidate(homeProvider(hubId));
      context.go('/home');
    }

    return switch (s.step) {
      CameraStep.scan => SetupScaffold(
          title: l.camAddTitle,
          confirmClose: false,
          onClose: close,
          body: s.busy
              ? const LoadingView()
              : QrScanStep(
                  hint: l.camScanHint,
                  onCode: c.scanned,
                  onTyped: c.typed,
                  firstLabel: l.camTypeId,
                  secondLabel: l.camTypeKey,
                  error: s.failure == null ? null : cameraFailureText(l, s.failure!),
                ),
        ),
      CameraStep.settingUp => SetupScaffold(title: l.camSettingUpTitle, onClose: close, body: _SettingUp(s: s, hubId: hubId)),
      CameraStep.name => SetupScaffold(title: l.camNameTitle, onClose: close, body: _Name(s: s, hubId: hubId)),
      CameraStep.aim => SetupScaffold(
          title: l.camAimTitle,
          onClose: close,
          body: _Aim(s: s, hubId: hubId),
          bottom: FilledButton(key: const Key('aim-done'), onPressed: c.aimed, child: Text(l.camAimDone)),
        ),
      CameraStep.notify => SetupScaffold(title: l.camNotifyTitle, confirmClose: false, onClose: close, body: _Notify(hubId: hubId)),
      CameraStep.done => SetupScaffold(title: l.camDoneTitle, confirmClose: false, onClose: close, body: _Done(s: s, onHome: close, onAnother: c.restart)),
    };
  }
}

class _SettingUp extends ConsumerWidget {
  const _SettingUp({required this.s, required this.hubId});
  final CameraSetupState s;
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.read(cameraSetupProvider(hubId).notifier);
    final idx = switch (s.progress) { 'provisioning' => 0, 'waiting_for_camera' => 1, 'connecting' => 2, 'online' => 3, _ => 0 };
    return ListView(padding: const EdgeInsets.all(24), children: [
      StepList(steps: [l.camStepWifi, l.camStepJoining, l.camStepHub], current: idx, failed: s.failure != null),
      const SizedBox(height: 24),
      if (s.failure == null)
        Text(l.camSettingUpHint, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center)
      else ...[
        FormErrorBanner(cameraFailureText(l, s.failure!)),
        const SizedBox(height: 16),
        FilledButton(key: const Key('cam-retry'), onPressed: c.retry, child: Text(l.commonTryAgain)),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: c.restart, child: Text(l.scanUseScanner)),
      ],
    ]);
  }
}

class _Name extends ConsumerStatefulWidget {
  const _Name({required this.s, required this.hubId});
  final CameraSetupState s;
  final String hubId;
  @override
  ConsumerState<_Name> createState() => _NameState();
}

class _NameState extends ConsumerState<_Name> {
  late String _place = widget.s.camera?.place ?? 'front_door';
  late final _name = TextEditingController(text: widget.s.camera?.name ?? '');
  late final _label = TextEditingController(text: widget.s.camera?.placeLabel ?? '');

  @override
  void dispose() {
    _name.dispose();
    _label.dispose();
    super.dispose();
  }

  void _pick(String place, String name) => setState(() {
        final defaults = {'Front door', 'Gate', 'Garden'};
        if (_name.text.isEmpty || defaults.contains(_name.text) || _name.text.startsWith('Camera ')) _name.text = name;
        _place = place;
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final places = [('front_door', l.camPlaceFront), ('gate', l.camPlaceGate), ('garden', l.camPlaceGarden), ('custom', l.camPlaceOther)];
    final ok = _name.text.trim().isNotEmpty && (_place != 'custom' || _label.text.trim().isNotEmpty);
    return ListView(padding: const EdgeInsets.all(24), children: [
      if (widget.s.failure != null) ...[FormErrorBanner(cameraFailureText(l, widget.s.failure!)), const SizedBox(height: 16)],
      Text(l.camPlaceLabel, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final p in places)
          ChoiceChip(
            key: Key('place-${p.$1}'),
            label: Text(p.$2),
            selected: _place == p.$1,
            onSelected: (_) => _pick(p.$1, p.$1 == 'custom' ? '' : p.$2),
          ),
      ]),
      if (_place == 'custom') ...[
        const SizedBox(height: 16),
        TextField(key: const Key('place-label'), controller: _label, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.camPlaceLabel)),
      ],
      const SizedBox(height: 16),
      TextField(
        key: const Key('camera-name'),
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: l.camName, helperText: l.camNameHint),
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('name-continue'),
        onPressed: ok && !widget.s.busy
            ? () => ref.read(cameraSetupProvider(widget.hubId).notifier).saveName(name: _name.text, place: _place, placeLabel: _label.text)
            : null,
        child: Text(l.commonContinue),
      ),
    ]);
  }
}

class _Aim extends ConsumerWidget {
  const _Aim({required this.s, required this.hubId});
  final CameraSetupState s;
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final client = ref.watch(hubClientProvider(hubId));
    return ListView(padding: const EdgeInsets.all(16), children: [
      switch (client) {
        AsyncData(:final value) => LivePreview(client: value, cameraId: s.camera!.id),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(hubClientProvider(hubId))),
        _ => const AspectRatio(aspectRatio: 16 / 9, child: LoadingView()),
      },
      const SizedBox(height: 16),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(l.camAimBody, style: Theme.of(context).textTheme.bodyLarge)),
    ]);
  }
}

class _Notify extends ConsumerWidget {
  const _Notify({required this.hubId});
  final String hubId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.read(cameraSetupProvider(hubId).notifier);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(24), children: [
      const SizedBox(height: 24),
      Icon(Icons.notifications_active_outlined, size: 72, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 16),
      Text(l.camNotifyHead, style: t.headlineSmall, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(l.camNotifyBody, style: t.bodyLarge, textAlign: TextAlign.center),
      const SizedBox(height: 32),
      FilledButton(key: const Key('allow-notifications'), onPressed: () => c.notifications(allow: true), child: Text(l.camNotifyAllow)),
      const SizedBox(height: 8),
      TextButton(onPressed: () => c.notifications(allow: false), child: Text(l.camNotifyLater)),
    ]);
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.s, required this.onHome, required this.onAnother});
  final CameraSetupState s;
  final VoidCallback onHome, onAnother;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(24), children: [
      Icon(Icons.check_circle, size: 72, color: context.status.armed),
      const SizedBox(height: 16),
      Text(l.camDoneBody(s.camera?.name ?? ''), style: t.headlineSmall, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(l.camAwayNote, style: t.bodyLarge))),
      const SizedBox(height: 24),
      FilledButton(key: const Key('go-home'), onPressed: onHome, child: Text(l.camGoHome)),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: onAnother, child: Text(l.camAddAnother)),
    ]);
  }
}
