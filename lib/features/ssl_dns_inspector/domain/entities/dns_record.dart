/// Supported DNS-over-HTTPS (DoH) resolver providers.
enum DohProvider {
  cloudflare(
    label: 'Cloudflare (1.1.1.1)',
    endpoint: 'https://cloudflare-dns.com/dns-query',
  ),
  google(
    label: 'Google (8.8.8.8)',
    endpoint: 'https://dns.google/resolve',
  );

  const DohProvider({required this.label, required this.endpoint});

  final String label;
  final String endpoint;
}

/// Sealed pure-Dart hierarchy of DNS records returned by DoH queries.
sealed class DnsRecord {
  const DnsRecord({required this.name, required this.ttl});

  /// Queried or canonical domain name.
  final String name;

  /// Time-to-live in seconds.
  final int ttl;

  /// RRTYPE label (`A`, `AAAA`, `CNAME`, `MX`, `NS`, `TXT`).
  String get recordType;

  /// Human-readable target/value formatted for monospace display.
  String get displayValue;
}

/// A record — IPv4 address.
final class ARecord extends DnsRecord {
  const ARecord({required super.name, required super.ttl, required this.ipv4});

  final String ipv4;

  @override
  String get recordType => 'A';

  @override
  String get displayValue => ipv4;

  @override
  String toString() => 'A $name -> $ipv4 (TTL $ttl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ARecord &&
          other.name == name &&
          other.ttl == ttl &&
          other.ipv4 == ipv4;

  @override
  int get hashCode => Object.hash(recordType, name, ttl, ipv4);
}

/// AAAA record — IPv6 address.
final class AaaaRecord extends DnsRecord {
  const AaaaRecord({
    required super.name,
    required super.ttl,
    required this.ipv6,
  });

  final String ipv6;

  @override
  String get recordType => 'AAAA';

  @override
  String get displayValue => ipv6;

  @override
  String toString() => 'AAAA $name -> $ipv6 (TTL $ttl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AaaaRecord &&
          other.name == name &&
          other.ttl == ttl &&
          other.ipv6 == ipv6;

  @override
  int get hashCode => Object.hash(recordType, name, ttl, ipv6);
}

/// CNAME record — canonical name alias.
final class CnameRecord extends DnsRecord {
  const CnameRecord({
    required super.name,
    required super.ttl,
    required this.cname,
  });

  final String cname;

  @override
  String get recordType => 'CNAME';

  @override
  String get displayValue => cname;

  @override
  String toString() => 'CNAME $name -> $cname (TTL $ttl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CnameRecord &&
          other.name == name &&
          other.ttl == ttl &&
          other.cname == cname;

  @override
  int get hashCode => Object.hash(recordType, name, ttl, cname);
}

/// MX record — mail exchange server with priority.
final class MxRecord extends DnsRecord {
  const MxRecord({
    required super.name,
    required super.ttl,
    required this.exchange,
    required this.priority,
  });

  final String exchange;
  final int priority;

  @override
  String get recordType => 'MX';

  @override
  String get displayValue => '$priority  $exchange';

  @override
  String toString() => 'MX $name -> [$priority] $exchange (TTL $ttl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MxRecord &&
          other.name == name &&
          other.ttl == ttl &&
          other.exchange == exchange &&
          other.priority == priority;

  @override
  int get hashCode => Object.hash(recordType, name, ttl, exchange, priority);
}

/// NS record — authoritative name server.
final class NsRecord extends DnsRecord {
  const NsRecord({
    required super.name,
    required super.ttl,
    required this.nameserver,
  });

  final String nameserver;

  @override
  String get recordType => 'NS';

  @override
  String get displayValue => nameserver;

  @override
  String toString() => 'NS $name -> $nameserver (TTL $ttl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NsRecord &&
          other.name == name &&
          other.ttl == ttl &&
          other.nameserver == nameserver;

  @override
  int get hashCode => Object.hash(recordType, name, ttl, nameserver);
}

/// TXT record — arbitrary text (SPF, DKIM, domain verification tokens, etc.).
final class TxtRecord extends DnsRecord {
  const TxtRecord({
    required super.name,
    required super.ttl,
    required this.text,
  });

  final String text;

  @override
  String get recordType => 'TXT';

  @override
  String get displayValue => text;

  @override
  String toString() => 'TXT $name -> "$text" (TTL $ttl)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TxtRecord &&
          other.name == name &&
          other.ttl == ttl &&
          other.text == text;

  @override
  int get hashCode => Object.hash(recordType, name, ttl, text);
}
