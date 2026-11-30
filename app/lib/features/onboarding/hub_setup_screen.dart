// Add hub: one route, one screen per step of [HubSetupController].
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../data/models/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/auth_screens.dart' show FormErrorBanner;
import 'hub_setup_controller.dart';
import 'onboarding_providers.dart';
import 'setup_platform.dart';
import 'setup_widgets.dart';

String hubFailureText(AppLocalizations l, HubSetupState s) => switch (s.failure!) {
      HubFailure.invalidCode => l.hubInvalidCode,
      HubFailure.notOurHub => l.hubNotOurHub,
      HubFailure.alreadySetUp => l.hubAlreadySetUp,
      HubFailure.tempWifiFailed => l.hubTempFailed(s.tempSsid ?? '', s.tempPassword ?? ''),
      HubFailure.wrongPassword => l.hubFailWrongPassword,
      HubFailure.networkNotFound => l.hubFailNotFound,
      HubFailure.noAddress => l.hubFailNoAddress,
      HubFailure.noInternet => l.hubFailNoInternet,
      HubFailure.relayUnreachable => l.hubFailRelay,
      HubFailure.timeout => l.hubFailTimeout,
      HubFailure.emailNotVerified => l.hubFailEmail,
      HubFailure.rateLimited => l.errorRateLimited,
      HubFailure.other => l.errorGeneric,
    };

class HubSetupScreen extends ConsumerWidget {
  const HubSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(hubSetupProvider);
    final c = ref.read(hubSetupProvider.notifier);
    final l = AppLocalizations.of(context);
    void close() => context.go('/home');
    return switch (s.step) {
      HubStep.scan => SetupScaffold(
          title: l.hubAddTitle,
          confirmClose: false,
          onClose: close,
          body: QrScanStep(
            hint: l.hubScanHint,
            onCode: c.scanned,
            onTyped: c.typed,
            firstLabel: l.hubTypeId,
            secondLabel: l.hubTypeCode,
            error: s.failure == null ? null : hubFailureText(l, s),
          ),
        ),
      HubStep.findHub => SetupScaffold(title: l.hubFindTitle, onClose: close, body: const _FindHub()),
      HubStep.tempWifi => SetupScaffold(title: l.hubTempTitle, onClose: close, body: _TempWifi(s: s)),
      HubStep.chooseWifi => SetupScaffold(title: l.hubWifiTitle, onClose: close, body: _ChooseWifi(networks: s.networks)),
      HubStep.connecting => SetupScaffold(title: l.hubConnectingTitle, onClose: close, body: _Connecting(s: s)),
      HubStep.ready => SetupScaffold(title: l.hubReadyTitle, confirmClose: false, onClose: close, body: _Ready(s: s)),
    };
  }
}

/// Asks for Bluetooth (with the reason on screen), then looks for the hub.
class _FindHub extends ConsumerStatefulWidget {
  const _FindHub();
  @override
  ConsumerState<_FindHub> createState() => _FindHubState();
}

class _FindHubState extends ConsumerState<_FindHub> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _go());
  }

  Future<void> _go() async {
    final gate = ref.read(permissionGateProvider);
    var p = await gate.status(AppPermission.bluetooth);
    if (p == PermissionResult.denied) p = await gate.request(AppPermission.bluetooth);
    if (!mounted) return;
    await ref.read(hubSetupProvider.notifier).findHub(bluetoothAllowed: p == PermissionResult.granted);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(hubSetupProvider);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(24), children: [
      if (s.failure != null) ...[FormErrorBanner(hubFailureText(l, s)), const SizedBox(height: 16)],
      const SizedBox(height: 24),
      Icon(Icons.bluetooth_searching, size: 72, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 16),
      const Center(child: SizedBox(width: 32, height: 32, child: CircularProgressIndicator())),
      const SizedBox(height: 16),
      Text(l.hubFindBody, style: t.bodyLarge, textAlign: TextAlign.center),
      const SizedBox(height: 8),
      Text(l.hubBluetoothWhy, style: t.bodyMedium, textAlign: TextAlign.center),
    ]);
  }
}

class _TempWifi extends ConsumerWidget {
  const _TempWifi({required this.s});
  final HubSetupState s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.read(hubSetupProvider.notifier);
    return ListView(padding: const EdgeInsets.all(24), children: [
      if (s.failure != null) ...[FormErrorBanner(hubFailureText(l, s)), const SizedBox(height: 16)],
      Text(l.hubTempBody, style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 16),
      Card(
        child: ListTile(
          leading: const Icon(Icons.wifi),
          title: Text(s.tempSsid ?? ''),
          subtitle: Text(l.hubTempPasswordAuto),
        ),
      ),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('join-temp-wifi'),
        onPressed: s.busy ? null : c.useTempWifi,
        child: s.busy ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(l.hubTempJoin),
      ),
    ]);
  }
}

class _ChooseWifi extends ConsumerStatefulWidget {
  const _ChooseWifi({required this.networks});
  final List<WifiNetwork> networks;
  @override
  ConsumerState<_ChooseWifi> createState() => _ChooseWifiState();
}

class _ChooseWifiState extends ConsumerState<_ChooseWifi> {
  String? _ssid;
  bool _hidden = false;
  bool _hide = true;
  final _name = TextEditingController(), _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prev = ref.read(hubSetupProvider).ssid;
    if (prev != null) {
      _ssid = prev;
      _hidden = !widget.networks.any((n) => n.ssid == prev);
      if (_hidden) _name.text = prev;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _secure => _hidden || (widget.networks.where((n) => n.ssid == _ssid).firstOrNull?.secure ?? true);
  String get _chosen => _hidden ? _name.text.trim() : (_ssid ?? '');
  bool get _ready => _chosen.isNotEmpty && (!_secure || _password.text.length >= 8);

  String _strength(AppLocalizations l, int rssi) => rssi >= -60 ? '●●●' : (rssi >= -72 ? '●●○' : '●○○');

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ref.read(hubSetupProvider.notifier);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(l.hubWifiPick, style: t.bodyLarge)),
      const SizedBox(height: 8),
      if (widget.networks.isEmpty)
        Padding(padding: const EdgeInsets.all(8), child: Text(l.hubWifiNoneFound, style: t.bodyLarge))
      else
        RadioGroup<String>(
          groupValue: _hidden ? null : _ssid,
          onChanged: (v) => setState(() {
            _ssid = v;
            _hidden = false;
          }),
          child: Column(children: [
            for (final n in widget.networks)
              RadioListTile<String>(
                key: Key('net-${n.ssid}'),
                value: n.ssid,
                title: Text(n.ssid),
                subtitle: n.secure ? null : Text(l.hubWifiOpen),
                secondary: ExcludeSemantics(child: Text(_strength(l, n.rssi), style: TextStyle(color: context.status.armed, letterSpacing: 2))),
              ),
          ]),
        ),
      Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
        TextButton.icon(onPressed: c.refreshNetworks, icon: const Icon(Icons.refresh), label: Text(l.hubWifiRefresh)),
        TextButton(key: const Key('not-listed'), onPressed: () => setState(() => _hidden = true), child: Text(l.hubWifiNotListed)),
      ]),
      if (_hidden) ...[
        const SizedBox(height: 8),
        TextField(key: const Key('ssid'), controller: _name, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.hubWifiName)),
      ],
      if (_secure && (_ssid != null || _hidden)) ...[
        const SizedBox(height: 16),
        TextField(
          key: const Key('wifi-password'),
          controller: _password,
          obscureText: _hide,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l.hubWifiPassword,
            suffixIcon: IconButton(icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => _hide = !_hide)),
          ),
        ),
      ],
      const SizedBox(height: 12),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(l.hubWifi24, style: t.bodyMedium)),
      const SizedBox(height: 24),
      FilledButton(
        key: const Key('connect'),
        onPressed: _ready ? () => c.connect(ssid: _chosen, password: _secure ? _password.text : '', hidden: _hidden) : null,
        child: Text(l.hubWifiConnect),
      ),
    ]);
  }
}

class _Connecting extends ConsumerWidget {
  const _Connecting({required this.s});
  final HubSetupState s;

  static const _order = ['connecting_wifi', 'getting_address', 'checking_internet', 'connecting_relay', 'claiming', 'ready'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = ref.read(hubSetupProvider.notifier);
    final steps = [l.hubStepJoining(s.ssid ?? ''), l.hubStepAddress, l.hubStepInternet, l.hubStepSconce, l.hubStepClaim];
    final idx = _order.indexOf(s.progress ?? 'connecting_wifi').clamp(0, steps.length);
    final f = s.failure;
    final wifiProblem = f == HubFailure.wrongPassword || f == HubFailure.networkNotFound;
    return ListView(padding: const EdgeInsets.all(24), children: [
      StepList(steps: steps, current: idx, failed: f != null),
      const SizedBox(height: 24),
      if (f != null) ...[
        FormErrorBanner(hubFailureText(l, s)),
        const SizedBox(height: 16),
        if (f != HubFailure.notOurHub && f != HubFailure.alreadySetUp) ...[
          FilledButton(
            key: const Key('fix'),
            onPressed: wifiProblem ? c.changeWifi : c.retryConnect,
            child: Text(wifiProblem ? l.hubChangeWifi : l.commonTryAgain),
          ),
          if (!wifiProblem) ...[const SizedBox(height: 8), OutlinedButton(onPressed: c.changeWifi, child: Text(l.hubChangeWifi))],
        ],
      ],
    ]);
  }
}

class _Ready extends ConsumerStatefulWidget {
  const _Ready({required this.s});
  final HubSetupState s;
  @override
  ConsumerState<_Ready> createState() => _ReadyState();
}

class _ReadyState extends ConsumerState<_Ready> {
  final _name = TextEditingController(text: 'Home');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final hubId = await ref.read(hubSetupProvider.notifier).finish(_name.text);
    if (mounted) context.go('/add-camera/$hubId');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(24), children: [
      Icon(Icons.check_circle, size: 72, color: context.status.armed),
      const SizedBox(height: 16),
      Text(l.hubReadyTitle, style: t.headlineSmall, textAlign: TextAlign.center),
      if (widget.s.internetPath == 'sim') ...[const SizedBox(height: 12), FormErrorBanner(l.hubReadySim)],
      const SizedBox(height: 24),
      Text(l.hubReadyBody, style: t.bodyLarge),
      const SizedBox(height: 12),
      TextField(key: const Key('home-name'), controller: _name, textCapitalization: TextCapitalization.words, decoration: InputDecoration(labelText: l.hubReadyName)),
      const SizedBox(height: 24),
      FilledButton(key: const Key('add-camera'), onPressed: widget.s.busy ? null : _next, child: Text(l.hubAddCamera)),
    ]);
  }
}
