import '../../../../core/error/failures.dart';
import '../../domain/entities/entities.dart';
import '../../domain/usecases/lookup_dns_records_usecase.dart';

/// Immutable UI state for the SSL Certificate & DNS-over-HTTPS Inspector module.
class SslDnsState {
  const SslDnsState({
    this.domain = '',
    this.port = 443,
    this.provider = DohProvider.cloudflare,
    this.selectedRecordTypes = LookupDnsRecordsUseCase.supportedTypes,
    this.isInspectingCert = false,
    this.isLookingUpDns = false,
    this.certInfo,
    this.dnsRecords = const [],
    this.hasQueriedDns = false,
    this.certFailure,
    this.dnsFailure,
  });

  final String domain;
  final int port;
  final DohProvider provider;
  final List<String> selectedRecordTypes;
  final bool isInspectingCert;
  final bool isLookingUpDns;
  final SslCertificateInfo? certInfo;
  final List<DnsRecord> dnsRecords;
  final bool hasQueriedDns;
  final Failure? certFailure;
  final Failure? dnsFailure;

  bool get isBusy => isInspectingCert || isLookingUpDns;

  SslDnsState copyWith({
    String? domain,
    int? port,
    DohProvider? provider,
    List<String>? selectedRecordTypes,
    bool? isInspectingCert,
    bool? isLookingUpDns,
    SslCertificateInfo? certInfo,
    bool clearCertInfo = false,
    List<DnsRecord>? dnsRecords,
    bool? hasQueriedDns,
    Failure? certFailure,
    bool clearCertFailure = false,
    Failure? dnsFailure,
    bool clearDnsFailure = false,
  }) {
    return SslDnsState(
      domain: domain ?? this.domain,
      port: port ?? this.port,
      provider: provider ?? this.provider,
      selectedRecordTypes: selectedRecordTypes ?? this.selectedRecordTypes,
      isInspectingCert: isInspectingCert ?? this.isInspectingCert,
      isLookingUpDns: isLookingUpDns ?? this.isLookingUpDns,
      certInfo: clearCertInfo ? null : (certInfo ?? this.certInfo),
      dnsRecords: dnsRecords ?? this.dnsRecords,
      hasQueriedDns: hasQueriedDns ?? this.hasQueriedDns,
      certFailure: clearCertFailure ? null : (certFailure ?? this.certFailure),
      dnsFailure: clearDnsFailure ? null : (dnsFailure ?? this.dnsFailure),
    );
  }
}
