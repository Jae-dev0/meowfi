import 'package:mercusys_manager/core/ui.dart';

import '../core/utils/router_address.dart';
import '../data/demo/demo_router_client.dart';
import '../data/http/http_router_client.dart';
import '../domain/models/connected_device.dart';
import '../domain/models/failure.dart';
import '../domain/models/router_snapshot.dart';
import '../domain/models/session.dart';
import '../domain/models/wifi_network.dart';
import '../domain/repositories/router_client.dart';

enum ConnectStatus { connected, reachableOnly }

class ConnectResult {
  const ConnectResult._(this.status, this.message);

  const ConnectResult.connected()
      : this._(ConnectStatus.connected, 'Demo session started.');

  const ConnectResult.reachableOnly(String message)
      : this._(ConnectStatus.reachableOnly, message);

  final ConnectStatus status;
  final String message;
}

class AppController extends ChangeNotifier {
  Session? _session;
  RouterSnapshot? _snapshot;
  RouterClient? _client;
  RouterFailure? _loadError;
  ThemeMode _themeMode = ThemeMode.system;
  bool _connecting = false;
  bool _refreshing = false;

  Session? get session => _session;
  RouterSnapshot? get snapshot => _snapshot;
  RouterFailure? get loadError => _loadError;
  ThemeMode get themeMode => _themeMode;
  bool get connecting => _connecting;
  bool get refreshing => _refreshing;
  bool get hasSession => _session != null;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Starts a demo session. The demo is the only fully interactive path in
  /// this build because the MR80X command API is not mapped yet.
  Future<void> startDemo() async {
    if (_connecting) return;
    _connecting = true;
    notifyListeners();

    try {
      final client = DemoRouterClient();
      final session = await client.signIn(
        const RouterCredentials(username: 'demo', password: ''),
      );
      final snapshot = await client.loadSnapshot();
      await _client?.close();
      _client = client;
      _session = session;
      _snapshot = snapshot;
      _loadError = null;
    } finally {
      _connecting = false;
      notifyListeners();
    }
  }

  /// Checks whether something answers at the address. This does not sign in.
  Future<ConnectResult> checkRouter(String address) async {
    final uri = parseRouterAddress(address);
    final client = HttpRouterClient(baseUri: uri);
    try {
      final probe = await client.probe();
      final latency = probe.latency.inMilliseconds;
      final message = switch (probe.statusCode) {
        >= 200 && < 400 =>
          '${probe.summary} Reachability works. This build does not sign in or '
              'change settings; the firmware API is still unmapped. Answer time: '
              '${latency}ms.',
        401 || 403 =>
          '${probe.summary} The admin page is protected, which is expected. '
              'Sign-in and command mapping are not implemented in this build.',
        _ =>
          '${probe.summary} The management page may be disabled or on a '
              'different address. No settings were changed.',
      };
      return ConnectResult.reachableOnly(message);
    } finally {
      await client.close();
    }
  }

  Future<void> refresh() async {
    final client = _client;
    if (client == null || _refreshing) return;

    _refreshing = true;
    _loadError = null;
    notifyListeners();

    try {
      _snapshot = await client.loadSnapshot();
    } catch (error) {
      _loadError = _asFailure(error);
    } finally {
      _refreshing = false;
      notifyListeners();
    }
  }

  Future<void> setDeviceBlocked(ConnectedDevice device, bool blocked) async {
    await _mutate((client) => client.setDeviceBlocked(device.mac, blocked));
  }

  Future<void> setNetworkEnabled(WifiNetwork network, bool enabled) async {
    await _mutate((client) => client.setNetworkEnabled(network.id, enabled));
  }

  Future<void> updateNetwork(WifiNetwork network) async {
    await _mutate((client) => client.updateNetwork(network));
  }

  Future<void> reboot() async {
    await _mutate((client) => client.reboot());
  }

  Future<void> _mutate(
    Future<RouterSnapshot> Function(RouterClient client) run,
  ) async {
    final client = _client;
    if (client == null) {
      throw const RouterFailure(
        RouterFailureKind.unknown,
        'There is no router session. Connect again.',
      );
    }

    try {
      _snapshot = await run(client);
      _loadError = null;
      notifyListeners();
    } catch (error) {
      final failure = _asFailure(error);
      _loadError = failure;
      notifyListeners();
      throw failure;
    }
  }

  Future<void> signOut() async {
    final client = _client;
    _client = null;
    _session = null;
    _snapshot = null;
    _loadError = null;
    notifyListeners();
    await client?.close();
  }

  RouterFailure _asFailure(Object error) {
    if (error is RouterFailure) return error;
    return const RouterFailure(
      RouterFailureKind.unknown,
      'The router did not finish the request. Try again.',
    );
  }

  @override
  void dispose() {
    _client?.close();
    super.dispose();
  }
}
