import 'package:flutter_test/flutter_test.dart';
import 'package:mercusys_manager/core/utils/router_address.dart';
import 'package:mercusys_manager/domain/models/failure.dart';

void main() {
  test('bare addresses default to http and drop a trailing slash', () {
    final uri = parseRouterAddress('192.168.1.1');
    expect(uri.scheme, 'http');
    expect(uri.host, '192.168.1.1');
    expect(uri.toString(), 'http://192.168.1.1');
  });

  test('https addresses keep their scheme', () {
    final uri = parseRouterAddress('https://mwlogin.net/');
    expect(uri.scheme, 'https');
    expect(uri.host, 'mwlogin.net');
  });

  test('a page path is rejected instead of silently dropped', () {
    expect(
      () => parseRouterAddress('192.168.1.1/admin'),
      throwsA(
        isA<RouterFailure>().having(
          (failure) => failure.kind,
          'kind',
          RouterFailureKind.invalidAddress,
        ),
      ),
    );
  });

  test('embedded credentials are rejected', () {
    expect(
      () => parseRouterAddress('http://admin:secret@192.168.1.1'),
      throwsA(isA<RouterFailure>()),
    );
  });
}
