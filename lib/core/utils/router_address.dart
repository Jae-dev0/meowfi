import '../../domain/models/failure.dart';

/// Turns what a person types into a base URI for the router.
///
/// The app talks to a device on the local network, so a bare address defaults
/// to HTTP. Paths, queries, and embedded credentials are rejected rather than
/// silently dropped.
Uri parseRouterAddress(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    throw const RouterFailure(
      RouterFailureKind.invalidAddress,
      'Enter the router address, for example 192.168.1.1.',
    );
  }

  final candidate = trimmed.contains('://') ? trimmed : 'http://$trimmed';
  final uri = Uri.tryParse(candidate);
  if (uri == null || uri.host.isEmpty) {
    throw const RouterFailure(
      RouterFailureKind.invalidAddress,
      'That address is not valid. Use an address like 192.168.1.1.',
    );
  }
  if (uri.scheme != 'http' && uri.scheme != 'https') {
    throw const RouterFailure(
      RouterFailureKind.invalidAddress,
      'Use an http:// or https:// address.',
    );
  }
  if (uri.userInfo.isNotEmpty) {
    throw const RouterFailure(
      RouterFailureKind.invalidAddress,
      'Remove the username or password from the address.',
    );
  }
  if (uri.path.isNotEmpty && uri.path != '/') {
    throw const RouterFailure(
      RouterFailureKind.invalidAddress,
      'Use only the router address, without a page path.',
    );
  }

  return uri.replace(path: '', query: null, fragment: null);
}
