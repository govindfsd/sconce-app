// Finds hubs on the home network by mDNS (docs/api-contract.md section 3).
import 'dart:async';

import 'package:bonsoir/bonsoir.dart';

import 'hub_connection.dart';

/// Browses `_sconce._tcp` and matches the TXT `id` to the hub ID.
/// iOS: Info.plist must list `_sconce._tcp` under NSBonjourServices and explain local
/// network use in NSLocalNetworkUsageDescription.
class MdnsDiscovery implements HubDiscovery {
  @override
  Future<LocalAddress?> find(String hubId, {Duration timeout = const Duration(seconds: 2)}) async {
    final discovery = BonsoirDiscovery(type: '_sconce._tcp', printLogs: false);
    final found = Completer<LocalAddress?>();
    StreamSubscription<BonsoirDiscoveryEvent>? sub;
    try {
      await discovery.initialize();
      sub = discovery.eventStream?.listen((event) {
        switch (event) {
          case BonsoirDiscoveryServiceFoundEvent(:final service):
            if (service.attributes['id'] == hubId) discovery.serviceResolver.resolveService(service);
          case BonsoirDiscoveryServiceResolvedEvent(:final service):
            final host = service.hostAddresses.firstWhere((a) => !a.contains(':'), orElse: () => '');
            if (service.attributes['id'] == hubId && host.isNotEmpty && !found.isCompleted) {
              found.complete(LocalAddress(host, service.port));
            }
          default:
            break;
        }
      });
      await discovery.start();
      return await found.future.timeout(timeout, onTimeout: () => null);
    } catch (_) {
      return null; // mDNS unavailable (permission refused, no Wi-Fi): fall back to the relay.
    } finally {
      await sub?.cancel();
      try {
        await discovery.stop();
      } catch (_) {}
    }
  }
}

/// Tries fixed addresses first (emulators cannot see the host's mDNS), then mDNS.
class CombinedDiscovery implements HubDiscovery {
  CombinedDiscovery(this.fixed, this.mdns);
  final Map<String, LocalAddress> fixed;
  final HubDiscovery? mdns;

  @override
  Future<LocalAddress?> find(String hubId, {Duration timeout = const Duration(seconds: 2)}) async =>
      fixed[hubId] ?? await mdns?.find(hubId, timeout: timeout);
}
