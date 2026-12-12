import 'package:flutter/foundation.dart';

@immutable
class RouterCredentials {
  const RouterCredentials({required this.username, required this.password});

  final String username;
  final String password;
}

enum SessionMode { demo, live }

@immutable
class Session {
  const Session({
    required this.host,
    required this.username,
    required this.mode,
    required this.startedAt,
  });

  final String host;
  final String username;
  final SessionMode mode;
  final DateTime startedAt;

  bool get isDemo => mode == SessionMode.demo;
}
