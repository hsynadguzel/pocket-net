import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../entities/entities.dart';

/// Parses a raw cURL command string into a populated [HttpRequestEntity].
///
/// Pure Dart implementation supporting multi-line continuations (`\`),
/// single/double/ANSI-C quotes, `-X`/`--request`, `-H`/`--header`,
/// `-d`/`--data`/`--data-raw`/`--data-binary`/`--data-urlencode`,
/// `-F`/`--form`, `-u`/`--user`, `-G`/`--get`, `--url`, Bearer/Basic
/// authorization extraction, URL query parameter extraction, and JSON
/// payload auto-detection.
@injectable
class ParseCurlCommandUseCase {
  const ParseCurlCommandUseCase();

  EitherFailure<HttpRequestEntity> call(
    String rawInput, {
    String? requestId,
  }) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return const Left<Failure, HttpRequestEntity>(
        ParseFailure('cURL command cannot be empty', code: 'EMPTY_CURL'),
      );
    }

    // Strip optional leading shell prompt (`$ curl ...`) and normalize line continuations.
    final normalized = trimmed
        .replaceFirst(RegExp(r'^\$\s+'), '')
        .replaceAll(RegExp(r'\\\r?\n'), ' ');

    final tokens = _tokenizeShellArgs(normalized);
    if (tokens.isEmpty) {
      return const Left<Failure, HttpRequestEntity>(
        ParseFailure('Failed to tokenize cURL command', code: 'INVALID_CURL'),
      );
    }

    if (tokens.first.toLowerCase() != 'curl') {
      return const Left<Failure, HttpRequestEntity>(
        ParseFailure(
          'Input does not start with a curl command',
          code: 'NOT_CURL_COMMAND',
        ),
      );
    }

    HttpMethod? explicitMethod;
    var forceGet = false;
    String? rawUrl;
    final headers = <KeyValuePair>[];
    final formFields = <KeyValuePair>[];
    final dataParts = <String>[];
    AuthConfig auth = const NoAuth();
    var hasFormFlag = false;
    var pairCounter = 0;

    String nextId(String prefix) => '$prefix-${++pairCounter}';

    for (var i = 1; i < tokens.length; i++) {
      final token = tokens[i];

      String? readFlagValue(String flag) {
        if (token == flag) {
          if (i + 1 < tokens.length) {
            return tokens[++i];
          }
          return null;
        }
        if (token.startsWith('$flag=')) {
          return token.substring(flag.length + 1);
        }
        return null;
      }

      if (token == '-X' || token == '--request') {
        final val = readFlagValue(token);
        if (val != null && val.isNotEmpty) {
          explicitMethod = HttpMethod.fromString(val);
        }
      } else if (token.startsWith('-X') && token.length > 2) {
        explicitMethod = HttpMethod.fromString(token.substring(2));
      } else if (token == '--url' || token.startsWith('--url=')) {
        rawUrl = readFlagValue('--url');
      } else if (token == '-H' ||
          token == '--header' ||
          token.startsWith('--header=')) {
        final headerRaw = token.startsWith('--header=')
            ? token.substring('--header='.length)
            : readFlagValue(token);
        if (headerRaw != null) {
          final colonIdx = headerRaw.indexOf(':');
          if (colonIdx > 0) {
            final key = headerRaw.substring(0, colonIdx).trim();
            final value = headerRaw.substring(colonIdx + 1).trim();
            if (key.toLowerCase() == 'authorization') {
              final parsedAuth = _parseAuthorizationHeader(value);
              if (parsedAuth != null) {
                auth = parsedAuth;
                continue;
              }
            }
            headers.add(KeyValuePair(id: nextId('hdr'), key: key, value: value));
          }
        }
      } else if (token == '-A' ||
          token == '--user-agent' ||
          token.startsWith('--user-agent=')) {
        final ua = token.startsWith('--user-agent=')
            ? token.substring('--user-agent='.length)
            : readFlagValue(token);
        if (ua != null) {
          headers.add(
            KeyValuePair(id: nextId('hdr'), key: 'User-Agent', value: ua),
          );
        }
      } else if (token == '-b' ||
          token == '--cookie' ||
          token.startsWith('--cookie=')) {
        final cookie = token.startsWith('--cookie=')
            ? token.substring('--cookie='.length)
            : readFlagValue(token);
        if (cookie != null) {
          headers.add(
            KeyValuePair(id: nextId('hdr'), key: 'Cookie', value: cookie),
          );
        }
      } else if (token == '-u' ||
          token == '--user' ||
          token.startsWith('--user=')) {
        final creds = token.startsWith('--user=')
            ? token.substring('--user='.length)
            : readFlagValue(token);
        if (creds != null) {
          final colonIdx = creds.indexOf(':');
          if (colonIdx >= 0) {
            auth = BasicAuth(
              username: creds.substring(0, colonIdx),
              password: creds.substring(colonIdx + 1),
            );
          } else {
            auth = BasicAuth(username: creds, password: '');
          }
        }
      } else if (token == '-d' ||
          token == '--data' ||
          token == '--data-raw' ||
          token == '--data-binary' ||
          token == '--data-urlencode' ||
          token.startsWith('--data=') ||
          token.startsWith('--data-raw=') ||
          token.startsWith('--data-binary=') ||
          token.startsWith('--data-urlencode=')) {
        final eqIdx = token.indexOf('=');
        final data = eqIdx > 0
            ? token.substring(eqIdx + 1)
            : (i + 1 < tokens.length ? tokens[++i] : null);
        if (data != null) {
          dataParts.add(data);
        }
      } else if (token == '-F' ||
          token == '--form' ||
          token.startsWith('--form=')) {
        final formRaw = token.startsWith('--form=')
            ? token.substring('--form='.length)
            : readFlagValue(token);
        if (formRaw != null) {
          hasFormFlag = true;
          final eqIdx = formRaw.indexOf('=');
          if (eqIdx > 0) {
            formFields.add(
              KeyValuePair(
                id: nextId('frm'),
                key: formRaw.substring(0, eqIdx).trim(),
                value: formRaw.substring(eqIdx + 1).trim(),
              ),
            );
          }
        }
      } else if (token == '-G' || token == '--get') {
        forceGet = true;
      } else if (_flagsWithValueToSkip.contains(token)) {
        if (i + 1 < tokens.length) {
          i++;
        }
      } else if (!token.startsWith('-')) {
        rawUrl ??= token;
      }
    }

    if (rawUrl == null || rawUrl.trim().isEmpty) {
      return const Left<Failure, HttpRequestEntity>(
        ParseFailure('No URL found in cURL command', code: 'MISSING_URL'),
      );
    }

    final normalizedUrl = _ensureScheme(rawUrl.trim());
    final parsedUri = Uri.tryParse(normalizedUrl);
    if (parsedUri == null || parsedUri.host.isEmpty) {
      return Left<Failure, HttpRequestEntity>(
        ParseFailure(
          'Invalid URL in cURL command: $rawUrl',
          source: rawUrl,
          code: 'INVALID_URL',
        ),
      );
    }

    final queryParams = <KeyValuePair>[];
    parsedUri.queryParametersAll.forEach((key, values) {
      for (final value in values) {
        queryParams.add(
          KeyValuePair(id: nextId('qry'), key: key, value: value),
        );
      }
    });

    final baseUri = Uri(
      scheme: parsedUri.scheme,
      userInfo: parsedUri.userInfo,
      host: parsedUri.host,
      port: parsedUri.hasPort ? parsedUri.port : null,
      path: parsedUri.path,
      fragment: parsedUri.hasFragment ? parsedUri.fragment : null,
    );
    final baseUrl = baseUri.toString();

    final combinedData = dataParts.join('&');
    var method = explicitMethod ??
        (forceGet
            ? HttpMethod.get
            : (hasFormFlag || dataParts.isNotEmpty
                ? HttpMethod.post
                : HttpMethod.get));

    if (forceGet) {
      method = HttpMethod.get;
      for (final part in dataParts) {
        final eqIdx = part.indexOf('=');
        if (eqIdx > 0) {
          queryParams.add(
            KeyValuePair(
              id: nextId('qry'),
              key: Uri.decodeQueryComponent(part.substring(0, eqIdx)),
              value: Uri.decodeQueryComponent(part.substring(eqIdx + 1)),
            ),
          );
        }
      }
    }

    var bodyType = BodyType.none;
    var bodyContent = '';

    if (hasFormFlag) {
      bodyType = BodyType.formData;
    } else if (!forceGet && combinedData.isNotEmpty) {
      final contentTypeHeader = headers
          .where((h) => h.key.toLowerCase() == 'content-type')
          .map((h) => h.value.toLowerCase())
          .firstOrNull;

      if (_looksLikeJson(combinedData, contentTypeHeader)) {
        bodyType = BodyType.rawJson;
        bodyContent = _tryFormatJson(combinedData);
      } else if (contentTypeHeader != null &&
          contentTypeHeader.contains('application/x-www-form-urlencoded')) {
        bodyType = BodyType.xWwwFormUrlEncoded;
        for (final pair in combinedData.split('&')) {
          final eqIdx = pair.indexOf('=');
          if (eqIdx > 0) {
            formFields.add(
              KeyValuePair(
                id: nextId('frm'),
                key: Uri.decodeQueryComponent(pair.substring(0, eqIdx)),
                value: Uri.decodeQueryComponent(pair.substring(eqIdx + 1)),
              ),
            );
          }
        }
      } else {
        bodyType = BodyType.rawText;
        bodyContent = combinedData;
      }
    }

    return Right<Failure, HttpRequestEntity>(
      HttpRequestEntity(
        id: requestId ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: parsedUri.path.isEmpty || parsedUri.path == '/'
            ? parsedUri.host
            : '${method.label} ${parsedUri.path}',
        method: method,
        url: baseUrl,
        queryParams: queryParams,
        headers: headers,
        auth: auth,
        bodyType: bodyType,
        bodyContent: bodyContent,
        formFields: formFields,
      ),
    );
  }

  static const Set<String> _flagsWithValueToSkip = {
    '--connect-timeout',
    '-m',
    '--max-time',
    '-o',
    '--output',
    '-e',
    '--referer',
    '--resolve',
    '-x',
    '--proxy',
    '--cacert',
    '--cert',
    '--key',
  };

  static String _ensureScheme(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    return 'https://$url';
  }

  static AuthConfig? _parseAuthorizationHeader(String value) {
    final lower = value.toLowerCase();
    if (lower.startsWith('bearer ')) {
      return BearerAuth(token: value.substring(7).trim());
    }
    if (lower.startsWith('basic ')) {
      final encoded = value.substring(6).trim();
      try {
        final decoded = utf8.decode(base64Decode(encoded));
        final idx = decoded.indexOf(':');
        if (idx >= 0) {
          return BasicAuth(
            username: decoded.substring(0, idx),
            password: decoded.substring(idx + 1),
          );
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static bool _looksLikeJson(String data, String? contentType) {
    if (contentType != null && contentType.contains('application/json')) {
      return true;
    }
    final trimmed = data.trim();
    if ((trimmed.startsWith('{') && trimmed.endsWith('}')) ||
        (trimmed.startsWith('[') && trimmed.endsWith(']'))) {
      try {
        jsonDecode(trimmed);
        return true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  static String _tryFormatJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return raw;
    }
  }

  static List<String> _tokenizeShellArgs(String input) {
    final tokens = <String>[];
    final current = StringBuffer();
    var inSingleQuote = false;
    var inDoubleQuote = false;
    var hasToken = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];

      if (inSingleQuote) {
        if (ch == "'") {
          inSingleQuote = false;
        } else {
          current.write(ch);
        }
        continue;
      }

      if (inDoubleQuote) {
        if (ch == r'\' && i + 1 < input.length) {
          final next = input[i + 1];
          if (next == '"' || next == r'\' || next == r'$' || next == '`') {
            current.write(next);
            i++;
            continue;
          }
        }
        if (ch == '"') {
          inDoubleQuote = false;
        } else {
          current.write(ch);
        }
        continue;
      }

      // ANSI-C quoting: $'...'
      if (ch == r'$' && i + 1 < input.length && input[i + 1] == "'") {
        hasToken = true;
        i += 2;
        while (i < input.length && input[i] != "'") {
          if (input[i] == r'\' && i + 1 < input.length) {
            final esc = input[++i];
            switch (esc) {
              case 'n':
                current.write('\n');
              case 'r':
                current.write('\r');
              case 't':
                current.write('\t');
              default:
                current.write(esc);
            }
          } else {
            current.write(input[i]);
          }
          i++;
        }
        continue;
      }

      if (ch == "'") {
        inSingleQuote = true;
        hasToken = true;
        continue;
      }

      if (ch == '"') {
        inDoubleQuote = true;
        hasToken = true;
        continue;
      }

      if (ch == r'\' && i + 1 < input.length) {
        current.write(input[++i]);
        hasToken = true;
        continue;
      }

      if (ch.trim().isEmpty) {
        if (hasToken) {
          tokens.add(current.toString());
          current.clear();
          hasToken = false;
        }
        continue;
      }

      current.write(ch);
      hasToken = true;
    }

    if (hasToken) {
      tokens.add(current.toString());
    }

    return tokens;
  }
}
