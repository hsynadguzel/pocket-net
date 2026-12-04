import 'package:fpdart/fpdart.dart';

/// Convenience type alias for synchronous domain results.
typedef EitherFailure<T> = Either<Failure, T>;

/// Convenience type alias for asynchronous single-value domain results.
typedef FutureEither<T> = Future<Either<Failure, T>>;

/// Convenience type alias for streaming domain results.
typedef StreamEither<T> = Stream<Either<Failure, T>>;

/// Base failure type representing domain-safe errors across PocketNet.
///
/// Sealed so callers can handle all failure variants exhaustively using
/// Dart 3 pattern matching (`switch (failure)`).
sealed class Failure {
  const Failure(
    this.message, {
    this.code,
  });

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other.runtimeType == runtimeType &&
        other is Failure &&
        other.message == message &&
        other.code == code;
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, code);
}

/// Connectivity or transport-level network failure.
final class NetworkFailure extends Failure {
  const NetworkFailure(
    super.message, {
    super.code,
  });
}

/// Low-level TCP or UDP socket failure (e.g., connection refused, unreachable).
final class SocketFailure extends Failure {
  const SocketFailure(
    super.message, {
    this.host,
    this.port,
    this.osErrorCode,
    super.code,
  });

  final String? host;
  final int? port;
  final int? osErrorCode;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is SocketFailure &&
        other.host == host &&
        other.port == port &&
        other.osErrorCode == osErrorCode;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, host, port, osErrorCode);
}

/// Operation exceeded its allotted timeout duration.
final class TimeoutFailure extends Failure {
  const TimeoutFailure(
    super.message, {
    this.duration,
    super.code,
  });

  final Duration? duration;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is TimeoutFailure &&
        other.duration == duration;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, duration);
}

/// TLS/SSL handshake or X.509 certificate inspection failure.
final class TlsCertificateFailure extends Failure {
  const TlsCertificateFailure(
    super.message, {
    this.host,
    this.port,
    super.code,
  });

  final String? host;
  final int? port;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is TlsCertificateFailure &&
        other.host == host &&
        other.port == port;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, host, port);
}

/// DNS or DNS-over-HTTPS (DoH) lookup failure.
final class DnsResolutionFailure extends Failure {
  const DnsResolutionFailure(
    super.message, {
    this.domain,
    this.recordType,
    super.code,
  });

  final String? domain;
  final String? recordType;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is DnsResolutionFailure &&
        other.domain == domain &&
        other.recordType == recordType;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, domain, recordType);
}

/// Non-success HTTP response (4xx/5xx) or HTTP protocol error.
final class HttpFailure extends Failure {
  const HttpFailure(
    super.message, {
    required this.statusCode,
    this.responseBody,
    super.code,
  });

  final int statusCode;
  final String? responseBody;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is HttpFailure &&
        other.statusCode == statusCode &&
        other.responseBody == responseBody;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, statusCode, responseBody);
}

/// Failure parsing input formats (cURL command, JSON, CIDR, MAC address).
final class ParseFailure extends Failure {
  const ParseFailure(
    super.message, {
    this.source,
    super.code,
  });

  final String? source;

  @override
  bool operator ==(Object other) {
    return super == other && other is ParseFailure && other.source == source;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, source);
}

/// Input validation error (invalid URL, IP/subnet, port range, MAC address).
final class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    this.field,
    super.code,
  });

  final String? field;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is ValidationFailure &&
        other.field == field;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, field);
}

/// Local SQLite (Drift) or Secure Storage failure.
final class StorageFailure extends Failure {
  const StorageFailure(
    super.message, {
    super.code,
  });
}

/// Background worker isolate lifecycle or communication failure.
final class IsolateFailure extends Failure {
  const IsolateFailure(
    super.message, {
    super.code,
  });
}

/// Operating system permission error (e.g., Local Network or Wi-Fi location).
final class PermissionFailure extends Failure {
  const PermissionFailure(
    super.message, {
    this.permission,
    super.code,
  });

  final String? permission;

  @override
  bool operator ==(Object other) {
    return super == other &&
        other is PermissionFailure &&
        other.permission == permission;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, permission);
}

/// Fallback failure when an unexpected/unclassified error is caught.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(
    super.message, {
    super.code,
  });
}
