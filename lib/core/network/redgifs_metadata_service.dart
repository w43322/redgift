import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../settings/app_settings.dart';
import '../storage/app_database.dart';
import 'system_proxy.dart';

class NicheMetadata {
  const NicheMetadata({
    required this.id,
    required this.name,
    this.thumbnailUrl,
  });

  final String id;
  final String name;
  final String? thumbnailUrl;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
  };

  factory NicheMetadata.fromJson(Map<String, dynamic> json) {
    return NicheMetadata(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? json['id'] ?? '').toString(),
      thumbnailUrl: json['thumbnailUrl']?.toString() ??
          json['thumbnail']?.toString(),
    );
  }
}

class RedgifsMetadataResult {
  const RedgifsMetadataResult._({
    this.companion,
    this.isRemoteDeleted = false,
  });

  factory RedgifsMetadataResult.found(DownloadRecordsCompanion companion) =>
      RedgifsMetadataResult._(companion: companion);

  factory RedgifsMetadataResult.deleted() =>
      const RedgifsMetadataResult._(isRemoteDeleted: true);

  final DownloadRecordsCompanion? companion;
  final bool isRemoteDeleted;
}

class RedgifsMetadataService {
  static const String _authUrl = 'https://api.redgifs.com/v2/auth/temporary';
  static const String _gifBaseUrl = 'https://api.redgifs.com/v2/gifs/';

  String? _cachedToken;

  Future<RedgifsMetadataResult?> fetchMetadata(
    String videoId, {
    AppSettingsController? settings,
  }) async {
    final cleanId = videoId.trim().toLowerCase();
    if (cleanId.isEmpty) return null;

    final client = await _createHttpClient(settings);
    try {
      var token = _cachedToken ?? await _fetchTemporaryToken(client);
      if (token == null) return null;

      var response = await _getJson(
        client,
        Uri.parse('$_gifBaseUrl$cleanId?views=yes'),
        token: token,
      );

      // Refresh token once on 401.
      if (response.statusCode == 401) {
        _cachedToken = null;
        token = await _fetchTemporaryToken(client);
        if (token == null) return null;
        response = await _getJson(
          client,
          Uri.parse('$_gifBaseUrl$cleanId?views=yes'),
          token: token,
        );
      }

      if (response.statusCode == 404 || response.statusCode == 410) {
        return RedgifsMetadataResult.deleted();
      }
      if (response.statusCode != 200 || response.body == null) {
        return null;
      }

      final companion = parseApiResponse(response.body!);
      if (companion == null) return null;
      return RedgifsMetadataResult.found(companion);
    } catch (_) {
      return null;
    } finally {
      client.close(force: false);
    }
  }

  static DownloadRecordsCompanion? parseApiResponse(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return null;

    final gif = decoded['gif'];
    if (gif is! Map<String, dynamic>) return null;
    final user = decoded['user'] is Map<String, dynamic>
        ? decoded['user'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final id = (gif['id'] ?? '').toString().trim();
    final typeNum = (gif['type'] as num?)?.toInt();
    final mediaType = gif['gallery'] != null
        ? 'gallery'
        : typeNum == 2
        ? 'image'
        : 'video';

    final urls = gif['urls'] is Map<String, dynamic>
        ? gif['urls'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final posterUrl =
        _nonEmpty(urls['poster']) ??
        _nonEmpty(urls['thumbnail']) ??
        _nonEmpty(urls['hd']);

    final createEpoch = (gif['createDate'] as num?)?.toInt();
    final publishedAt = createEpoch != null && createEpoch > 0
        ? DateTime.fromMillisecondsSinceEpoch(createEpoch * 1000, isUtc: true)
            .toLocal()
        : null;

    final creatorUsername =
        _nonEmpty(user['username']) ?? _nonEmpty(gif['userName']);
    final creatorDisplayName = _nonEmpty(user['name']) ?? creatorUsername;
    final creatorProfileUrl =
        _nonEmpty(user['url']) ??
        (creatorUsername != null
            ? 'https://www.redgifs.com/users/$creatorUsername'
            : null);
    final creatorAvatarUrl = _nonEmpty(user['profileImageUrl']);
    final creatorVerified =
        user['verified'] == true || gif['verified'] == true;

    final description = _nonEmpty(gif['description']);
    final tags = <String>[];
    if (gif['tags'] is List) {
      for (final t in gif['tags'] as List) {
        final s = t?.toString().trim() ?? '';
        if (s.isNotEmpty) tags.add(s);
      }
    }

    final niches = <Map<String, dynamic>>[];
    if (decoded['niches'] is List && (decoded['niches'] as List).isNotEmpty) {
      for (final n in decoded['niches'] as List) {
        if (n is Map) {
          final nId = (n['id'] ?? '').toString().trim();
          final nName = (n['name'] ?? nId).toString().trim();
          if (nId.isNotEmpty || nName.isNotEmpty) {
            niches.add(
              NicheMetadata(
                id: nId.isNotEmpty ? nId : nName,
                name: nName.isNotEmpty ? nName : nId,
                thumbnailUrl: _nonEmpty(n['thumbnail']),
              ).toJson(),
            );
          }
        }
      }
    } else if (gif['niches'] is List) {
      for (final n in gif['niches'] as List) {
        final s = n?.toString().trim() ?? '';
        if (s.isNotEmpty) {
          niches.add(NicheMetadata(id: s, name: s).toJson());
        }
      }
    }

    final title = description != null
        ? description.split('\n').first.trim().substring(
            0,
            description.split('\n').first.trim().length.clamp(0, 120),
          )
        : (tags.isNotEmpty ? tags.take(4).join(' · ') : null);

    final now = DateTime.now();
    return DownloadRecordsCompanion(
      posterUrl: posterUrl != null ? Value(posterUrl) : const Value.absent(),
      title: title != null && title.isNotEmpty
          ? Value(title)
          : const Value.absent(),
      mediaType: Value(mediaType),
      watchUrl: id.isNotEmpty
          ? Value('https://www.redgifs.com/watch/$id')
          : const Value.absent(),
      width: (gif['width'] as num?) != null
          ? Value((gif['width'] as num).toInt())
          : const Value.absent(),
      height: (gif['height'] as num?) != null
          ? Value((gif['height'] as num).toInt())
          : const Value.absent(),
      duration: (gif['duration'] as num?) != null
          ? Value((gif['duration'] as num).toDouble())
          : const Value.absent(),
      hasAudio: gif['hasAudio'] is bool
          ? Value(gif['hasAudio'] as bool)
          : const Value.absent(),
      publishedAt: publishedAt != null
          ? Value(publishedAt)
          : const Value.absent(),
      creatorUsername: creatorUsername != null
          ? Value(creatorUsername)
          : const Value.absent(),
      creatorDisplayName: creatorDisplayName != null
          ? Value(creatorDisplayName)
          : const Value.absent(),
      creatorProfileUrl: creatorProfileUrl != null
          ? Value(creatorProfileUrl)
          : const Value.absent(),
      creatorAvatarUrl: creatorAvatarUrl != null
          ? Value(creatorAvatarUrl)
          : const Value.absent(),
      creatorVerified: Value(creatorVerified),
      description: description != null
          ? Value(description)
          : const Value.absent(),
      tagsJson: Value(jsonEncode(tags)),
      nichesJson: Value(jsonEncode(niches)),
      views: (gif['views'] as num?) != null
          ? Value((gif['views'] as num).toInt())
          : const Value.absent(),
      likes: (gif['likes'] as num?) != null
          ? Value((gif['likes'] as num).toInt())
          : const Value.absent(),
      isRemoteDeleted: const Value(false),
      metadataUpdatedAt: Value(now),
      rawMetadataJson: Value(rawJson),
      updatedAt: Value(now),
    );
  }

  Future<HttpClient> _createHttpClient(AppSettingsController? settings) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    final mode = settings?.proxyMode ?? ProxyMode.system;

    ProxyEndpoint? proxy;
    if (mode == ProxyMode.manual && settings != null) {
      final host = settings.manualProxyHost.trim();
      final port = settings.manualProxyPort;
      if (host.isNotEmpty && port > 0 && port <= 65535) {
        proxy = ProxyEndpoint(host: host, port: port);
      }
    } else if (mode == ProxyMode.system) {
      proxy = await SystemProxyDetector.detect();
    }

    if (mode == ProxyMode.direct) {
      client.findProxy = (_) => 'DIRECT';
    } else if (proxy != null) {
      final proxyDirective = 'PROXY ${proxy.host}:${proxy.port}';
      client.findProxy = (_) => proxyDirective;
    }

    return client;
  }

  Future<String?> _fetchTemporaryToken(HttpClient client) async {
    final res = await _getJson(client, Uri.parse(_authUrl));
    if (res.statusCode != 200 || res.body == null) return null;
    final decoded = jsonDecode(res.body!);
    if (decoded is Map && decoded['token'] is String) {
      final token = (decoded['token'] as String).trim();
      if (token.isNotEmpty) {
        _cachedToken = token;
        return token;
      }
    }
    return null;
  }

  Future<({int statusCode, String? body})> _getJson(
    HttpClient client,
    Uri uri, {
    String? token,
  }) async {
    final req = await client.getUrl(uri);
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    req.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0');
    if (token != null && token.isNotEmpty) {
      req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    final res = await req.close().timeout(const Duration(seconds: 15));
    final body = await res.transform(utf8.decoder).join();
    return (statusCode: res.statusCode, body: body);
  }

  static String? _nonEmpty(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }
}
