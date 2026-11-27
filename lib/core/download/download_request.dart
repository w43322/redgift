class DownloadRequest {
  const DownloadRequest({
    required this.videoId,
    required this.mp4Url,
    this.posterUrl,
    this.referer,
    this.userAgent,
    this.cookie,
    this.title,
    this.pageUrl,
  });

  final String videoId;
  final String mp4Url;
  final String? posterUrl;
  final String? referer;
  final String? userAgent;
  final String? cookie;
  final String? title;
  final String? pageUrl;

  factory DownloadRequest.fromBridgePayload(Map<String, dynamic> payload) {
    final rawVideoId = (payload['videoId'] ?? '').toString().trim();
    final rawMp4Url = (payload['mp4Url'] ?? '').toString().trim();

    if (rawMp4Url.isEmpty) {
      throw const FormatException('Missing mp4Url in JSBridge payload');
    }

    final resolvedVideoId = rawVideoId.isNotEmpty
        ? sanitizeId(rawVideoId)
        : deriveVideoIdFromUrl(rawMp4Url);

    return DownloadRequest(
      videoId: resolvedVideoId,
      mp4Url: rawMp4Url,
      posterUrl: _nonEmpty(payload['posterUrl']),
      referer: _nonEmpty(payload['referer']) ?? 'https://www.redgifs.com/',
      userAgent: _nonEmpty(payload['userAgent']),
      cookie: _nonEmpty(payload['cookie']),
      title: _nonEmpty(payload['title']),
      pageUrl: _nonEmpty(payload['pageUrl']),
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
    final ext = pathLower.endsWith('.webm')
        ? 'webm'
        : pathLower.endsWith('.m4v')
        ? 'm4v'
        : 'mp4';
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
