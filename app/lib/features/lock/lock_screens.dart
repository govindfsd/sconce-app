import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../account/sign_out.dart';
import 'app_lock.dart';

/// Dots and a number pad. Calls [onComplete] with 4 digits.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onComplete, this.enabled = true, this.message, this.error = false});
  final Future<void> Function(String pin) onComplete;
  final bool enabled;
  final String? message;
  final bool error;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  Future<void> _digit(String d) async {
    if (!widget.enabled || _pin.length >= AppLockStore.pinLength) return;
    setState(() => _pin += d);
    if (_pin.length == AppLockStore.pinLength) {
      final p = _pin;
      await widget.onComplete(p);
      if (mounted) setState(() => _pin = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget key(String label, {VoidCallback? onTap, Widget? child, Key? k}) => SizedBox(
          width: 76,
          height: 76,
          child: TextButton(
            key: k,
            style: TextButton.styleFrom(shape: const CircleBorder(), textStyle: const TextStyle(fontSize: 28)),
            onPressed: widget.enabled ? onTap : null,
            child: child ?? Text(label),
          ),
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        label: '${_pin.length} of ${AppLockStore.pinLength}',
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < AppLockStore.pinLength; i++)
            Container(
              margin: const EdgeInsets.all(8),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _pin.length ? scheme.onSurface : Colors.transparent,
                border: Border.all(color: widget.error ? scheme.error : scheme.onSurface, width: 2),
              ),
            ),
        ]),
      ),
      SizedBox(
        height: 48,
        child: Center(
          child: widget.message == null
              ? null
              : Semantics(
                  liveRegion: true,
                  child: Text(widget.message!, textAlign: TextAlign.center, style: TextStyle(color: widget.error ? scheme.error : null)),
                ),
        ),
      ),
      for (final row in [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
      ])
        Row(mainAxisSize: MainAxisSize.min, children: [for (final d in row) key(d, k: Key('pin-$d'), onTap: () => _digit(d))]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(width: 76, height: 76),
        key('0', k: const Key('pin-0'), onTap: () => _digit('0')),
        key('', k: const Key('pin-back'), onTap: () => setState(() => _pin = _pin.isEmpty ? '' : _pin.substring(0, _pin.length - 1)), child: const Icon(Icons.backspace_outlined)),
      ]),
    ]);
  }
}

/// Covers the app until fingerprint, face or PIN. Shown above the router, so whatever the
/// person was opening (an event from a notification) is still there afterwards.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});
  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String? _message;
  bool _error = false;
  int _wait = 0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _tickWait();
      await _biometric();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _biometric() async {
    final s = ref.read(appLockProvider).value?.settings;
    if (s == null || !s.biometrics || !mounted) return;
    final ok = await ref.read(biometricsProvider).authenticate(AppLocalizations.of(context).lockReason);
    if (ok && mounted) ref.read(appLockProvider.notifier).unlock();
  }

  Future<void> _tickWait() async {
    final w = await ref.read(appLockStoreProvider).waitSeconds();
    if (!mounted) return;
    setState(() => _wait = w);
    _ticker?.cancel();
    if (w > 0) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
        final left = await ref.read(appLockStoreProvider).waitSeconds();
        if (!mounted) return;
        setState(() => _wait = left);
        if (left == 0) _ticker?.cancel();
      });
    }
  }

  Future<void> _pin(String pin) async {
    final l = AppLocalizations.of(context);
    final r = await ref.read(appLockStoreProvider).checkPin(pin);
    if (!mounted) return;
    switch (r) {
      case PinResult.ok:
        ref.read(appLockProvider.notifier).unlock();
      case PinResult.wrong:
        setState(() {
          _message = l.lockWrongPin;
          _error = true;
        });
      case PinResult.wait:
        setState(() {
          _message = null;
          _error = true;
        });
        await _tickWait();
      case PinResult.signOut:
        await signOutHere(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(appLockProvider).value?.settings;
    final message = _wait > 0 ? l.lockWait(_wait) : _message;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_outline, size: 48, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(l.lockTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(s?.biometrics == true ? l.lockHintBio : l.lockHintPin, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              PinPad(onComplete: _pin, enabled: _wait == 0, message: message, error: _error || _wait > 0),
              if (s?.biometrics == true)
                TextButton.icon(key: const Key('use-biometrics'), onPressed: _biometric, icon: const Icon(Icons.fingerprint), label: Text(l.lockUseBio)),
              TextButton(key: const Key('forgot-pin'), onPressed: () => signOutHere(ref), child: Text(l.lockForgot)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// After the first sign-in: turn on the lock (biometrics + PIN), or "Not now".
class LockSetupScreen extends ConsumerStatefulWidget {
  const LockSetupScreen({super.key});
  @override
  ConsumerState<LockSetupScreen> createState() => _LockSetupScreenState();
}

class _LockSetupScreenState extends ConsumerState<LockSetupScreen> {
  bool? _bioAvailable;
  bool _choosing = true;
  bool _useBio = false;
  String? _first;
  String? _message;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    ref.read(biometricsProvider).available().then((v) {
      if (mounted) setState(() => _bioAvailable = v);
    });
  }

  Future<void> _turnOn() async {
    final l = AppLocalizations.of(context);
    var bio = false;
    if (_bioAvailable == true) bio = await ref.read(biometricsProvider).authenticate(l.lockReason);
    if (!mounted) return;
    setState(() {
      _useBio = bio;
      _choosing = false;
      _message = l.lockChoosePin;
    });
  }

  /// Back to Security when opened from there; otherwise on to the home screen.
  void _leave() => context.canPop() ? context.pop() : context.go('/home');

  Future<void> _notNow() async {
    await ref.read(appLockStoreProvider).markAsked();
    await ref.read(appLockProvider.notifier).reload(locked: false);
    if (mounted) _leave();
  }

  Future<void> _pin(String pin) async {
    final l = AppLocalizations.of(context);
    if (_first == null) {
      setState(() {
        _first = pin;
        _message = l.lockRepeatPin;
        _error = false;
      });
      return;
    }
    if (_first != pin) {
      setState(() {
        _first = null;
        _message = l.lockPinsDiffer;
        _error = true;
      });
      return;
    }
    await ref.read(appLockStoreProvider).enable(pin, biometrics: _useBio);
    await ref.read(appLockProvider.notifier).reload(locked: false);
    if (mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.lockSetupTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _choosing
                ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Icon(Icons.fingerprint, size: 72, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(_bioAvailable == false ? l.lockSetupHeadPin : l.lockSetupHead, style: t.headlineSmall, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(l.lockSetupBody, style: t.bodyLarge, textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    FilledButton(key: const Key('lock-turn-on'), onPressed: _bioAvailable == null ? null : _turnOn, child: Text(l.lockTurnOn)),
                    const SizedBox(height: 8),
                    TextButton(key: const Key('lock-not-now'), onPressed: _notNow, child: Text(l.lockNotNow)),
                  ])
                : PinPad(onComplete: _pin, message: _message, error: _error),
          ),
        ),
      ),
    );
  }
}

/// Change the PIN from Security: the current PIN first, then the new one twice.
class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});
  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  bool _verified = false;
  String? _first;
  String? _message;
  bool _error = false;

  Future<void> _pin(String pin) async {
    final l = AppLocalizations.of(context);
    final store = ref.read(appLockStoreProvider);
    if (!_verified) {
      final r = await store.checkPin(pin);
      if (!mounted) return;
      if (r == PinResult.signOut) {
        await signOutHere(ref);
        return;
      }
      setState(() {
        _verified = r == PinResult.ok;
        _message = r == PinResult.ok ? l.lockChoosePin : (r == PinResult.wait ? l.lockWaitShort : l.lockWrongPin);
        _error = r != PinResult.ok;
      });
      return;
    }
    if (_first == null) {
      setState(() {
        _first = pin;
        _message = l.lockRepeatPin;
        _error = false;
      });
      return;
    }
    if (_first != pin) {
      setState(() {
        _first = null;
        _message = l.lockPinsDiffer;
        _error = true;
      });
      return;
    }
    final s = await store.settings();
    await store.enable(pin, biometrics: s.biometrics);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.lockPinChanged)));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.securityChangePin)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: PinPad(onComplete: _pin, message: _message ?? l.lockCurrentPin, error: _error),
          ),
        ),
      ),
    );
  }
}
