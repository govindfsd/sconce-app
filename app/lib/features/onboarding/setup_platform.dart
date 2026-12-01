// Everything onboarding needs from the phone, behind interfaces so the flow runs against the
// mock and in tests: permissions, Bluetooth, the hub's temporary Wi-Fi, camera provisioning.
import 'dart:async';
import 'dart:io' show Platform;

import 'package:permission_handler/permission_handler.dart';
import 'package:plugin_wifi_connect/plugin_wifi_connect.dart';

import '../../data/setup/ble_setup_transport.dart';
import '../../data/setup/setup_client.dart';

enum AppPermission { camera, bluetooth, notifications, microphone, location, locationAlways }

enum PermissionResult { granted, denied, permanentlyDenied }

/// Asks for a permission at the moment it is needed (the screen explains why first).
abstract class PermissionGate {
  Future<PermissionResult> status(AppPermission p);
  Future<PermissionResult> request(AppPermission p);
  Future<void> openSettings();
}

class PlatformPermissionGate implements PermissionGate {
  List<Permission> _of(AppPermission p) => switch (p) {
        AppPermission.camera => [Permission.camera],
        // Android 12+: scan and connect; older Android: location; iOS: bluetooth.
        AppPermission.bluetooth => Platform.isIOS ? [Permission.bluetooth] : [Permission.bluetoothScan, Permission.bluetoothConnect],
        AppPermission.notifications => [Permission.notification],
        AppPermission.microphone => [Permission.microphone],
        AppPermission.location => [Permission.locationWhenInUse],
        AppPermission.locationAlways => [Permission.locationAlways],
      };

  PermissionResult _map(Iterable<PermissionStatus> all) {
    if (all.every((s) => s.isGranted || s.isLimited)) return PermissionResult.granted;
    if (all.any((s) => s.isPermanentlyDenied || s.isRestricted)) return PermissionResult.permanentlyDenied;
    return PermissionResult.denied;
  }

  @override
  Future<PermissionResult> status(AppPermission p) async => _map(await Future.wait(_of(p).map((x) => x.status)));

  @override
  Future<PermissionResult> request(AppPermission p) async => _map((await _of(p).request()).values);

  @override
  Future<void> openSettings() => openAppSettings();
}

/// Joins and leaves the hub's temporary Wi-Fi network.
abstract class TempWifiJoiner {
  /// True when the phone is on the network (the system may show its own "Join?" dialog).
  Future<bool> join(String ssid, String password);
  Future<void> leave();
}

/// iOS NEHotspotConfiguration / Android WifiNetworkSpecifier, via plugin_wifi_connect.
/// iOS needs the Hotspot Configuration capability in Xcode. Not yet tried on a phone.
class PlatformTempWifi implements TempWifiJoiner {
  @override
  Future<bool> join(String ssid, String password) async {
    try {
      return await PluginWifiConnect.connectToSecureNetwork(ssid, password, saveNetwork: false) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> leave() async {
    try {
      await PluginWifiConnect.disconnect();
    } catch (_) {}
  }
}

/// Development: the "temporary Wi-Fi" is the mock hub on the computer; nothing to join.
class NoopTempWifi implements TempWifiJoiner {
  @override
  Future<bool> join(String ssid, String password) async => true;
  @override
  Future<void> leave() async {}
}

/// Gives a camera the home Wi-Fi and where to find the hub (contract section 8).
abstract class CameraProvisioner {
  Future<void> provision({
    required CameraQr camera,
    required String ssid,
    required String password,
    required String hubId,
    required String hubCertSha256,
  });
}

/// Development: the mock hub pretends the camera joined. Production needs ESP-IDF Wi-Fi
/// provisioning over Bluetooth (security 2), which waits on firmware agreement (open item 3).
class DevCameraProvisioner implements CameraProvisioner {
  @override
  Future<void> provision({required CameraQr camera, required String ssid, required String password, required String hubId, required String hubCertSha256}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }
}

class CameraProvisioningUnavailable implements Exception {
  const CameraProvisioningUnavailable();
}

/// Placeholder for real phones until the camera firmware's provisioning is agreed.
class PendingCameraProvisioner implements CameraProvisioner {
  @override
  Future<void> provision({required CameraQr camera, required String ssid, required String password, required String hubId, required String hubCertSha256}) =>
      Future.error(const CameraProvisioningUnavailable());
}

/// The two ways to reach a hub during setup.
abstract class SetupTransports {
  /// Bluetooth; null if unavailable or not found (then offer the temporary Wi-Fi).
  Future<SetupTransport?> bluetooth(HubQr qr);

  /// HTTPS to the hub on its temporary Wi-Fi (or the mock).
  SetupTransport tempWifi();
}

class PlatformSetupTransports implements SetupTransports {
  PlatformSetupTransports({required this.setupBase, required this.useBluetooth});
  final Uri setupBase;
  final bool useBluetooth;

  @override
  Future<SetupTransport?> bluetooth(HubQr qr) async => useBluetooth ? BleSetupTransport.find(qr.hubId) : null;

  @override
  SetupTransport tempWifi() => HttpSetupTransport(setupBase);
}
