import 'package:flutter/foundation.dart';

import 'wifi_network.dart';

@immutable
class ConnectedDevice {
  const ConnectedDevice({
    required this.name,
    required this.ip,
    required this.mac,
    required this.band,
    required this.online,
    required this.blocked,
    required this.lastSeen,
  });

  final String name;
  final String ip;
  final String mac;
  final WifiBand band;
  final bool online;
  final bool blocked;
  final DateTime lastSeen;

  ConnectedDevice copyWith({
    String? name,
    String? ip,
    String? mac,
    WifiBand? band,
    bool? online,
    bool? blocked,
    DateTime? lastSeen,
  }) {
    return ConnectedDevice(
      name: name ?? this.name,
      ip: ip ?? this.ip,
      mac: mac ?? this.mac,
      band: band ?? this.band,
      online: online ?? this.online,
      blocked: blocked ?? this.blocked,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
