import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/subnet_info.dart';
import '../repositories/lan_scanner_repository.dart';

/// Detects the active local Wi-Fi/LAN subnet for scanning.
@injectable
class DetectLocalSubnetUseCase {
  const DetectLocalSubnetUseCase(this._repository);

  final LanScannerRepository _repository;

  FutureEither<SubnetInfo> call() {
    return _repository.detectLocalSubnet();
  }
}
