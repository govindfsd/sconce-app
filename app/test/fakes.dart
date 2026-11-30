// Test doubles shared by data and widget tests.
import 'package:sconce/features/onboarding/setup_platform.dart';

class FakePermissionGate implements PermissionGate {
  FakePermissionGate({Map<AppPermission, PermissionResult>? initial, Map<AppPermission, PermissionResult>? onRequest})
      : current = {for (final p in AppPermission.values) p: PermissionResult.denied, ...?initial},
        answers = {for (final p in AppPermission.values) p: PermissionResult.granted, ...?onRequest};

  final Map<AppPermission, PermissionResult> current;

  /// What the person answers when asked.
  final Map<AppPermission, PermissionResult> answers;
  final requested = <AppPermission>[];

  @override
  Future<PermissionResult> status(AppPermission p) async => current[p]!;

  @override
  Future<PermissionResult> request(AppPermission p) async {
    requested.add(p);
    return current[p] = answers[p]!;
  }

  @override
  Future<void> openSettings() async {}
}
