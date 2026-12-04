bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Pure domain snapshot of an X.509 TLS certificate inspected from a host.
class SslCertificateInfo {
  const SslCertificateInfo({
    required this.host,
    this.port = 443,
    required this.subject,
    required this.issuer,
    required this.validFrom,
    required this.validTo,
    required this.fingerprint,
    this.sha1Fingerprint,
    this.sanList = const [],
    this.serialNumber,
    this.signatureAlgorithm,
  });

  /// Inspected hostname or IP address.
  final String host;

  /// Inspected TLS port (defaults to 443).
  final int port;

  /// Full Distinguished Name subject (e.g. "CN=example.com, O=Example Inc").
  final String subject;

  /// Full Distinguished Name issuer (e.g. "CN=R10, O=Let's Encrypt, C=US").
  final String issuer;

  /// Certificate validity start timestamp (notBefore).
  final DateTime validFrom;

  /// Certificate validity expiration timestamp (notAfter).
  final DateTime validTo;

  /// SHA-256 hex fingerprint, colon-separated.
  final String fingerprint;

  /// Optional SHA-1 hex fingerprint, colon-separated.
  final String? sha1Fingerprint;

  /// Subject Alternative Names (SAN) — hostnames/IPs covered by the cert.
  final List<String> sanList;

  /// Hex-encoded serial number string (optional).
  final String? serialNumber;

  /// Signature algorithm label (optional).
  final String? signatureAlgorithm;

  // ---------------------------------------------------------------------------
  // Derived helpers
  // ---------------------------------------------------------------------------

  bool get isExpired => isExpiredAt(DateTime.now());

  bool isExpiredAt(DateTime reference) => reference.isAfter(validTo);

  bool get isNotYetValid => DateTime.now().isBefore(validFrom);

  int get daysUntilExpiry => daysRemainingFrom(DateTime.now());

  int daysRemainingFrom(DateTime reference) =>
      validTo.difference(reference).inDays.clamp(-9999, 9999);

  /// Returns true when the cert is still valid and expires within [days].
  bool isExpiringSoon({int days = 30, DateTime? reference}) {
    final now = reference ?? DateTime.now();
    return !isExpiredAt(now) && daysRemainingFrom(now) <= days;
  }

  /// Common Name (CN) extracted from [subject], falling back to full [subject].
  String get commonName => _extractCommonName(subject) ?? subject;

  /// Common Name (CN) extracted from [issuer], falling back to full [issuer].
  String get issuerCommonName => _extractCommonName(issuer) ?? issuer;

  static String? _extractCommonName(String dn) {
    final match = RegExp(r'(?:^|[,/])\s*CN\s*=\s*([^,/]+)').firstMatch(dn);
    return match?.group(1)?.trim();
  }

  SslCertificateInfo copyWith({
    String? host,
    int? port,
    String? subject,
    String? issuer,
    DateTime? validFrom,
    DateTime? validTo,
    String? fingerprint,
    String? sha1Fingerprint,
    List<String>? sanList,
    String? serialNumber,
    String? signatureAlgorithm,
  }) {
    return SslCertificateInfo(
      host: host ?? this.host,
      port: port ?? this.port,
      subject: subject ?? this.subject,
      issuer: issuer ?? this.issuer,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      fingerprint: fingerprint ?? this.fingerprint,
      sha1Fingerprint: sha1Fingerprint ?? this.sha1Fingerprint,
      sanList: sanList ?? this.sanList,
      serialNumber: serialNumber ?? this.serialNumber,
      signatureAlgorithm: signatureAlgorithm ?? this.signatureAlgorithm,
    );
  }

  @override
  String toString() =>
      'SslCertificateInfo(host: $host:$port, subject: $subject, '
      'validTo: $validTo, daysUntilExpiry: $daysUntilExpiry)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SslCertificateInfo &&
        other.host == host &&
        other.port == port &&
        other.subject == subject &&
        other.issuer == issuer &&
        other.validFrom == validFrom &&
        other.validTo == validTo &&
        other.fingerprint == fingerprint &&
        other.sha1Fingerprint == sha1Fingerprint &&
        _listEquals(other.sanList, sanList) &&
        other.serialNumber == serialNumber &&
        other.signatureAlgorithm == signatureAlgorithm;
  }

  @override
  int get hashCode => Object.hash(
    host,
    port,
    subject,
    issuer,
    validFrom,
    validTo,
    fingerprint,
    sha1Fingerprint,
    Object.hashAll(sanList),
    serialNumber,
    signatureAlgorithm,
  );
}
