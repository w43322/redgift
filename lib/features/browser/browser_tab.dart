import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../core/download/download_manager.dart';
import '../../core/download/download_request.dart';
import '../../core/storage/app_database.dart';
import 'browser_bridge.dart';

class BrowserTab extends StatefulWidget {
  const BrowserTab({
    super.key,
    required this.database,
    required this.downloadManager,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;

  @override
  State<BrowserTab> createState() => _BrowserTabState();
}

class _BrowserTabState extends State<BrowserTab> {
  final BrowserBridge _bridge = BrowserBridge();

  InAppWebViewController? _controller;
  StreamSubscription<Set<String>>? _downloadsSub;
  StreamSubscription<Set<String>>? _favoritesSub;

  Set<String> _downloadedIds = <String>{};
  Set<String> _favoriteIds = <String>{};

  double _loadProgress = 0;
  bool _canGoBack = false;
  bool _canGoForward = false;
  String _currentUrl = BrowserBridge.redgifsHomeUrl;

  @override
  void initState() {
    super.initState();
    _downloadsSub = widget.database.watchTrackedDownloadVideoIds().listen((
      ids,
    ) {
      _downloadedIds = ids;
      _syncStateToWebView();
    });
    _favoritesSub = widget.database.watchFavoriteVideoIds().listen((ids) {
      _favoriteIds = ids;
      _syncStateToWebView();
    });
  }

  @override
  void dispose() {
    _downloadsSub?.cancel();
    _favoritesSub?.cancel();
    super.dispose();
  }

  Future<void> _injectOverlay() async {
    final controller = _controller;
    if (controller == null) return;

    try {
      final css = await _bridge.loadOverlayCss();
      final js = await _bridge.loadInjectorScript();
      await controller.injectCSSCode(source: css);
      await controller.evaluateJavascript(source: js);
      await _syncStateToWebView();
    } catch (_) {
      // Ignore injection errors when page is mid-navigation.
    }
  }

  Future<void> _syncStateToWebView() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.evaluateJavascript(
        source: _bridge.buildSyncStateJs(
          downloadedIds: _downloadedIds,
          favoriteIds: _favoriteIds,
        ),
      );
    } catch (_) {
      // WebView may not be ready yet.
    }
  }

  Future<void> _refreshNavState() async {
    final controller = _controller;
    if (controller == null) return;
    final canBack = await controller.canGoBack();
    final canForward = await controller.canGoForward();
    final url = await controller.getUrl();
    if (!mounted) return;
    setState(() {
      _canGoBack = canBack;
      _canGoForward = canForward;
      if (url != null) {
        _currentUrl = url.toString();
      }
    });
  }

  Future<String?> _mergeWebViewCookies(
    String pageUrl,
    String? documentCookie,
  ) async {
    final parts = <String, String>{};
    if (documentCookie != null && documentCookie.isNotEmpty) {
      for (final pair in documentCookie.split(';')) {
        final idx = pair.indexOf('=');
        if (idx > 0) {
          parts[pair.substring(0, idx).trim()] = pair.substring(idx + 1).trim();
        }
      }
    }

    try {
      final cookies = await CookieManager.instance().getCookies(
        url: WebUri(pageUrl),
      );
      for (final cookie in cookies) {
        parts[cookie.name] = '${cookie.value}';
      }
    } catch (_) {
      // Fallback to document.cookie when platform CookieManager is unavailable.
    }

    if (parts.isEmpty) return documentCookie;
    return parts.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  Future<Map<String, dynamic>> _handleDownloadBridge(List<dynamic> args) async {
    if (args.isEmpty || args.first is! Map) {
      _showToast('Invalid download parameters');
      return {'ok': false, 'message': 'Invalid payload'};
    }

    final payload = Map<String, dynamic>.from(args.first as Map);
    if (payload['error'] != null) {
      final msg = payload['error'].toString();
      _showToast(msg);
      return {'ok': false, 'message': msg};
    }

    try {
      final pageUrl = (payload['referer'] ?? _currentUrl).toString();
      final mergedCookie = await _mergeWebViewCookies(
        pageUrl,
        payload['cookie']?.toString(),
      );
      payload['cookie'] = mergedCookie;

      final request = DownloadRequest.fromBridgePayload(payload);
      final result = await widget.downloadManager.enqueueDownload(request);
      _showToast(result.message);
      return {
        'ok': result.outcome == EnqueueOutcome.enqueued,
        'outcome': result.outcome.name,
        'message': result.message,
      };
    } catch (e) {
      final msg = 'Failed to parse video metadata: $e';
      _showToast(msg);
      return {'ok': false, 'message': msg};
    }
  }

  Future<Map<String, dynamic>> _handleFavoriteBridge(List<dynamic> args) async {
    if (args.isEmpty || args.first is! Map) {
      return {'ok': false};
    }
    final payload = Map<String, dynamic>.from(args.first as Map);
    final mp4Url = (payload['mp4Url'] ?? '').toString().trim();
    final rawId = (payload['videoId'] ?? '').toString().trim();
    final videoId = rawId.isNotEmpty
        ? DownloadRequest.sanitizeId(rawId)
        : (mp4Url.isNotEmpty
              ? DownloadRequest.deriveVideoIdFromUrl(mp4Url)
              : '');

    if (videoId.isEmpty) {
      _showToast('Could not detect video ID');
      return {'ok': false};
    }

    final added = await widget.database.toggleFavorite(
      videoId: videoId,
      mp4Url: mp4Url,
      posterUrl: payload['posterUrl']?.toString(),
      title: payload['title']?.toString(),
      pageUrl: payload['pageUrl']?.toString() ?? _currentUrl,
    );
    _showToast(added ? 'Added to favorites' : 'Removed from favorites');
    return {'ok': true, 'favorited': added};
  }

  void _showToast(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                bottom: BorderSide(
                  color: theme.dividerColor.withValues(alpha: 0.25),
                ),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Back',
                  iconSize: 20,
                  onPressed: _canGoBack ? () => _controller?.goBack() : null,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
                IconButton(
                  tooltip: 'Forward',
                  iconSize: 20,
                  onPressed: _canGoForward
                      ? () => _controller?.goForward()
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios_rounded),
                ),
                Expanded(
                  child: Text(
                    'redgift',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Reload',
                  iconSize: 20,
                  onPressed: () => _controller?.reload(),
                  icon: const Icon(Icons.refresh_rounded),
                ),
                IconButton(
                  tooltip: 'RedGifs Home',
                  iconSize: 20,
                  onPressed: () => _controller?.loadUrl(
                    urlRequest: URLRequest(
                      url: WebUri(BrowserBridge.redgifsHomeUrl),
                    ),
                  ),
                  icon: const Icon(Icons.home_outlined),
                ),
              ],
            ),
          ),
          if (_loadProgress > 0 && _loadProgress < 1.0)
            LinearProgressIndicator(value: _loadProgress, minHeight: 2),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(
                url: WebUri(BrowserBridge.redgifsHomeUrl),
              ),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true,
                allowsPictureInPictureMediaPlayback: true,
                transparentBackground: true,
                useOnDownloadStart: true,
              ),
              onWebViewCreated: (controller) {
                _controller = controller;
                controller.addJavaScriptHandler(
                  handlerName: BrowserBridge.downloadHandlerName,
                  callback: _handleDownloadBridge,
                );
                controller.addJavaScriptHandler(
                  handlerName: BrowserBridge.favoriteHandlerName,
                  callback: _handleFavoriteBridge,
                );
              },
              onProgressChanged: (_, progress) {
                if (!mounted) return;
                setState(() {
                  _loadProgress = progress / 100.0;
                });
              },
              onLoadStop: (_, _) async {
                await _refreshNavState();
                await _injectOverlay();
              },
              onUpdateVisitedHistory: (_, _, _) async {
                await _refreshNavState();
                await _injectOverlay();
              },
            ),
          ),
        ],
      ),
    );
  }
}
