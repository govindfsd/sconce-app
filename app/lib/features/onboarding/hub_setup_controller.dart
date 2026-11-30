// Adding a hub (docs/api-contract.md section 4.4) as one state machine. Screens only show
// the state and call these methods, so the whole flow can be tested without a phone.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/crypto/crypto.dart';
import '../../data/errors.dart';
import '../../data/models/models.dart';
import '../../data/setup/setup_client.dart';
import 'onboarding_providers.dart';
import 'setup_platform.dart';

enum HubStep { scan, findHub, tempWifi, chooseWifi, connecting, ready }

/// Why a step stopped. Each has its own plain-language message and way forward.
enum HubFailure {
  invalidCode, // QR is not a Sconce hub code
  notOurHub, // the hub could not prove it knows the sticker's code
  alreadySetUp, // hub already has an owner (setup closed)
  tempWifiFailed, // could not join or reach the hub's temporary Wi-Fi
  wrongPassword,
  networkNotFound,
  noAddress,
  noInternet,
  relayUnreachable,
  timeout,
  emailNotVerified,
  rateLimited,
  other,
}

class HubSetupState {
  const HubSetupState({
    this.step = HubStep.scan,
    this.qr,
    this.networks = const [],
    this.ssid,
    this.progress,
    this.failure,
    this.busy = false,
    this.internetPath,
    this.viaBluetooth = false,
    this.tempSsid,
    this.tempPassword,
  });

  final HubStep step;
  final HubQr? qr;
  final List<WifiNetwork> networks;
  final String? ssid;

  /// Latest hub progress state (`connecting_wifi` … `ready`), or `claiming`.
  final String? progress;
  final HubFailure? failure;
  final bool busy;
  final String? internetPath;
  final bool viaBluetooth;
  final String? tempSsid, tempPassword;

  HubSetupState copy({
    HubStep? step,
    HubQr? qr,
    List<WifiNetwork>? networks,
    String? ssid,
    String? progress,
    HubFailure? failure,
    bool clearFailure = false,
    bool? busy,
    String? internetPath,
    bool? viaBluetooth,
    String? tempSsid,
    String? tempPassword,
  }) =>
      HubSetupState(
        step: step ?? this.step,
        qr: qr ?? this.qr,
        networks: networks ?? this.networks,
        ssid: ssid ?? this.ssid,
        progress: progress ?? this.progress,
        failure: clearFailure ? null : (failure ?? this.failure),
        busy: busy ?? this.busy,
        internetPath: internetPath ?? this.internetPath,
        viaBluetooth: viaBluetooth ?? this.viaBluetooth,
        tempSsid: tempSsid ?? this.tempSsid,
        tempPassword: tempPassword ?? this.tempPassword,
      );
}

const _statusFailures = {
  'wrong_password': HubFailure.wrongPassword,
  'network_not_found': HubFailure.networkNotFound,
  'no_address': HubFailure.noAddress,
  'no_internet': HubFailure.noInternet,
  'relay_unreachable': HubFailure.relayUnreachable,
  'timeout': HubFailure.timeout,
};

class HubSetupController extends Notifier<HubSetupState> {
  /// Updates state unless setup was closed meanwhile (results can arrive after dispose).
  set _s(HubSetupState v) {
    if (ref.mounted) state = v;
  }

  SetupSession? _session;
  SetupTransport? _transport;
  /// Set while the phone is on the hub's temporary Wi-Fi, so cleanup can leave it
  /// without touching providers (cleanup also runs on dispose).
  TempWifiJoiner? _joinedVia;
  String? _password;
  bool _hidden = false;

  @override
  HubSetupState build() {
    ref.onDispose(_cleanup);
    return const HubSetupState();
  }

  Future<void> _cleanup() async {
    await _transport?.close();
    _transport = null;
    final j = _joinedVia;
    _joinedVia = null;
    await j?.leave();
  }

  /// A QR code (or typed code) was read.
  void scanned(String raw) {
    final qr = HubQr.parse(raw);
    if (qr == null) {
      _s = state.copy(failure: HubFailure.invalidCode);
      return;
    }
    _s = HubSetupState(step: HubStep.findHub, qr: qr);
  }

  /// Typed-in fallback: hub ID and the code printed under the QR.
  void typed(String hubId, String code) =>
      scanned('sconce://hub?v=1&id=${Uri.encodeQueryComponent(hubId.trim().toUpperCase())}&c=${code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase()}');

  /// Looks for the hub over Bluetooth. If Bluetooth is off, refused or the hub is not found,
  /// moves to the temporary Wi-Fi step instead of failing.
  Future<void> findHub({required bool bluetoothAllowed}) async {
    final qr = state.qr!;
    _s = state.copy(busy: true, clearFailure: true);
    final t = bluetoothAllowed ? await ref.read(setupTransportsProvider).bluetooth(qr) : null;
    if (t == null) {
      await _offerTempWifi();
      return;
    }
    _s = state.copy(viaBluetooth: true);
    if (!await _handshake(t)) await _offerTempWifi();
  }

  Future<void> _offerTempWifi() async {
    final qr = state.qr!;
    _s = state.copy(
      step: HubStep.tempWifi,
      busy: false,
      viaBluetooth: false,
      tempSsid: softApSsid(qr.hubId),
      tempPassword: await softApPassword(qr.claimCode, qr.hubId),
    );
  }

  /// Joins the hub's temporary Wi-Fi and talks to it there.
  Future<void> useTempWifi() async {
    _s = state.copy(busy: true, clearFailure: true);
    final joiner = ref.read(tempWifiProvider);
    final joined = await joiner.join(state.tempSsid!, state.tempPassword!);
    if (!ref.mounted) return;
    if (!joined) {
      _s = state.copy(busy: false, failure: HubFailure.tempWifiFailed);
      return;
    }
    _joinedVia = joiner;
    if (!await _handshake(ref.read(setupTransportsProvider).tempWifi())) {
      _s = state.copy(busy: false, failure: state.failure ?? HubFailure.tempWifiFailed);
    }
  }

  /// Proves the hub is the one on the sticker, then lists networks. Returns false on a
  /// transport failure (the caller decides the fallback); sets [failure] on a hard stop.
  Future<bool> _handshake(SetupTransport t) async {
    await _transport?.close();
    _transport = t;
    final session = SetupSession(state.qr!, t);
    try {
      await session.handshake();
      _session = session;
      final nets = await session.networks();
      _s = state.copy(step: HubStep.chooseWifi, networks: nets, busy: false, clearFailure: true);
      return true;
    } on NotOurHubError {
      _s = state.copy(busy: false, failure: HubFailure.notOurHub);
      return true; // hard stop, no fallback
    } on ApiError catch (e) {
      if (e.code == 'SETUP_CLOSED') {
        _s = state.copy(busy: false, failure: HubFailure.alreadySetUp);
        return true;
      }
      if (e.code == 'RATE_LIMITED') {
        _s = state.copy(busy: false, failure: HubFailure.rateLimited);
        return true;
      }
      if (e.code == ApiError.pinMismatch) {
        _s = state.copy(busy: false, failure: HubFailure.notOurHub);
        return true;
      }
      return false;
    }
  }

  Future<void> refreshNetworks() async {
    final s = _session;
    if (s == null) return;
    try {
      _s = state.copy(networks: await s.networks());
    } on ApiError {
      // Keep the old list; the hub may be busy scanning.
    }
  }

  /// Sends the home Wi-Fi details and follows the hub until it is online and claimed.
  Future<void> connect({required String ssid, required String password, bool hidden = false}) async {
    final session = _session!;
    _password = password;
    _hidden = hidden;
    _s = state.copy(step: HubStep.connecting, ssid: ssid, progress: 'connecting_wifi', busy: true, clearFailure: true);
    try {
      await session.sendWifi(ssid: ssid, password: password, hidden: hidden);
    } on ApiError catch (e) {
      _s = state.copy(busy: false, failure: e.code == 'CONFLICT' ? null : HubFailure.other);
      if (e.code != 'CONFLICT') return;
    }
    final timings = ref.read(setupTimingsProvider);
    SetupStatus? last;
    try {
      await for (final s in session.watch(every: timings.statusEvery)) {
        last = s;
        if (!s.isDone) _s = state.copy(progress: s.state);
      }
    } on ApiError {
      _s = state.copy(busy: false, failure: HubFailure.tempWifiFailed);
      return;
    }
    if (last == null || !last.isReady) {
      _s = state.copy(busy: false, failure: _statusFailures[last?.state] ?? HubFailure.other);
      return;
    }
    _s = state.copy(internetPath: last.internetPath);
    await _claim(last.setupNonce!);
  }

  /// Tries the same Wi-Fi details again (after "no internet" or "cannot reach Sconce").
  Future<void> retryConnect() => connect(ssid: state.ssid!, password: _password ?? '', hidden: _hidden);

  /// Back to the network list (after a wrong password or unknown network).
  void changeWifi() => _s = state.copy(step: HubStep.chooseWifi, clearFailure: true, busy: false);

  Future<void> _claim(List<int> nonce) async {
    _s = state.copy(progress: 'claiming');
    // The phone is leaving the hub's Wi-Fi and the hub may still be reaching the relay.
    await _cleanup();
    final relay = ref.read(relayApiProvider);
    final timings = ref.read(setupTimingsProvider);
    final qr = state.qr!;
    final end = DateTime.now().add(timings.claimRetryFor);
    while (true) {
      try {
        await relay.claim(hubId: qr.hubId, claimCode: qr.claimCode, setupNonce: nonce, name: 'Home');
        await ref.read(pinStoreProvider).set(qr.hubId, _session!.certSha256!);
        _s = state.copy(step: HubStep.ready, busy: false, progress: 'ready');
        return;
      } on ApiError catch (e) {
        final transient = e.isOffline;
        if (transient && DateTime.now().isBefore(end)) {
          await Future<void>.delayed(timings.claimRetryEvery);
          continue;
        }
        _s = state.copy(
          busy: false,
          failure: switch (e.code) {
            'HUB_ALREADY_OWNED' => HubFailure.alreadySetUp,
            'CLAIM_CODE_INVALID' => HubFailure.notOurHub,
            'EMAIL_NOT_VERIFIED' => HubFailure.emailNotVerified,
            'RATE_LIMITED' => HubFailure.rateLimited,
            _ => transient ? HubFailure.relayUnreachable : HubFailure.other,
          },
        );
        return;
      }
    }
  }

  /// Names the home and finishes. Returns the hub ID for the next step (adding a camera).
  Future<String> finish(String name) async {
    final hubId = state.qr!.hubId;
    final clean = name.trim().isEmpty ? 'Home' : name.trim();
    _s = state.copy(busy: true);
    try {
      await ref.read(relayApiProvider).renameHub(hubId, clean);
      ref.invalidate(myHubsProvider);
      final client = await ref.read(hubClientProvider(hubId).future);
      await client.rename(clean);
    } on ApiError {
      // The name can be changed later in settings; never block setup on it.
    } finally {
      _s = state.copy(busy: false);
    }
    return hubId;
  }
}

final hubSetupProvider = NotifierProvider.autoDispose<HubSetupController, HubSetupState>(HubSetupController.new);
