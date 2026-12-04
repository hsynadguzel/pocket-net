/// Authentication configuration attached to an [HttpRequestEntity].
sealed class AuthConfig {
  const AuthConfig();

  String get typeKey;
}

/// No authentication header is injected.
final class NoAuth extends AuthConfig {
  const NoAuth();

  @override
  String get typeKey => 'none';

  @override
  bool operator ==(Object other) => other is NoAuth;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// Injects an `Authorization: Bearer <token>` header.
final class BearerAuth extends AuthConfig {
  const BearerAuth({required this.token});

  final String token;

  @override
  String get typeKey => 'bearer';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BearerAuth && other.token == token);

  @override
  int get hashCode => Object.hash(runtimeType, token);
}

/// Injects an `Authorization: Basic <base64(username:password)>` header.
final class BasicAuth extends AuthConfig {
  const BasicAuth({
    required this.username,
    required this.password,
  });

  final String username;
  final String password;

  @override
  String get typeKey => 'basic';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BasicAuth &&
          other.username == username &&
          other.password == password);

  @override
  int get hashCode => Object.hash(runtimeType, username, password);
}
