import '../../domain/models/connected_device.dart';
import '../../domain/models/dhcp_lease.dart';
import '../../domain/models/router_snapshot.dart';
import '../../domain/models/router_status.dart';
import '../../domain/models/session.dart';
import '../../domain/models/wifi_network.dart';
import '../../domain/repositories/router_client.dart';

/// In-memory router used by the "Explore with demo data" path.
///
/// Every value here is sample data. The app labels demo sessions in a
/// persistent banner, and the firmware string says "Demo build" so a
/// screenshot can never be mistaken for a real MR80X.
class DemoRouterClient implements RouterClient {
  DemoRouterClient({this.latency = const Duration(milliseconds: 280)});

  /// Allows tests to skip the simulated network wait.
  final Duration latency;

  late DateTime _bootedAt;
  late List<ConnectedDevice> _devices;
  late List<WifiNetwork> _networks;
  late List<DhcpLease> _leases;
  Session? _session;

  @override
  Future<Session> signIn(RouterCredentials credentials) async {
    await _wait();
    _seed();
    final session = Session(
      host: 'demo.local',
      username: credentials.username.isEmpty ? 'demo' : credentials.username,
      mode: SessionMode.demo,
      startedAt: DateTime.now(),
    );
    _session = session;
    return session;
  }

  @override
  Future<RouterSnapshot> loadSnapshot() async {
    await _wait();
    return _snapshot();
  }

  @override
  Future<RouterSnapshot> setDeviceBlocked(String mac, bool blocked) async {
    await _wait();
    _devices = _devices
        .map(
          (device) => device.mac == mac
              ? device.copyWith(
                  blocked: blocked,
                  online: blocked ? false : device.online,
                  lastSeen: blocked ? DateTime.now() : device.lastSeen,
                )
              : device,
        )
        .toList(growable: false);
    return _snapshot();
  }

  @override
  Future<RouterSnapshot> setNetworkEnabled(
    String networkId,
    bool enabled,
  ) async {
    await _wait();
    _networks = _networks
        .map((network) =>
            network.id == networkId ? network.copyWith(enabled: enabled) : network)
        .toList(growable: false);
    return _snapshot();
  }

  @override
  Future<RouterSnapshot> updateNetwork(WifiNetwork network) async {
    await _wait();
    _networks = _networks
        .map((existing) => existing.id == network.id ? network : existing)
        .toList(growable: false);
    return _snapshot();
  }

  @override
  Future<RouterSnapshot> reboot() async {
    await _wait();
    _bootedAt = DateTime.now();
    return _snapshot();
  }

  @override
  Future<void> close() async {
    _session = null;
  }

  RouterSnapshot _snapshot() {
    final now = DateTime.now();
    final status = RouterStatus(
      model: 'MR80X',
      firmware: 'Demo build 0.1',
      hardware: 'MR80X v1 (demo mode)',
      uptime: now.difference(_bootedAt),
      wanIp: '203.0.113.42',
      gateway: '203.0.113.1',
      lanIp: '192.168.1.1',
      lanSubnet: '255.255.255.0',
      connectionType: 'DHCP (Converge)',
      internetOnline: true,
      dnsServers: const ['1.1.1.1', '8.8.8.8'],
      checkedAt: now,
    );

    return RouterSnapshot(
      status: status,
      devices: List.unmodifiable(_devices),
      networks: List.unmodifiable(_networks),
      leases: List.unmodifiable(_leases),
    );
  }

  Future<void> _wait() {
    if (latency == Duration.zero) return Future<void>.value();
    return Future<void>.delayed(latency);
  }

  void _seed() {
    if (_session != null) return;

    final now = DateTime.now();
    _bootedAt = now.subtract(const Duration(days: 3, hours: 4, minutes: 12));

    _devices = [
      ConnectedDevice(
        name: 'Pixel 8',
        ip: '192.168.1.42',
        mac: '02:00:00:1A:2B:01',
        band: WifiBand.five,
        online: true,
        blocked: false,
        lastSeen: now,
      ),
      ConnectedDevice(
        name: 'Living room TV',
        ip: '192.168.1.51',
        mac: '02:00:00:1A:2B:02',
        band: WifiBand.five,
        online: true,
        blocked: false,
        lastSeen: now,
      ),
      ConnectedDevice(
        name: "Carl's laptop",
        ip: '192.168.1.36',
        mac: '02:00:00:1A:2B:03',
        band: WifiBand.five,
        online: true,
        blocked: false,
        lastSeen: now,
      ),
      ConnectedDevice(
        name: 'Kitchen speaker',
        ip: '192.168.1.60',
        mac: '02:00:00:1A:2B:04',
        band: WifiBand.twoPointFour,
        online: true,
        blocked: false,
        lastSeen: now,
      ),
      ConnectedDevice(
        name: 'Work phone',
        ip: '192.168.1.47',
        mac: '02:00:00:1A:2B:05',
        band: WifiBand.twoPointFour,
        online: true,
        blocked: false,
        lastSeen: now,
      ),
      ConnectedDevice(
        name: 'Front door camera',
        ip: '192.168.1.80',
        mac: '02:00:00:1A:2B:06',
        band: WifiBand.twoPointFour,
        online: true,
        blocked: false,
        lastSeen: now,
      ),
      ConnectedDevice(
        name: 'Study tablet',
        ip: '192.168.1.55',
        mac: '02:00:00:1A:2B:07',
        band: WifiBand.twoPointFour,
        online: false,
        blocked: false,
        lastSeen: now.subtract(const Duration(minutes: 25)),
      ),
      ConnectedDevice(
        name: 'Printer',
        ip: '192.168.1.70',
        mac: '02:00:00:1A:2B:08',
        band: WifiBand.twoPointFour,
        online: false,
        blocked: false,
        lastSeen: now.subtract(const Duration(days: 2, hours: 3)),
      ),
      ConnectedDevice(
        name: 'Unknown device',
        ip: '192.168.1.99',
        mac: '02:00:00:1A:2B:09',
        band: WifiBand.twoPointFour,
        online: false,
        blocked: true,
        lastSeen: now.subtract(const Duration(hours: 1, minutes: 8)),
      ),
    ];

    _networks = [
      WifiNetwork(
        id: 'main-24',
        band: WifiBand.twoPointFour,
        ssid: 'Casa Carl 2.4',
        enabled: true,
        security: WifiSecurity.wpa2Wpa3,
        password: 'demo-casa-24',
      ),
      WifiNetwork(
        id: 'main-5',
        band: WifiBand.five,
        ssid: 'Casa Carl 5G',
        enabled: true,
        security: WifiSecurity.wpa2Wpa3,
        password: 'demo-casa-5g',
      ),
      WifiNetwork(
        id: 'guest',
        band: WifiBand.twoPointFour,
        ssid: 'Casa Carl Guest',
        enabled: true,
        security: WifiSecurity.wpa2,
        password: 'demo-guest-2026',
        isGuest: true,
      ),
    ];

    _leases = [
      DhcpLease(
        hostname: 'Pixel 8',
        ip: '192.168.1.42',
        mac: '02:00:00:1A:2B:01',
        expiresAt: now.add(const Duration(hours: 11, minutes: 20)),
      ),
      DhcpLease(
        hostname: 'Living room TV',
        ip: '192.168.1.51',
        mac: '02:00:00:1A:2B:02',
        expiresAt: now.add(const Duration(hours: 10, minutes: 4)),
      ),
      DhcpLease(
        hostname: "Carl's laptop",
        ip: '192.168.1.36',
        mac: '02:00:00:1A:2B:03',
        expiresAt: now.add(const Duration(hours: 8, minutes: 41)),
      ),
      DhcpLease(
        hostname: 'Printer',
        ip: '192.168.1.70',
        mac: '02:00:00:1A:2B:08',
        expiresAt: now.add(const Duration(hours: 3, minutes: 2)),
      ),
    ];
  }
}
