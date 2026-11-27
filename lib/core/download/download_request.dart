import 'dart:convert';

class DownloadRequest {
  const DownloadRequest({
    required this.videoId,
    required this.mp4Url,
    this.mediaType = 'video',
    this.posterUrl,
    this.referer,
    this.userAgent,
    this.cookie,
    this.title,
    this.pageUrl,
    this.watchUrl,
    this.width,
    this.height,
    this.duration,
    this.hasAudio,
    this.creatorUsername,
    this.creatorProfileUrl,
    this.creatorAvatarUrl,
    this.creatorVerified = false,
    this.description,
    this.tags = const <String>[],
    this.views,
    this.likes,
  });

  final String videoId;
  final String mp4Url;
  final String mediaType;
  final String? posterUrl;
  final String? referer;
  final String? userAgent;
  final String? cookie;
  final String? title;
  final String? pageUrl;
  final String? watchUrl;
  final int? width;
  final int? height;
  final double? duration;
  final bool? hasAudio;
  final String? creatorUsername;
  final String? creatorProfileUrl;
  final String? creatorAvatarUrl;
  final bool creatorVerified;
  final String? description;
  final List<String> tags;
  final int? views;
  final int? likes;

  String? get tagsJson => tags.isEmpty ? null : jsonEncode(tags);

  factory DownloadRequest.fromBridgePayload(Map<String, dynamic> payload) {
    final rawVideoId = (payload['videoId'] ?? '').toString().trim();
    final rawMp4Url = (payload['mp4Url'] ?? '').toString().trim();

    if (rawMp4Url.isEmpty) {
      throw const FormatException('Missing mp4Url in JSBridge payload');
    }

    final resolvedVideoId = rawVideoId.isNotEmpty
        ? sanitizeId(rawVideoId)
        : deriveVideoIdFromUrl(rawMp4Url);

    final rawTags = <String>[];
    if (payload['tags'] is List) {
      for (final item in payload['tags'] as List) {
        final s = item?.toString().trim() ?? '';
        if (s.isNotEmpty) rawTags.add(s);
      }
    }

    return DownloadRequest(
      videoId: resolvedVideoId,
      mp4Url: rawMp4Url,
      mediaType: _nonEmpty(payload['mediaType']) ?? 'video',
      posterUrl: _nonEmpty(payload['posterUrl']),
      referer: _nonEmpty(payload['referer']) ?? 'https://www.redgifs.com/',
      userAgent: _nonEmpty(payload['userAgent']),
      cookie: _nonEmpty(payload['cookie']),
      title: _nonEmpty(payload['title']),
      pageUrl: _nonEmpty(payload['pageUrl']),
      watchUrl:
          _nonEmpty(payload['watchUrl']) ??
          'https://www.redgifs.com/watch/$resolvedVideoId',
      width: (payload['width'] as num?)?.toInt(),
      height: (payload['height'] as num?)?.toInt(),
      duration: (payload['duration'] as num?)?.toDouble(),
      hasAudio: payload['hasAudio'] is bool
          ? payload['hasAudio'] as bool
          : null,
      creatorUsername: _nonEmpty(payload['creatorUsername']),
      creatorProfileUrl: _nonEmpty(payload['creatorProfileUrl']),
      creatorAvatarUrl: _nonEmpty(payload['creatorAvatarUrl']),
      creatorVerified: payload['creatorVerified'] == true,
      description: _nonEmpty(payload['description']),
      tags: rawTags,
      views: (payload['views'] as num?)?.toInt(),
      likes: (payload['likes'] as num?)?.toInt(),
    );
  }

  Map<String, String> buildHeaders() {
    final headers = <String, String>{
      'Accept': '*/*',
      'Referer': referer ?? 'https://www.redgifs.com/',
      'Origin': 'https://www.redgifs.com',
    };
    if (userAgent != null && userAgent!.isNotEmpty) {
      headers['User-Agent'] = userAgent!;
    }
    if (cookie != null && cookie!.isNotEmpty) {
      headers['Cookie'] = cookie!;
    }
    return headers;
  }

  String suggestedFileName() {
    final safeId = sanitizeId(videoId);
    final uri = Uri.tryParse(mp4Url);
    final pathLower = uri?.path.toLowerCase() ?? '';
    String ext = 'mp4';
    for (final candidate in const [
      'webm',
      'm4v',
      'mp4',
      'jpg',
      'jpeg',
      'png',
      'webp',
      'gif',
    ]) {
      if (pathLower.endsWith('.$candidate')) {
        ext = candidate;
        break;
      }
    }
    return 'redgift_$safeId.$ext';
  }

  static String sanitizeId(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return cleaned.isEmpty ? 'video_${raw.hashCode.abs()}' : cleaned;
  }

  static String deriveVideoIdFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last;
      final dotIndex = last.indexOf('.');
      final stem = dotIndex > 0 ? last.substring(0, dotIndex) : last;
      if (stem.isNotEmpty) {
        return sanitizeId(stem);
      }
    }
    return 'video_${url.hashCode.abs()}';
  }

  static String? _nonEmpty(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }
}
