import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/inspect_ssl_certificate_usecase.dart';
import '../../domain/usecases/lookup_dns_records_usecase.dart';
import 'ssl_dns_state.dart';

final inspectSslCertificateUseCaseProvider =
    Provider<InspectSslCertificateUseCase>(
      (ref) => getIt<InspectSslCertificateUseCase>(),
    );

final lookupDnsRecordsUseCaseProvider = Provider<LookupDnsRecordsUseCase>(
  (ref) => getIt<LookupDnsRecordsUseCase>(),
);

final sslDnsInspectorProvider = NotifierProvider<SslDnsNotifier, SslDnsState>(
  SslDnsNotifier.new,
);

/// Coordinates TLS X.509 certificate inspection and DoH DNS lookups.
class SslDnsNotifier extends Notifier<SslDnsState> {
  @override
  SslDnsState build() => const SslDnsState();

  void setProvider(DohProvider provider) {
    state = state.copyWith(provider: provider);
  }

  void toggleRecordType(String recordType) {
    final normalized = recordType.toUpperCase();
    final current = List<String>.from(state.selectedRecordTypes);
    if (current.contains(normalized)) {
      if (current.length == 1) return; // keep at least one active type
      current.remove(normalized);
    } else {
      current.add(normalized);
    }
    state = state.copyWith(selectedRecordTypes: current);
  }

  /// Runs SSL certificate inspection and DoH DNS lookup concurrently.
  Future<void> inspectAll({
    required String domain,
    int port = 443,
  }) async {
    state = state.copyWith(
      domain: domain.trim(),
      port: port,
      isInspectingCert: true,
      isLookingUpDns: true,
      clearCertFailure: true,
      clearDnsFailure: true,
    );

    await Future.wait([
      _runCertInspection(domain, port: port),
      _runDnsLookup(domain),
    ]);
  }

  Future<void> inspectCertificate(
    String domain, {
    int port = 443,
  }) async {
    state = state.copyWith(
      domain: domain.trim(),
      port: port,
      isInspectingCert: true,
      clearCertFailure: true,
    );
    await _runCertInspection(domain, port: port);
  }

  Future<void> lookupDns(String domain) async {
    state = state.copyWith(
      domain: domain.trim(),
      isLookingUpDns: true,
      clearDnsFailure: true,
    );
    await _runDnsLookup(domain);
  }

  Future<void> _runCertInspection(String domain, {required int port}) async {
    final useCase = ref.read(inspectSslCertificateUseCaseProvider);
    final result = await useCase(domain, port: port);

    result.match(
      (failure) {
        state = state.copyWith(
          isInspectingCert: false,
          clearCertInfo: true,
          certFailure: failure,
        );
      },
      (cert) {
        state = state.copyWith(
          isInspectingCert: false,
          certInfo: cert,
          clearCertFailure: true,
        );
      },
    );
  }

  Future<void> _runDnsLookup(String domain) async {
    final useCase = ref.read(lookupDnsRecordsUseCaseProvider);
    final result = await useCase(
      domain,
      recordTypes: state.selectedRecordTypes,
      provider: state.provider,
    );

    result.match(
      (failure) {
        state = state.copyWith(
          isLookingUpDns: false,
          hasQueriedDns: true,
          dnsRecords: const [],
          dnsFailure: failure,
        );
      },
      (records) {
        state = state.copyWith(
          isLookingUpDns: false,
          hasQueriedDns: true,
          dnsRecords: records,
          clearDnsFailure: true,
        );
      },
    );
  }
}
