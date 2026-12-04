import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/entities.dart';
import '../repositories/lan_scanner_repository.dart';

/// Validates an IPv4 target and port list, then streams open TCP ports found
/// by the background worker isolate.
@injectable
class ScanDevicePortsUseCase {
  const ScanDevicePortsUseCase(this._repository);

  final LanScannerRepository _repository;

  static final RegExp _ipv4Regex = RegExp(
    r'^(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}$',
  );

  StreamEither<OpenPortInfo> call({
    required String ipAddress,
    List<int> ports = OpenPortInfo.commonScanPorts,
    Duration timeout = const Duration(milliseconds: 450),
    void Function(int completed, int total)? onProgress,
  }) {
    final trimmedIp = ipAddress.trim();
    if (!_ipv4Regex.hasMatch(trimmedIp)) {
      return Stream<Either<Failure, OpenPortInfo>>.value(
        const Left<Failure, OpenPortInfo>(
          ValidationFailure(
            'Enter a valid IPv4 address (e.g. 192.168.1.10)',
            field: 'ipAddress',
            code: 'INVALID_IP',
          ),
        ),
      );
    }

    final validPorts = ports
        .where((p) => p >= 1 && p <= 65535)
        .toSet()
        .toList()
      ..sort();

    if (validPorts.isEmpty) {
      return Stream<Either<Failure, OpenPortInfo>>.value(
        const Left<Failure, OpenPortInfo>(
          ValidationFailure(
            'Provide at least one valid TCP port (1-65535)',
            field: 'ports',
            code: 'INVALID_PORTS',
          ),
        ),
      );
    }

    return _repository.scanDevicePorts(
      ipAddress: trimmedIp,
      ports: validPorts,
      timeout: timeout,
      onProgress: onProgress,
    );
  }

  /// Parses a user-entered port specification (e.g. `22,80,443` or `8000-8090`).
  static EitherFailure<List<int>> parsePortExpression(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left<Failure, List<int>>(
        ValidationFailure('Port input cannot be empty', field: 'ports'),
      );
    }

    final result = <int>{};
    for (final segment in trimmed.split(',')) {
      final token = segment.trim();
      if (token.isEmpty) continue;

      if (token.contains('-')) {
        final bounds = token.split('-');
        if (bounds.length != 2) {
          return Left<Failure, List<int>>(
            ValidationFailure('Invalid port range: $token', field: 'ports'),
          );
        }
        final start = int.tryParse(bounds[0].trim());
        final end = int.tryParse(bounds[1].trim());
        if (start == null ||
            end == null ||
            start < 1 ||
            end > 65535 ||
            start > end) {
          return Left<Failure, List<int>>(
            ValidationFailure('Invalid port range: $token', field: 'ports'),
          );
        }
        if (end - start > 2048) {
          return const Left<Failure, List<int>>(
            ValidationFailure(
              'Port range cannot exceed 2048 ports at once',
              field: 'ports',
            ),
          );
        }
        for (var p = start; p <= end; p++) {
          result.add(p);
        }
      } else {
        final port = int.tryParse(token);
        if (port == null || port < 1 || port > 65535) {
          return Left<Failure, List<int>>(
            ValidationFailure('Invalid TCP port: $token', field: 'ports'),
          );
        }
        result.add(port);
      }
    }

    if (result.isEmpty) {
      return const Left<Failure, List<int>>(
        ValidationFailure('No valid ports specified', field: 'ports'),
      );
    }

    final sorted = result.toList()..sort();
    return Right<Failure, List<int>>(sorted);
  }
}
