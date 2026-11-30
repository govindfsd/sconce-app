import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import 'setup_platform.dart';

/// Phone services used by onboarding. Overridden in tests.
final permissionGateProvider = Provider<PermissionGate>((ref) => PlatformPermissionGate());

final setupTransportsProvider = Provider<SetupTransports>((ref) {
  final cfg = ref.watch(appConfigProvider);
  return PlatformSetupTransports(setupBase: cfg.setupUrl, useBluetooth: cfg.setupBluetooth);
});

final tempWifiProvider = Provider<TempWifiJoiner>((ref) {
  // Joining a network only makes sense for the real hub address.
  return ref.watch(appConfigProvider).setupUrl.host == '192.168.4.1' ? PlatformTempWifi() : NoopTempWifi();
});

final cameraProvisionerProvider = Provider<CameraProvisioner>((ref) {
  return ref.watch(appConfigProvider).devCameraProvisioning ? DevCameraProvisioner() : PendingCameraProvisioner();
});

/// Builds the live QR scanner. Tests replace it (no camera in tests).
typedef QrScannerBuilder = Widget Function(BuildContext context, void Function(String raw) onCode);
final qrScannerBuilderProvider = Provider<QrScannerBuilder>((ref) => throw UnimplementedError('set in app.dart'));

/// Timings, shortened in tests.
class SetupTimings {
  const SetupTimings({
    this.statusEvery = const Duration(seconds: 1),
    this.claimRetryFor = const Duration(seconds: 60),
    this.claimRetryEvery = const Duration(seconds: 3),
    this.cameraPollEvery = const Duration(seconds: 1),
    this.cameraTimeout = const Duration(minutes: 3),
  });
  final Duration statusEvery, claimRetryFor, claimRetryEvery, cameraPollEvery, cameraTimeout;
}

final setupTimingsProvider = Provider<SetupTimings>((ref) => const SetupTimings());
