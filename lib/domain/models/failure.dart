/// A failure that is safe to show to a person. Raw exceptions are mapped to
/// these at the data-layer boundary so stack traces never reach the UI.
enum RouterFailureKind {
  invalidAddress,
  unreachable,
  timeout,
  tls,
  unsupported,
  unexpectedResponse,
  unknown,
}

class RouterFailure implements Exception {
  const RouterFailure(this.kind, this.message, {this.detail});

  final RouterFailureKind kind;
  final String message;
  final String? detail;

  @override
  String toString() => 'RouterFailure(${kind.name}): $message';
}

String routerErrorMessage(Object error) {
  if (error is RouterFailure) return error.message;
  return 'The router did not finish the request. Try again.';
}
