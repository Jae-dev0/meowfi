import 'package:flutter/foundation.dart';

@immutable
class DhcpLease {
  const DhcpLease({
    required this.hostname,
    required this.ip,
    required this.mac,
    required this.expiresAt,
  });

  final String hostname;
  final String ip;
  final String mac;
  final DateTime expiresAt;
}
