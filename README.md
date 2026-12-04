<div align="center">

# PocketNet (`pocket-net`)

**Offline-first mobile network diagnostics, Isolate-powered LAN scanner, Wake-on-LAN sender, SSL/DNS inspector, and REST API client built with Flutter.**

*Flutter ile geliştirilmiş çevrimdışı öncelikli mobil ağ teşhis aracı, Isolate tabanlı LAN tarayıcı, Wake-on-LAN gönderici, SSL/DNS denetleyici ve REST API istemcisi.*

[![Flutter](https://img.shields.io/badge/Flutter-Mobile-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.14.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-22D3EE)](#architecture)
[![State Management](https://img.shields.io/badge/State-Riverpod-38BDF8)](https://riverpod.dev)
[![Tests](https://img.shields.io/badge/Tests-53%20Passing-34D399)](#testing)

[🇬🇧 English](#-english) • [🇹🇷 Türkçe](#-türkçe)

<br />

<img src="assets/Ekran%20Resmi%202026-12-04%2013.51.11.png" alt="PocketNet App Screenshots — REST Client, LAN Scanner, Port Scanner & Wake-on-LAN, SSL & DNS Inspector" width="100%" />

</div>

---

## 🇬🇧 English

### Overview

**PocketNet** is a backend-free, offline-first mobile utility crafted for software developers, DevOps engineers, and system administrators who need reliable API testing and local/TLS network diagnostics directly from iOS or Android.

Every network diagnostic operation runs directly on-device using low-level `dart:io` sockets (`Socket`, `SecureSocket`, `RawDatagramSocket`), background Dart `Isolate` workers, and standard DNS-over-HTTPS (DoH) endpoints—with zero external proxy or backend server required.

### Key Features

#### 1. REST API Client & cURL Importer (`rest_client`)
- **HTTP Methods**: Full support for `GET`, `POST`, `PUT`, `PATCH`, and `DELETE`.
- **Dynamic Request Builder**: Interactive key-value editors for query parameters and headers, authentication (`No Auth`, `Bearer Token`, `Basic Auth`), and payloads (`None`, `JSON` with prettifier, `Raw Text`, `Form-Data`, `x-www-form-urlencoded`).
- **Response & Timing Telemetry**: Displays HTTP status code, response size in bytes/KB/MB, syntax-highlighted JSON output (`flutter_highlight` + JetBrains Mono), response headers, and timing breakdown (`DNS Lookup`, `TCP Handshake`, `Waiting / TTFB`, `Content Download`, and total duration) via custom Dio `TimingInterceptor` + socket probe.
- **cURL Import Engine**: Paste any `curl` command (single-line or multiline with `-X`, `-H`, `-d`, `--data-raw`, `-u`, `-F`, `-G`) to automatically populate method, URL, query params, headers, auth, and body.
- **Offline Collections & Secure Token Storage**: Request presets are persisted locally in SQLite (`drift`), while sensitive Bearer tokens and Basic Auth credentials are stored separately inside `flutter_secure_storage`.

#### 2. Multi-Threaded LAN Scanner & Wake-on-LAN (`lan_scanner`)
- **Automatic `/24` Subnet Detection**: Detects the active local Wi-Fi / LAN IPv4 subnet, gateway, and SSID via `network_info_plus` with `NetworkInterface` fallback.
- **Worker Isolate Pool + 32-Socket Semaphore**: Probing 254 hosts and multiple ports concurrently runs inside `Isolate.spawn()` workers backed by an `AsyncSemaphore(maxPermits: 32)` to avoid UI freezes and prevent OS file-descriptor exhaustion (`EMFILE`).
- **Real-Time Streaming + mDNS**: Discovered devices stream incrementally to the UI (`Stream<Either<Failure, NetworkDevice>>`), with `multicast_dns` hostname resolution and gateway/local-device badges.
- **TCP Port Scanner & Wake-on-LAN**: Scan common service ports (`21`, `22`, `80`, `443`, `3306`, `5432`, `8080`, etc.), `1-1024`, or custom port ranges (`22,80,8000-8090`), and wake sleeping machines via UDP port `9` Magic Packets (`102-byte` `RawDatagramSocket` broadcast).

#### 3. SSL/TLS Certificate & DoH DNS Inspector (`ssl_dns_inspector`)
- **Live X.509 Certificate Inspection**: Connects via `SecureSocket.connect` (with `onBadCertificate: (_) => true` so expired or self-signed certificates remain inspectable) to extract Subject, Issuer (CA), `Issued` / `Expires` UTC timestamps, remaining validity days badge (`Valid`, `Expiring Soon`, `Expired`), SHA-256 & SHA-1 fingerprints, and DER-parsed Subject Alternative Names (SANs).
- **DNS-over-HTTPS (DoH) Lookup**: Queries `A`, `AAAA`, `CNAME`, `MX`, `NS`, and `TXT` records concurrently via selectable **Cloudflare (`1.1.1.1`)** or **Google (`8.8.8.8`)** DoH JSON endpoints with IANA RRTYPE disambiguation and deduplication.

### Architecture

PocketNet follows **Feature-First Clean Architecture** with strict layer isolation:

- **Pure Dart Domain Layer**: `domain/` contains zero Flutter UI, `dio`, or `dart:io` imports—only pure Dart entities, abstract repository interfaces, and single-responsibility use cases returning `Either<Failure, T>` (`fpdart`).
- **Typed Error Mapping**: Low-level `AppException`, `DioException`, `SocketException`, `HandshakeException`, and `TimeoutException` instances are mapped at the repository boundary via `FailureMapper` into a sealed `Failure` hierarchy.
- **Developer-First Dark Theme**: High-contrast dark palette paired with **JetBrains Mono** (`google_fonts`) for URLs, JSON payloads, IPs, ports, fingerprints, and DNS records.

```mermaid
flowchart LR
    UI["Presentation (Riverpod Notifiers + Material 3 UI)"] --> Domain["Domain (Pure Dart Entities, UseCases, Repository Interfaces)"]
    Data["Data (Dio, Drift, SecureStorage, Isolates, dart:io Sockets)"] --> Domain
    UI -.->|DI via GetIt + Injectable| Data
```

### Folder Structure

```text
lib/
├── core/
│   ├── di/            # GetIt + Injectable setup & external module registrations
│   ├── error/         # Sealed AppException / Failure hierarchies & FailureMapper
│   ├── isolates/      # IsolateWorkerPool, WorkerProtocol & 32-permit AsyncSemaphore
│   ├── security/      # FlutterSecureStorage abstraction
│   ├── storage/       # Drift SQLite database & tables
│   └── theme/         # Dark/Light theme & JetBrains Mono typography
├── features/
│   ├── rest_client/
│   │   ├── domain/    # HttpRequestEntity, RequestTimings, ParseCurlCommandUseCase, ...
│   │   ├── data/      # TimingInterceptor, Dio remote & Drift local datasources
│   │   └── presentation/
│   ├── lan_scanner/
│   │   ├── domain/    # SubnetInfo, NetworkDevice, WakeOnLanRequest, UseCases
│   │   ├── data/      # Top-level Isolate workers, mDNS resolver, UDP Magic Packet sender
│   │   └── presentation/
│   └── ssl_dns_inspector/
│       ├── domain/    # SslCertificateInfo, sealed DnsRecord, DohProvider, UseCases
│       ├── data/      # SecureSocket X.509 + DER SAN/SHA-256 mapper, Cloudflare/Google DoH
│       └── presentation/
└── main.dart          # PocketNetApp shell & 3-module bottom navigation
```

### Tech Stack

| Category | Packages |
| --- | --- |
| **State Management** | `flutter_riverpod` (`^3.5.0`) |
| **Dependency Injection** | `get_it` (`^9.3.0`), `injectable` (`^3.0.0`), `injectable_generator` |
| **Functional Error Handling** | `fpdart` (`^1.2.0`) |
| **HTTP & Timing Probes** | `dio` (`^5.11.1`), custom `TimingInterceptor`, `dart:io` sockets |
| **Local Storage & Security** | `drift` (`^2.35.4`), `drift_flutter`, `flutter_secure_storage` (`^11.2.0`) |
| **LAN & mDNS Diagnostics** | `network_info_plus` (`^8.2.2`), `multicast_dns` (`^0.3.3+1`), `dart:io` (`Isolate`, `Socket`, `RawDatagramSocket`, `SecureSocket`) |
| **UI & Typography** | `material_ui`, `flutter_highlight` (`^0.7.0`), `google_fonts` (`^9.0.0`) |
| **Testing** | `flutter_test`, `mocktail` (`^1.0.5`) |

### Getting Started

```bash
git clone https://github.com/<your-username>/pocket-net.git
cd pocket-net

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

> **Platform Permissions Note**: For real-device / store releases targeting LAN & mDNS discovery, configure `INTERNET`, `ACCESS_WIFI_STATE`, `ACCESS_NETWORK_STATE`, and `CHANGE_WIFI_MULTICAST_STATE` in `android/app/src/main/AndroidManifest.xml`, and `NSLocalNetworkUsageDescription` / `NSBonjourServices` in `ios/Runner/Info.plist`.

### Testing

Includes **53 automated unit, repository, isolate-concurrency, and widget tests** (`mocktail` + loopback sockets/isolates):

```bash
flutter analyze
flutter test
```

---

## 🇹🇷 Türkçe

### Genel Bakış

**PocketNet**; yazılım geliştiricilerin, DevOps mühendislerinin ve sistem yöneticilerinin iOS veya Android cihazları üzerinden harici bir backend sunucusuna ihtiyaç duymadan HTTP/HTTPS API istekleri test etmesini ve yerel/TLS ağ teşhisi yapmasını sağlayan çevrimdışı öncelikli (offline-first) bir mobil geliştirici aracıdır.

Tüm ağ teşhis işlemleri doğrudan cihaz üzerinde düşük seviyeli `dart:io` soketleri (`Socket`, `SecureSocket`, `RawDatagramSocket`), arka plan Dart `Isolate` işçileri ve standart DNS-over-HTTPS (DoH) uç noktaları üzerinden çalıştırılır.

### Temel Özellikler

#### 1. REST API İstemcisi ve cURL İçe Aktarma (`rest_client`)
- **HTTP Metodları**: `GET`, `POST`, `PUT`, `PATCH` ve `DELETE` desteği.
- **Dinamik İstek Editörü**: Query parametreleri ve Header'lar için anahtar-değer (key-value) tabloları, kimlik doğrulama (`No Auth`, `Bearer Token`, `Basic Auth`) ve gövde editörü (`None`, biçimlendiricili `JSON`, `Raw Text`, `Form-Data`, `x-www-form-urlencoded`).
- **Yanıt ve Zamanlama Telemetrisi**: HTTP durum kodu, byte/KB/MB cinsinden yanıt boyutu, sözdizimi renklendirmeli JSON çıktısı (`flutter_highlight` + JetBrains Mono), yanıt başlıkları ve özel Dio `TimingInterceptor` + soket probu ile zamanlama dökümü (`DNS Lookup`, `TCP Handshake`, `TTFB`, `Content Download`, toplam süre).
- **cURL Ayrıştırıcı**: Tek veya çok satırlı `curl` komutlarını (`-X`, `-H`, `-d`, `--data-raw`, `-u`, `-F`, `-G`) yapıştırarak metod, URL, parametre, header, auth ve body alanlarını otomatik doldurur.
- **Çevrimdışı Koleksiyonlar ve Güvenli Depolama**: Kayıtlı istekler yerel SQLite (`drift`) veritabanında, hassas Bearer token ve Basic Auth parolaları ise `flutter_secure_storage` katmanında saklanır.

#### 2. Çoklu İş Parçacıklı (Isolate) LAN Tarayıcı ve Wake-on-LAN (`lan_scanner`)
- **Otomatik `/24` Alt Ağ Tespiti**: `network_info_plus` ve `NetworkInterface` yedeği ile bağlı olunan yerel Wi-Fi/LAN alt ağını, ağ geçidini (gateway) ve SSID bilgisini otomatik tespit eder.
- **Worker Isolate Havuzu + 32 Soketlik Semaphore**: 254 IP adresine ve ortak portlara aynı anda yapılan TCP taramaları, arayüzü kilitlememek ve dosya tanımlayıcı (`EMFILE`) sınırına takılmamak için `Isolate.spawn()` ve `AsyncSemaphore(maxPermits: 32)` eşzamanlılık kontrolüyle yürütülür.
- **Anlık Akış ve mDNS Çözümleme**: Bulunan cihazlar ana izoleye anlık olarak aktarılır (`Stream<Either<Failure, NetworkDevice>>`) ve `multicast_dns` üzerinden yerel cihaz isimleri çözümlenir.
- **TCP Port Tarayıcı ve Wake-on-LAN**: Yaygın portları (`21`, `22`, `80`, `443`, `3306`, `5432`, `8080` vb.), `1-1024` aralığını veya özel port ifadelerini (`22,80,8000-8090`) tarar; MAC adresi girilen cihazlara UDP `9` portu üzerinden `102-byte` Magic Packet (`RawDatagramSocket`) gönderir.

#### 3. SSL Sertifika ve DNS-over-HTTPS (DoH) Denetleyicisi (`ssl_dns_inspector`)
- **Canlı X.509 Sertifika İnceleme**: `SecureSocket.connect` (`onBadCertificate: (_) => true` ile süresi dolmuş veya self-signed sertifikalar dahil) üzerinden sunucuya bağlanarak Subject, Issuer (CA), UTC başlangıç/bitiş tarihlerini, kalan gün rozetini (`Valid`, `Expiring Soon`, `Expired`), SHA-256 ve SHA-1 parmak izlerini ve DER'den ayrıştırılan SAN (Subject Alternative Names) listesini gösterir.
- **DNS-over-HTTPS (DoH) Sorgulama**: Seçilebilir **Cloudflare (`1.1.1.1`)** veya **Google (`8.8.8.8`)** DoH uç noktaları üzerinden `A`, `AAAA`, `CNAME`, `MX`, `NS` ve `TXT` kayıtlarını paralel olarak sorgular ve tip bazında gruplar.

### Mimari Yaklaşım

Proje, katı katman ayrımına sahip **Feature-First Clean Architecture** prensipleriyle geliştirilmiştir:

- **Saf Dart Domain Katmanı**: `domain/` katmanı hiçbir Flutter UI, `dio` veya `dart:io` bağımlılığı içermez; yalnızca saf Dart varlıkları, soyut Repository arayüzleri ve `Either<Failure, T>` (`fpdart`) döndüren UseCase sınıflarından oluşur.
- **Merkezi Hata Eşleme**: Düşük seviyeli `AppException`, `DioException`, `SocketException`, `HandshakeException` ve `TimeoutException` istisnaları repository sınırında `FailureMapper` ile mühürlü `Failure` hiyerarşisine dönüştürülür.
- **Geliştirici Odaklı Koyu Tema**: Yüksek kontrastlı koyu tema ve kod/ağ verileri için **JetBrains Mono** yazı tipi kullanılır.

### Kurulum ve Çalıştırma

```bash
git clone https://github.com/<kullanici-adin>/pocket-net.git
cd pocket-net

flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

> **Gerçek Cihaz / Mağaza İzin Notu**: Hedef Android/iOS sürümlerine göre `android/app/src/main/AndroidManifest.xml` (`INTERNET`, `ACCESS_WIFI_STATE`, `ACCESS_NETWORK_STATE`, `CHANGE_WIFI_MULTICAST_STATE`) ve `ios/Runner/Info.plist` (`NSLocalNetworkUsageDescription`, `NSBonjourServices`) izinlerinin eklenmesi önerilir.

### Testler

Projede `mocktail` ve gerçek loopback soket/isolate testlerini içeren **53 adet otomatik unit, repository ve widget testi** bulunmaktadır:

```bash
flutter analyze
flutter test
```

### Lisans / License

Open-source distribution ready — add your preferred `LICENSE` file (e.g., MIT or Apache-2.0) before publishing.
