// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:network_info_plus/network_info_plus.dart' as _i846;

import '../../features/lan_scanner/data/datasources/mdns_resolver_service.dart'
    as _i423;
import '../../features/lan_scanner/data/datasources/network_info_datasource.dart'
    as _i1047;
import '../../features/lan_scanner/data/datasources/wake_on_lan_datasource.dart'
    as _i512;
import '../../features/lan_scanner/data/repositories/lan_scanner_repository_impl.dart'
    as _i618;
import '../../features/lan_scanner/domain/repositories/lan_scanner_repository.dart'
    as _i546;
import '../../features/lan_scanner/domain/usecases/detect_local_subnet_usecase.dart'
    as _i296;
import '../../features/lan_scanner/domain/usecases/scan_device_ports_usecase.dart'
    as _i113;
import '../../features/lan_scanner/domain/usecases/scan_lan_subnet_usecase.dart'
    as _i412;
import '../../features/lan_scanner/domain/usecases/send_wake_on_lan_usecase.dart'
    as _i434;
import '../../features/rest_client/data/datasources/network_timing_probe.dart'
    as _i97;
import '../../features/rest_client/data/datasources/rest_client_local_datasource.dart'
    as _i266;
import '../../features/rest_client/data/datasources/rest_client_remote_datasource.dart'
    as _i537;
import '../../features/rest_client/data/repositories/rest_client_repository_impl.dart'
    as _i73;
import '../../features/rest_client/domain/repositories/rest_client_repository.dart'
    as _i471;
import '../../features/rest_client/domain/usecases/delete_saved_api_request_usecase.dart'
    as _i119;
import '../../features/rest_client/domain/usecases/get_saved_api_requests_usecase.dart'
    as _i163;
import '../../features/rest_client/domain/usecases/parse_curl_command_usecase.dart'
    as _i1044;
import '../../features/rest_client/domain/usecases/save_api_request_usecase.dart'
    as _i858;
import '../../features/rest_client/domain/usecases/send_http_request_usecase.dart'
    as _i16;
import '../../features/ssl_dns_inspector/data/datasources/dns_over_https_datasource.dart'
    as _i500;
import '../../features/ssl_dns_inspector/data/datasources/ssl_certificate_datasource.dart'
    as _i47;
import '../../features/ssl_dns_inspector/data/repositories/ssl_dns_repository_impl.dart'
    as _i989;
import '../../features/ssl_dns_inspector/domain/repositories/ssl_dns_repository.dart'
    as _i81;
import '../../features/ssl_dns_inspector/domain/usecases/inspect_ssl_certificate_usecase.dart'
    as _i562;
import '../../features/ssl_dns_inspector/domain/usecases/lookup_dns_records_usecase.dart'
    as _i1011;
import '../isolates/isolate_worker_pool.dart' as _i35;
import '../isolates/isolates.dart' as _i1061;
import '../security/secure_storage_service.dart' as _i812;
import '../storage/app_database.dart' as _i690;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i1044.ParseCurlCommandUseCase>(
      () => const _i1044.ParseCurlCommandUseCase(),
    );
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.flutterSecureStorage,
    );
    gh.lazySingleton<_i690.AppDatabase>(() => registerModule.appDatabase);
    gh.lazySingleton<_i846.NetworkInfo>(() => registerModule.networkInfo);
    gh.lazySingleton<_i35.IsolateWorkerPool>(
      () => _i35.IsolateWorkerPool.standard(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i97.NetworkTimingProbe>(
      () => const _i97.SocketNetworkTimingProbe(),
    );
    gh.lazySingleton<_i500.DnsOverHttpsDataSource>(
      () => _i500.CloudflareDohDataSource(dio: gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i512.WakeOnLanDataSource>(
      () => const _i512.RawDatagramWakeOnLanDataSource(),
    );
    gh.lazySingleton<_i423.MdnsResolverService>(
      () => const _i423.MulticastDnsResolverService(),
    );
    gh.lazySingleton<_i537.RestClientRemoteDataSource>(
      () => _i537.DioRestClientRemoteDataSource(
        gh<_i361.Dio>(),
        gh<_i97.NetworkTimingProbe>(),
      ),
    );
    gh.lazySingleton<_i812.SecureStorageService>(
      () => _i812.FlutterSecureStorageService(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i47.SslCertificateDataSource>(
      () => const _i47.SecureSocketCertificateDataSource(),
    );
    gh.lazySingleton<_i266.RestClientLocalDataSource>(
      () => _i266.DriftRestClientLocalDataSource(
        gh<_i690.AppDatabase>(),
        gh<_i812.SecureStorageService>(),
      ),
    );
    gh.lazySingleton<_i81.SslDnsRepository>(
      () => _i989.SslDnsRepositoryImpl(
        gh<_i47.SslCertificateDataSource>(),
        gh<_i500.DnsOverHttpsDataSource>(),
      ),
    );
    gh.lazySingleton<_i1047.NetworkInfoDataSource>(
      () => _i1047.PlatformNetworkInfoDataSource(
        networkInfo: gh<_i846.NetworkInfo>(),
      ),
    );
    gh.factory<_i562.InspectSslCertificateUseCase>(
      () => _i562.InspectSslCertificateUseCase(gh<_i81.SslDnsRepository>()),
    );
    gh.factory<_i1011.LookupDnsRecordsUseCase>(
      () => _i1011.LookupDnsRecordsUseCase(gh<_i81.SslDnsRepository>()),
    );
    gh.lazySingleton<_i546.LanScannerRepository>(
      () => _i618.LanScannerRepositoryImpl(
        gh<_i1047.NetworkInfoDataSource>(),
        gh<_i1061.IsolateWorkerPool>(),
        gh<_i423.MdnsResolverService>(),
        gh<_i512.WakeOnLanDataSource>(),
      ),
    );
    gh.lazySingleton<_i471.RestClientRepository>(
      () => _i73.RestClientRepositoryImpl(
        gh<_i537.RestClientRemoteDataSource>(),
        gh<_i266.RestClientLocalDataSource>(),
      ),
    );
    gh.factory<_i119.DeleteSavedApiRequestUseCase>(
      () =>
          _i119.DeleteSavedApiRequestUseCase(gh<_i471.RestClientRepository>()),
    );
    gh.factory<_i163.GetSavedApiRequestsUseCase>(
      () => _i163.GetSavedApiRequestsUseCase(gh<_i471.RestClientRepository>()),
    );
    gh.factory<_i858.SaveApiRequestUseCase>(
      () => _i858.SaveApiRequestUseCase(gh<_i471.RestClientRepository>()),
    );
    gh.factory<_i16.SendHttpRequestUseCase>(
      () => _i16.SendHttpRequestUseCase(gh<_i471.RestClientRepository>()),
    );
    gh.factory<_i296.DetectLocalSubnetUseCase>(
      () => _i296.DetectLocalSubnetUseCase(gh<_i546.LanScannerRepository>()),
    );
    gh.factory<_i113.ScanDevicePortsUseCase>(
      () => _i113.ScanDevicePortsUseCase(gh<_i546.LanScannerRepository>()),
    );
    gh.factory<_i412.ScanLanSubnetUseCase>(
      () => _i412.ScanLanSubnetUseCase(gh<_i546.LanScannerRepository>()),
    );
    gh.factory<_i434.SendWakeOnLanUseCase>(
      () => _i434.SendWakeOnLanUseCase(gh<_i546.LanScannerRepository>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
