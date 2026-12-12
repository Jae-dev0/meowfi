import 'dart:async';
import 'dart:io';

import '../../domain/models/failure.dart';
import '../../domain/models/router_snapshot.dart';
import '../../domain/models/session.dart';
import '../../domain/models/wifi_network.dart';
import '../../domain/repositories/router_client.dart';

class RouterProbe {
  const RouterProbe({
    required this.uri,
    required this.statusCode,
    required this.latency,
    this.location,
  });

  final Uri uri;
  final int statusCode;
  final Duration latency;
  final String? location;

  String get summary {
    if (statusCode >= 200 && statusCode < 400) {
      return 'The router answered at ${uri.toString()} with HTTP $statusCode.';
    }
    if (statusCode == 401 || statusCode == 403) {
      return 'The router answered at ${uri.toString()} and asked for admin sign-in (HTTP $statusCode).';
    }
    return 'The router answered at ${uri.toString()} with HTTP $statusCode.';
  }
}

/// A conservative adapter for the first milestone.
///
/// It can prove that the router is reachable, and nothing else. MR80X command
/// mapping requires the hardware and firmware inspection described in phase 1
/// of the development plan. Every mutation is deliberately refused instead of
/// pretending to work.
class HttpRouterClient implements RouterClient {
  HttpRouterClient({
    required this.baseUri,
    this.timeout = const Duration(seconds: 6),
  });

  final Uri baseUri;
  final Duration timeout;

  Future<RouterProbe> probe() async {
    final stopwatch = Stopwatch()..start();
    final client = HttpClient()..connectionTimeout = timeout;

    try {
      final request = await client.getUrl(baseUri).timeout(timeout);
      request.headers
        ..set(HttpHeaders.userAgentHeader, 'MercusysManager/0.1')
        ..set(HttpHeaders.acceptHeader, 'text/html,application/json');
      final response = await request.close().timeout(timeout);
      final statusCode = response.statusCode;
      final location = response.headers.value(HttpHeaders.locationHeader);
      await response.drain().timeout(timeout);
      stopwatch.stop();

      return RouterProbe(
        uri: baseUri,
        statusCode: statusCode,
        latency: stopwatch.elapsed,
        location: location,
      );
    } on TimeoutException {
      throw RouterFailure(
        RouterFailureKind.timeout,
        'No answer from ${baseUri.host} after ${timeout.inSeconds} seconds. '
        'Check that you are on the home network and that the address is right.',
      );
    } on SocketException catch (error) {
      throw RouterFailure(
        RouterFailureKind.unreachable,
        'Could not reach ${baseUri.host}. Check the address and that the phone '
        'is on the same network as the router.',
        detail: error.message,
      );
    } on HandshakeException catch (error) {
      throw RouterFailure(
        RouterFailureKind.tls,
        'The secure connection to ${baseUri.host} failed. The router may use '
        'a certificate this app does not trust.',
        detail: error.message,
      );
    } on HttpException catch (error) {
      throw RouterFailure(
        RouterFailureKind.unexpectedResponse,
        'The router did not return a normal web response.',
        detail: error.message,
      );
    } on FormatException catch (error) {
      throw RouterFailure(
        RouterFailureKind.invalidAddress,
        'That address could not be read. Use an address like 192.168.1.1.',
        detail: error.message,
      );
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<RouterSnapshot> loadSnapshot() {
    throw _unsupported();
  }

  @override
  Future<Session> signIn(RouterCredentials credentials) {
    throw _unsupported();
  }

  @override
  Future<RouterSnapshot> reboot() {
    throw _unsupported();
  }

  @override
  Future<RouterSnapshot> setDeviceBlocked(String mac, bool blocked) {
    throw _unsupported();
  }

  @override
  Future<RouterSnapshot> setNetworkEnabled(String networkId, bool enabled) {
    throw _unsupported();
  }

  @override
  Future<RouterSnapshot> updateNetwork(WifiNetwork network) {
    throw _unsupported();
  }

  @override
  Future<void> close() async {}

  RouterFailure _unsupported() {
    return const RouterFailure(
      RouterFailureKind.unsupported,
      'This build can check whether the MR80X answers, but its management API '
      'is not mapped yet. No router setting was changed.',
    );
  }
}
