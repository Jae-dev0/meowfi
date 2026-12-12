import 'package:flutter/foundation.dart';

import 'connected_device.dart';
import 'dhcp_lease.dart';
import 'router_status.dart';
import 'wifi_network.dart';

@immutable
class RouterSnapshot {
  const RouterSnapshot({
    required this.status,
    required this.devices,
    required this.networks,
    required this.leases,
  });

  final RouterStatus status;
  final List<ConnectedDevice> devices;
  final List<WifiNetwork> networks;
  final List<DhcpLease> leases;

  List<ConnectedDevice> get onlineDevices =>
      devices.where((device) => device.online).toList(growable: false);

  List<ConnectedDevice> get blockedDevices =>
      devices.where((device) => device.blocked).toList(growable: false);

  int get onlineCount => onlineDevices.length;

  WifiNetwork? networkFor(WifiBand band) {
    for (final network in networks) {
      if (!network.isGuest && network.band == band) return network;
    }
    return null;
  }

  WifiNetwork? get guestNetwork {
    for (final network in networks) {
      if (network.isGuest) return network;
    }
    return null;
  }

  RouterSnapshot copyWith({
    RouterStatus? status,
    List<ConnectedDevice>? devices,
    List<WifiNetwork>? networks,
    List<DhcpLease>? leases,
  }) {
    return RouterSnapshot(
      status: status ?? this.status,
      devices: devices ?? this.devices,
      networks: networks ?? this.networks,
      leases: leases ?? this.leases,
    );
  }
}
