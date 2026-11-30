// Pieces shared by hub and camera setup.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/auth_screens.dart' show FormErrorBanner;
import 'onboarding_providers.dart';
import 'setup_platform.dart';

/// Scaffold for a setup step: title, close button that asks before leaving.
class SetupScaffold extends StatelessWidget {
  const SetupScaffold({super.key, required this.title, required this.body, this.bottom, this.onClose, this.confirmClose = true});
  final String title;
  final Widget body;
  final Widget? bottom;
  final VoidCallback? onClose;
  final bool confirmClose;

  Future<void> _close(BuildContext context) async {
    final l = AppLocalizations.of(context);
    var leave = !confirmClose;
    if (confirmClose) {
      leave = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(l.setupStopTitle),
              content: Text(l.setupStopBody),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.setupKeepGoing)),
                TextButton(onPressed: () => Navigator.pop(c, true), child: Text(l.setupStop)),
              ],
            ),
          ) ??
          false;
    }
    if (leave && context.mounted) (onClose ?? () => Navigator.of(context).maybePop())();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _close(context);
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(title),
            leading: IconButton(icon: const Icon(Icons.close), tooltip: MaterialLocalizations.of(context).closeButtonTooltip, onPressed: () => _close(context)),
          ),
          body: SafeArea(child: body),
          bottomNavigationBar: bottom == null ? null : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(24, 8, 24, 16), child: bottom)),
        ),
      );
}

/// The live QR scanner used in the app (tests replace it through [qrScannerBuilderProvider]).
Widget mobileQrScanner(BuildContext context, void Function(String raw) onCode) {
  var done = false;
  return MobileScanner(
    onDetect: (capture) {
      final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
      if (raw != null && !done) {
        done = true;
        onCode(raw);
        Future<void>.delayed(const Duration(seconds: 2), () => done = false);
      }
    },
  );
}

/// Explains why, asks for the camera, scans; or lets the person type the code.
class QrScanStep extends ConsumerStatefulWidget {
  const QrScanStep({
    super.key,
    required this.hint,
    required this.onCode,
    required this.onTyped,
    required this.firstLabel,
    required this.secondLabel,
    this.error,
  });
  final String hint;
  final void Function(String raw) onCode;
  final void Function(String first, String second) onTyped;
  final String firstLabel, secondLabel;
  final String? error;

  @override
  ConsumerState<QrScanStep> createState() => _QrScanStepState();
}

class _QrScanStepState extends ConsumerState<QrScanStep> {
  PermissionResult? _camera;
  bool _typing = false;
  final _a = TextEditingController(), _b = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(permissionGateProvider).status(AppPermission.camera).then((p) {
      if (mounted) setState(() => _camera = p);
    });
  }

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _allow() async {
    final p = await ref.read(permissionGateProvider).request(AppPermission.camera);
    if (mounted) setState(() => _camera = p);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final children = <Widget>[
      if (widget.error != null) ...[FormErrorBanner(widget.error!), const SizedBox(height: 16)],
    ];
    if (_typing) {
      children.addAll([
        TextField(key: const Key('typed-first'), controller: _a, autocorrect: false, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: widget.firstLabel)),
        const SizedBox(height: 16),
        TextField(key: const Key('typed-second'), controller: _b, autocorrect: false, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: widget.secondLabel)),
        const SizedBox(height: 24),
        FilledButton(key: const Key('typed-continue'), onPressed: () => widget.onTyped(_a.text, _b.text), child: Text(l.commonContinue)),
        const SizedBox(height: 8),
        TextButton(onPressed: () => setState(() => _typing = false), child: Text(l.scanUseScanner)),
      ]);
    } else if (_camera == PermissionResult.granted) {
      children.addAll([
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(aspectRatio: 1, child: ref.watch(qrScannerBuilderProvider)(context, widget.onCode)),
        ),
        const SizedBox(height: 16),
        Text(widget.hint, style: t.bodyLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        TextButton(key: const Key('type-instead'), onPressed: () => setState(() => _typing = true), child: Text(l.scanTypeInstead)),
      ]);
    } else {
      final denied = _camera == PermissionResult.permanentlyDenied;
      children.addAll([
        Icon(Icons.qr_code_scanner, size: 72, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 16),
        Text(widget.hint, style: t.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(denied ? l.scanDenied : l.scanCameraWhy, style: t.bodyLarge, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        if (denied)
          FilledButton(onPressed: () => ref.read(permissionGateProvider).openSettings(), child: Text(l.scanOpenSettings))
        else
          FilledButton(key: const Key('allow-camera'), onPressed: _camera == null ? null : _allow, child: Text(l.scanAllowCamera)),
        const SizedBox(height: 8),
        TextButton(key: const Key('type-instead'), onPressed: () => setState(() => _typing = true), child: Text(l.scanTypeInstead)),
      ]);
    }
    return ListView(padding: const EdgeInsets.all(24), children: children);
  }
}

/// A vertical list of named steps: done, current, to do.
class StepList extends StatelessWidget {
  const StepList({super.key, required this.steps, required this.current, this.failed = false});
  final List<String> steps;

  /// Index of the step in progress; steps before it are done. `steps.length` = all done.
  final int current;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final s = context.status;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          Semantics(
            label: '${steps[i]}: ${i < current ? 'done' : i == current ? (failed ? 'failed' : 'in progress') : 'waiting'}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: i < current
                      ? Icon(Icons.check_circle, color: s.armed)
                      : i == current
                          ? (failed ? Icon(Icons.error, color: scheme.error) : const Padding(padding: EdgeInsets.all(4), child: CircularProgressIndicator(strokeWidth: 2.5)))
                          : Icon(Icons.radio_button_unchecked, color: s.offline),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    steps[i],
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: i == current ? FontWeight.w600 : null,
                          color: i > current ? scheme.onSurfaceVariant : null,
                        ),
                  ),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}
