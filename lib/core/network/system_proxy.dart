import 'dart:io';

class ProxyEndpoint {
  const ProxyEndpoint({required this.host, required this.port});

  final String host;
  final int port;

  @override
  String toString() => '$host:$port';
}

class SystemProxyDetector {
  static Future<ProxyEndpoint?> detect() async {
    // On iOS, URLSession automatically follows the OS proxy/VPN configuration.
    if (Platform.isIOS) {
      return null;
    }

    final env = Platform.environment;
    for (final key in const [
      'HTTPS_PROXY',
      'https_proxy',
      'HTTP_PROXY',
      'http_proxy',
    ]) {
      final parsed = parseProxyString(env[key]);
      if (parsed != null) return parsed;
    }

    if (Platform.isWindows) {
      return _detectWindowsRegistryProxy();
    }

    if (Platform.isMacOS) {
      return _detectMacOsScutilProxy();
    }

    return null;
  }

  static ProxyEndpoint? parseProxyString(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    // Handle Windows per-scheme format like "http=127.0.0.1:8080;https=127.0.0.1:8080"
    if (trimmed.contains('=')) {
      String? httpsCandidate;
      String? httpCandidate;
      for (final part in trimmed.split(';')) {
        final idx = part.indexOf('=');
        if (idx <= 0) continue;
        final scheme = part.substring(0, idx).trim().toLowerCase();
        final value = part.substring(idx + 1).trim();
        if (scheme == 'https') {
          httpsCandidate = value;
        } else if (scheme == 'http') {
          httpCandidate = value;
        }
      }
      final chosen = httpsCandidate ?? httpCandidate;
      if (chosen != null) {
        return parseProxyString(chosen);
      }
      return null;
    }

    final normalized = trimmed.contains('://') ? trimmed : 'http://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null || uri.host.isEmpty || !uri.hasPort || uri.port <= 0) {
      return null;
    }
    return ProxyEndpoint(host: uri.host, port: uri.port);
  }

  static ProxyEndpoint? parseMacOsScutilOutput(String output) {
    final map = <String, String>{};
    for (final line in output.split('\n')) {
      final match = RegExp(r'^\s*(\w+)\s*:\s*(.+?)\s*$').firstMatch(line);
      if (match != null) {
        map[match.group(1)!] = match.group(2)!;
      }
    }

    if (map['HTTPSEnable'] == '1') {
      final host = map['HTTPSProxy'];
      final port = int.tryParse(map['HTTPSPort'] ?? '');
      if (host != null && host.isNotEmpty && port != null && port > 0) {
        return ProxyEndpoint(host: host, port: port);
      }
    }

    if (map['HTTPEnable'] == '1') {
      final host = map['HTTPProxy'];
      final port = int.tryParse(map['HTTPPort'] ?? '');
      if (host != null && host.isNotEmpty && port != null && port > 0) {
        return ProxyEndpoint(host: host, port: port);
      }
    }

    return null;
  }

  static Future<ProxyEndpoint?> _detectWindowsRegistryProxy() async {
    try {
      const regKey =
          r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings';
      final enableRes = await Process.run('reg', [
        'query',
        regKey,
        '/v',
        'ProxyEnable',
      ]);
      if (enableRes.exitCode != 0) return null;
      final enableOut = enableRes.stdout.toString();
      if (!RegExp(r'ProxyEnable\s+REG_DWORD\s+0x0*1\b', caseSensitive: false)
          .hasMatch(enableOut)) {
        return null;
      }

      final serverRes = await Process.run('reg', [
        'query',
        regKey,
        '/v',
        'ProxyServer',
      ]);
      if (serverRes.exitCode != 0) return null;
      final serverOut = serverRes.stdout.toString();
      final match = RegExp(
        r'ProxyServer\s+REG_SZ\s+(.+)',
        caseSensitive: false,
      ).firstMatch(serverOut);
      if (match == null) return null;
      return parseProxyString(match.group(1));
    } catch (_) {
      return null;
    }
  }

  static Future<ProxyEndpoint?> _detectMacOsScutilProxy() async {
    try {
      final res = await Process.run('scutil', ['--proxy']);
      if (res.exitCode != 0) return null;
      return parseMacOsScutilOutput(res.stdout.toString());
    } catch (_) {
      return null;
    }
  }
}
