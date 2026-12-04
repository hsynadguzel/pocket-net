import 'dart:io';
import 'dart:typed_data';

import 'package:lanlens/features/ssl_dns_inspector/domain/entities/ssl_certificate_info.dart';

/// Maps a `dart:io` [X509Certificate] into a pure domain [SslCertificateInfo].
abstract final class X509CertificateMapper {
  static SslCertificateInfo fromDartIo({
    required String host,
    required int port,
    required X509Certificate cert,
  }) {
    final der = cert.der;
    final sha256Hex = formatColonHex(computeSha256(der));
    final sha1Hex = formatColonHex(cert.sha1);

    final extractedSans = extractSubjectAltNames(der);
    final subject = cert.subject;
    final cnMatch = RegExp(r'(?:^|[,/])\s*CN\s*=\s*([^,/]+)').firstMatch(subject);
    final sanList = extractedSans.isNotEmpty
        ? extractedSans
        : (cnMatch != null ? <String>[cnMatch.group(1)!.trim()] : const <String>[]);

    return SslCertificateInfo(
      host: host,
      port: port,
      subject: subject,
      issuer: cert.issuer,
      validFrom: cert.startValidity,
      validTo: cert.endValidity,
      fingerprint: sha256Hex,
      sha1Fingerprint: sha1Hex,
      sanList: sanList,
    );
  }

  /// Formats raw digest bytes as uppercase colon-separated hex pairs.
  static String formatColonHex(List<int> bytes) {
    return bytes
        .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(':');
  }

  /// Extracts DNS (`0x82`) and IP (`0x87`) entries from X.509 SAN extension
  /// (`OID 2.5.29.17` = `06 03 55 1D 11`) embedded in DER-encoded bytes.
  static List<String> extractSubjectAltNames(Uint8List der) {
    // OID 2.5.29.17 encoded in DER: tag 0x06, length 0x03, value 55 1D 11
    const oidBytes = [0x06, 0x03, 0x55, 0x1D, 0x11];
    final oidIndex = _findSequence(der, oidBytes);
    if (oidIndex < 0) return const [];

    var cursor = oidIndex + oidBytes.length;
    if (cursor >= der.length) return const [];

    // Optional critical boolean: 0x01 0x01 <bool>
    if (der[cursor] == 0x01) {
      if (cursor + 2 >= der.length) return const [];
      cursor += 2 + der[cursor + 1];
    }
    if (cursor >= der.length || der[cursor] != 0x04) return const [];

    // Outer OCTET STRING wrapping GeneralNames SEQUENCE
    final extOctet = _readTlv(der, cursor);
    if (extOctet == null) return const [];

    final seqStart = extOctet.valueOffset;
    if (seqStart >= der.length || der[seqStart] != 0x30) return const [];

    final seq = _readTlv(der, seqStart);
    if (seq == null) return const [];

    final names = <String>[];
    var itemCursor = seq.valueOffset;
    final seqEnd = (seq.valueOffset + seq.length).clamp(0, der.length);

    while (itemCursor < seqEnd) {
      final entry = _readTlv(der, itemCursor);
      if (entry == null || entry.nextOffset <= itemCursor) break;

      final tag = der[itemCursor];
      final end = (entry.valueOffset + entry.length).clamp(0, der.length);
      final valueBytes = der.sublist(entry.valueOffset, end);

      if (tag == 0x82) {
        // dNSName (IA5String / ASCII)
        final dns = String.fromCharCodes(valueBytes).trim();
        if (dns.isNotEmpty && !names.contains(dns)) {
          names.add(dns);
        }
      } else if (tag == 0x87 && valueBytes.length == 4) {
        // iPAddress IPv4
        final ip = valueBytes.join('.');
        if (!names.contains(ip)) names.add(ip);
      } else if (tag == 0x87 && valueBytes.length == 16) {
        // iPAddress IPv6
        try {
          final ip = InternetAddress.fromRawAddress(valueBytes).address;
          if (!names.contains(ip)) names.add(ip);
        } catch (_) {}
      }

      itemCursor = entry.nextOffset;
    }

    return names;
  }

  static int _findSequence(Uint8List haystack, List<int> needle) {
    outer:
    for (var i = 0; i <= haystack.length - needle.length; i++) {
      for (var j = 0; j < needle.length; j++) {
        if (haystack[i + j] != needle[j]) continue outer;
      }
      return i;
    }
    return -1;
  }

  static ({int valueOffset, int length, int nextOffset})? _readTlv(
    Uint8List bytes,
    int offset,
  ) {
    if (offset + 2 > bytes.length) return null;
    final lenByte = bytes[offset + 1];
    int length;
    int valueOffset;

    if ((lenByte & 0x80) == 0) {
      length = lenByte;
      valueOffset = offset + 2;
    } else {
      final numOctets = lenByte & 0x7F;
      if (numOctets == 0 || numOctets > 4 || offset + 2 + numOctets > bytes.length) {
        return null;
      }
      length = 0;
      for (var i = 0; i < numOctets; i++) {
        length = (length << 8) | bytes[offset + 2 + i];
      }
      valueOffset = offset + 2 + numOctets;
    }

    if (valueOffset + length > bytes.length) return null;
    return (
      valueOffset: valueOffset,
      length: length,
      nextOffset: valueOffset + length,
    );
  }

  /// Standard FIPS 180-4 SHA-256 digest in pure Dart (zero extra deps).
  static Uint8List computeSha256(List<int> input) {
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
      0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
      0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
      0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
      0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final bitLen = input.length * 8;
    final paddedLen = ((input.length + 9 + 63) ~/ 64) * 64;
    final padded = Uint8List(paddedLen);
    padded.setAll(0, input);
    padded[input.length] = 0x80;

    final view = ByteData.sublistView(padded);
    view.setUint32(paddedLen - 8, (bitLen ~/ 0x100000000) & 0xffffffff);
    view.setUint32(paddedLen - 4, bitLen & 0xffffffff);

    final w = Uint32List(64);
    for (var offset = 0; offset < paddedLen; offset += 64) {
      for (var i = 0; i < 16; i++) {
        w[i] = view.getUint32(offset + i * 4);
      }
      for (var i = 16; i < 64; i++) {
        final s0 = _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        final s1 = _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final out = Uint8List(32);
    final outView = ByteData.sublistView(out);
    outView.setUint32(0, h0);
    outView.setUint32(4, h1);
    outView.setUint32(8, h2);
    outView.setUint32(12, h3);
    outView.setUint32(16, h4);
    outView.setUint32(20, h5);
    outView.setUint32(24, h6);
    outView.setUint32(28, h7);
    return out;
  }

  static int _rotr(int x, int n) => ((x >>> n) | (x << (32 - n))) & 0xffffffff;
}
