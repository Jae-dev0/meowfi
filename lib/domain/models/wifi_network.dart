import 'package:flutter/foundation.dart';

enum WifiBand { twoPointFour, five }

extension WifiBandLabel on WifiBand {
  String get label => switch (this) {
        WifiBand.twoPointFour => '2.4 GHz',
        WifiBand.five => '5 GHz',
      };
}

enum WifiSecurity { wpa2Wpa3, wpa2, wpa3, open }

extension WifiSecurityLabel on WifiSecurity {
  String get label => switch (this) {
        WifiSecurity.wpa2Wpa3 => 'WPA2/WPA3 Personal',
        WifiSecurity.wpa2 => 'WPA2 Personal',
        WifiSecurity.wpa3 => 'WPA3 Personal',
        WifiSecurity.open => 'Open (no password)',
      };

  String get shortLabel => switch (this) {
        WifiSecurity.wpa2Wpa3 => 'WPA2/WPA3',
        WifiSecurity.wpa2 => 'WPA2',
        WifiSecurity.wpa3 => 'WPA3',
        WifiSecurity.open => 'Open',
      };

  bool get requiresPassword => this != WifiSecurity.open;
}

@immutable
class WifiNetwork {
  const WifiNetwork({
    required this.id,
    required this.band,
    required this.ssid,
    required this.enabled,
    required this.security,
    required this.password,
    this.isGuest = false,
  });

  /// Stable identifier used by the repository, not the SSID.
  final String id;
  final WifiBand band;
  final String ssid;
  final bool enabled;
  final WifiSecurity security;
  final String password;
  final bool isGuest;

  bool get isSecured => security != WifiSecurity.open;

  WifiNetwork copyWith({
    String? id,
    WifiBand? band,
    String? ssid,
    bool? enabled,
    WifiSecurity? security,
    String? password,
    bool? isGuest,
  }) {
    return WifiNetwork(
      id: id ?? this.id,
      band: band ?? this.band,
      ssid: ssid ?? this.ssid,
      enabled: enabled ?? this.enabled,
      security: security ?? this.security,
      password: password ?? this.password,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WifiNetwork &&
        other.id == id &&
        other.band == band &&
        other.ssid == ssid &&
        other.enabled == enabled &&
        other.security == security &&
        other.password == password &&
        other.isGuest == isGuest;
  }

  @override
  int get hashCode =>
      Object.hash(id, band, ssid, enabled, security, password, isGuest);
}
