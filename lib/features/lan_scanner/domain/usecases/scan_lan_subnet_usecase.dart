import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/entities.dart';
import '../repositories/lan_scanner_repository.dart';

/// Validates the target subnet and streams active LAN devices discovered by
/// a background worker isolate.
@injectable
class ScanLanSubnetUseCase {
  const ScanLanSubnetUseCase(this._repository);

  final LanScannerRepository _repository;

  StreamEither<NetworkDevice> call({
    required SubnetInfo subnet,
    List<int> probePorts = OpenPortInfo.defaultDiscoveryPorts,
    Duration timeout = const Duration(milliseconds: 350),
    void Function(int completed, int total)? onProgress,
  }) {
    if (subnet.cidrPrefix.isEmpty || subnet.hostAddresses.isEmpty) {
      return Stream<Either<Failure, NetworkDevice>>.value(
        const Left<Failure, NetworkDevice>(
          ValidationFailure(
            'Invalid local IPv4 subnet for scanning',
            field: 'subnet',
            code: 'INVALID_SUBNET',
          ),
        ),
      );
    }

    return _repository.scanSubnet(
      subnet: subnet,
      probePorts: probePorts,
      timeout: timeout,
      onProgress: onProgress,
    );
  }
}
