// Adding a camera (docs/api-contract.md section 8): scan, adopt, provision, wait until the hub
// sees it, name it, aim it, and (first camera only) ask for notifications.
import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/errors.dart';
import '../../data/hub/hub_client.dart';
import '../../data/models/models.dart';
import '../../data/setup/setup_client.dart';
import '../notifications/push.dart';
import 'onboarding_providers.dart';
import 'setup_platform.dart';

enum CameraStep { scan, settingUp, name, aim, notify, done }

enum CameraFailure {
  invalidCode,
  wrongCode, // adoption key does not match
  hubFull,
  alreadyAdded,
  wrongWifiPassword,
  hubNotFound,
  timeout,
  provisioningUnavailable,
  hubOffline,
  forbidden,
  other,
}

class CameraSetupState {
  const CameraSetupState({
    this.step = CameraStep.scan,
    this.camera,
    this.progress,
    this.failure,
    this.busy = false,
    this.firstCamera = false,
  });
  final CameraStep step;
  final Camera? camera;

  /// `provisioning`, then the hub's setupState: `waiting_for_camera`, `connecting`, `online`.
  final String? progress;
  final CameraFailure? failure;
  final bool busy;
  final bool firstCamera;

  CameraSetupState copy({CameraStep? step, Camera? camera, String? progress, CameraFailure? failure, bool clearFailure = false, bool? busy, bool? firstCamera}) =>
      CameraSetupState(
        step: step ?? this.step,
        camera: camera ?? this.camera,
        progress: progress ?? this.progress,
        failure: clearFailure ? null : (failure ?? this.failure),
        busy: busy ?? this.busy,
        firstCamera: firstCamera ?? this.firstCamera,
      );
}

/// Suggested place for the next camera, in the order most homes add them.
(String place, String name) suggestedPlace(List<Camera> existing) {
  const order = [('front_door', 'Front door'), ('gate', 'Gate'), ('garden', 'Garden')];
  for (final p in order) {
    if (!existing.any((c) => c.place == p.$1)) return p;
  }
  return ('custom', 'Camera ${existing.length + 1}');
}

class CameraSetupController extends Notifier<CameraSetupState> {
  /// Updates state unless setup was closed meanwhile (results can arrive after dispose).
  set _s(CameraSetupState v) {
    if (ref.mounted) state = v;
  }

  CameraSetupController(this.hubId);
  final String hubId;
  CameraQr? _qr;

  @override
  CameraSetupState build() => const CameraSetupState();

  Future<HubClient> get _client => ref.read(hubClientProvider(hubId).future);

  void typed(String cameraId, String key) =>
      scanned('sconce://cam?v=1&id=${Uri.encodeQueryComponent(cameraId.trim().toUpperCase())}&k=${key.replaceAll(RegExp(r'[\s-]'), '').toUpperCase()}');

  /// A camera QR was read: adopt it on the hub, then set it up.
  Future<void> scanned(String raw) async {
    final qr = CameraQr.parse(raw);
    if (qr == null) {
      _s = state.copy(failure: CameraFailure.invalidCode);
      return;
    }
    _qr = qr;
    _s = state.copy(busy: true, clearFailure: true);
    try {
      final client = await _client;
      final existing = await client.cameras();
      final already = existing.where((c) => c.id == qr.cameraId).firstOrNull;
      if (already != null && already.online) {
        // Scanned a camera that is already working: just go to naming.
        _s = state.copy(step: CameraStep.name, camera: already, busy: false, firstCamera: existing.length == 1);
        return;
      }
      final (place, name) = suggestedPlace(existing);
      final cam = already ?? await client.adopt(cameraId: qr.cameraId, adoptionKey: qr.adoptionKey, name: name, place: place);
      _s = state.copy(step: CameraStep.settingUp, camera: cam, progress: 'provisioning', firstCamera: existing.isEmpty);
      await _provisionAndWait(client);
    } on ApiError catch (e) {
      _s = state.copy(busy: false, failure: _apiFailure(e));
    }
  }

  CameraFailure _apiFailure(ApiError e) => switch (e.code) {
        'ADOPTION_KEY_INVALID' => CameraFailure.wrongCode,
        'CAMERA_LIMIT' => CameraFailure.hubFull,
        'CONFLICT' => CameraFailure.alreadyAdded,
        'FORBIDDEN' => CameraFailure.forbidden,
        _ when e.isOffline => CameraFailure.hubOffline,
        _ => CameraFailure.other,
      };

  Future<void> _provisionAndWait(HubClient client) async {
    final cam = state.camera!;
    try {
      final wifi = await client.wifiForCameraSetup();
      final pin = await ref.read(pinStoreProvider).get(hubId) ?? '';
      await ref.read(cameraProvisionerProvider).provision(camera: _qr!, ssid: wifi.ssid, password: wifi.password, hubId: hubId, hubCertSha256: pin);
    } on CameraProvisioningUnavailable {
      _s = state.copy(busy: false, failure: CameraFailure.provisioningUnavailable);
      return;
    } on ApiError catch (e) {
      _s = state.copy(busy: false, failure: _apiFailure(e));
      return;
    }
    final t = ref.read(setupTimingsProvider);
    final end = DateTime.now().add(t.cameraTimeout);
    while (DateTime.now().isBefore(end)) {
      try {
        final c = await client.camera(cam.id);
        _s = state.copy(camera: c, progress: c.setupState);
        if (c.setupState == 'online' && c.online) {
          _s = state.copy(step: CameraStep.name, busy: false);
          return;
        }
        if (c.setupState == 'failed') {
          _s = state.copy(
            busy: false,
            failure: switch (c.setupError) {
              'wrong_wifi_password' => CameraFailure.wrongWifiPassword,
              'hub_not_found' => CameraFailure.hubNotFound,
              'adoption_key_mismatch' => CameraFailure.wrongCode,
              'timeout' => CameraFailure.timeout,
              _ => CameraFailure.other,
            },
          );
          return;
        }
      } on ApiError catch (e) {
        if (!e.isOffline) {
          _s = state.copy(busy: false, failure: _apiFailure(e));
          return;
        }
      }
      await Future<void>.delayed(t.cameraPollEvery);
    }
    _s = state.copy(busy: false, failure: CameraFailure.timeout);
  }

  /// Try provisioning again (after a timeout or a wrong Wi-Fi password at the hub).
  Future<void> retry() async {
    if (state.camera == null || _qr == null) {
      _s = const CameraSetupState();
      return;
    }
    _s = state.copy(busy: true, clearFailure: true, progress: 'provisioning');
    await _provisionAndWait(await _client);
  }

  void restart() => _s = const CameraSetupState();

  Future<void> saveName({required String name, required String place, String? placeLabel}) async {
    _s = state.copy(busy: true, clearFailure: true);
    try {
      final c = await (await _client).updateCamera(state.camera!.id, name: name.trim(), place: place, placeLabel: place == 'custom' ? placeLabel?.trim() : null);
      _s = state.copy(step: CameraStep.aim, camera: c, busy: false);
    } on ApiError catch (e) {
      _s = state.copy(busy: false, failure: _apiFailure(e));
    }
  }

  /// Done aiming. The first camera asks for notifications if they are not allowed yet.
  Future<void> aimed() async {
    if (state.firstCamera) {
      final p = await ref.read(permissionGateProvider).status(AppPermission.notifications);
      if (p != PermissionResult.granted) {
        _s = state.copy(step: CameraStep.notify);
        return;
      }
      await _registerForPush();
    }
    _s = state.copy(step: CameraStep.done);
  }

  /// Answer from the "Get alerts" screen.
  Future<void> notifications({required bool allow}) async {
    if (allow) {
      final r = await ref.read(permissionGateProvider).request(AppPermission.notifications);
      if (r == PermissionResult.granted) await _registerForPush();
    }
    _s = state.copy(step: CameraStep.done);
  }

  /// Registers this phone for pushes, right after notifications were allowed (the app also
  /// registers at every start). The token comes from the push receiver: FCM, or the mock's.
  Future<void> _registerForPush() async {
    try {
      final id = ref.read(installIdProvider);
      await ref.read(relayApiProvider).registerDevice(deviceId: id, fcmToken: await ref.read(pushReceiverProvider).token(id), platform: _platform());
    } catch (_) {
      // Registration is retried at every app start; never block setup on it.
    }
  }

  static String _platform() {
    try {
      return Platform.isIOS ? 'ios' : 'android';
    } catch (_) {
      return 'android';
    }
  }
}

final cameraSetupProvider = NotifierProvider.autoDispose.family<CameraSetupController, CameraSetupState, String>(CameraSetupController.new);
