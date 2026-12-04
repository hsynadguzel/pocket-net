/// Base exception class for data-layer and infrastructure errors in PocketNet.
///
/// Exceptions are thrown within datasources and platform adapters, then mapped
/// to domain-safe [Failure] instances at the repository boundary.
sealed class AppException implements Exception {
  const AppException(
    this.message, {
    this.code,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final String? code;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

/// Thrown when general network connectivity is unavailable or an HTTP
/// transport error occurs before receiving a response.
final class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when a low-level TCP or UDP socket operation fails.
final class SocketAppException extends AppException {
  const SocketAppException(
    super.message, {
    this.host,
    this.port,
    this.osErrorCode,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final String? host;
  final int? port;
  final int? osErrorCode;
}

/// Thrown when an operation exceeds its configured timeout.
final class TimeoutAppException extends AppException {
  const TimeoutAppException(
    super.message, {
    this.duration,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final Duration? duration;
}

/// Thrown when TLS/SSL handshake or X.509 certificate inspection fails.
final class TlsCertificateException extends AppException {
  const TlsCertificateException(
    super.message, {
    this.host,
    this.port,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final String? host;
  final int? port;
}

/// Thrown when a DNS or DNS-over-HTTPS (DoH) lookup fails.
final class DnsResolutionException extends AppException {
  const DnsResolutionException(
    super.message, {
    this.domain,
    this.recordType,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final String? domain;
  final String? recordType;
}

/// Thrown when an HTTP endpoint responds with an unexpected or error status.
final class HttpAppException extends AppException {
  const HttpAppException(
    super.message, {
    required this.statusCode,
    this.responseBody,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final int statusCode;
  final String? responseBody;
}

/// Thrown when parsing raw input (e.g. cURL commands, JSON, CIDR, MAC) fails.
final class ParseException extends AppException {
  const ParseException(
    super.message, {
    this.source,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final String? source;
}

/// Thrown when user or domain input fails validation rules.
final class ValidationException extends AppException {
  const ValidationException(
    super.message, {
    this.field,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final String? field;
}

/// Thrown when local SQLite (Drift) or Secure Storage read/write fails.
final class StorageException extends AppException {
  const StorageException(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when spawning, communicating with, or stopping a worker isolate fails.
final class IsolateAppException extends AppException {
  const IsolateAppException(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

/// Thrown when required OS permissions (e.g. Local Network, Location) are denied.
final class PermissionException extends AppException {
  const PermissionException(
    super.message, {
    this.permission,
    super.code,
    super.cause,
    super.stackTrace,
  });

  final String? permission;
}
