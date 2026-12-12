import 'package:flutter/foundation.dart';

@immutable
class RouterStatus {
  const RouterStatus({
    required this.model,
    required this.firmware,
    required this.hardware,
    required this.uptime,
    required this.wanIp,
    required this.gateway,
    required this.lanIp,
    required this.lanSubnet,
    required this.connectionType,
    required this.internetOnline,
    required this.dnsServers,
    required this.checkedAt,
  });

  final String model;
  final String firmware;
  final String hardware;
  final Duration uptime;
  final String wanIp;
  final String gateway;
  final String lanIp;
  final String lanSubnet;
  final String connectionType;
  final bool internetOnline;
  final List<String> dnsServers;
  final DateTime checkedAt;

  RouterStatus copyWith({
    String? model,
    String? firmware,
    String? hardware,
    Duration? uptime,
    String? wanIp,
    String? gateway,
    String? lanIp,
    String? lanSubnet,
    String? connectionType,
    bool? internetOnline,
    List<String>? dnsServers,
    DateTime? checkedAt,
  }) {
    return RouterStatus(
      model: model ?? this.model,
      firmware: firmware ?? this.firmware,
      hardware: hardware ?? this.hardware,
      uptime: uptime ?? this.uptime,
      wanIp: wanIp ?? this.wanIp,
      gateway: gateway ?? this.gateway,
      lanIp: lanIp ?? this.lanIp,
      lanSubnet: lanSubnet ?? this.lanSubnet,
      connectionType: connectionType ?? this.connectionType,
      internetOnline: internetOnline ?? this.internetOnline,
      dnsServers: dnsServers ?? this.dnsServers,
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }
}
