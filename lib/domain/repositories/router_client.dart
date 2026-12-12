import '../models/router_snapshot.dart';
import '../models/session.dart';
import '../models/wifi_network.dart';

/// The boundary between the app and a router. Implementations must only
/// expose operations that have been verified against real firmware.
abstract interface class RouterClient {
  Future<Session> signIn(RouterCredentials credentials);

  Future<RouterSnapshot> loadSnapshot();

  Future<RouterSnapshot> setDeviceBlocked(String mac, bool blocked);

  Future<RouterSnapshot> setNetworkEnabled(String networkId, bool enabled);

  Future<RouterSnapshot> updateNetwork(WifiNetwork network);

  Future<RouterSnapshot> reboot();

  Future<void> close();
}
