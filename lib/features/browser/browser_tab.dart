import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/download/download_manager.dart';
import '../../core/download/download_request.dart';
import '../../core/settings/app_settings.dart';
import '../../core/storage/app_database.dart';
import 'browser_bridge.dart';
import 'browser_controls_controller.dart';
import 'fly_to_downloads_overlay.dart';

class BrowserTab extends StatefulWidget {
  const BrowserTab({
    super.key,
    required this.database,
    required this.downloadManager,
    required this.settings,
    this.webViewEnvironment,
    this.controlsController,
    this.downloadsTargetKey,
    this.onDownloadAnimationArrived,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;
  final AppSettingsController settings;
  final WebViewEnvironment? webViewEnvironment;
  final BrowserControlsController? controlsController;
  final GlobalKey? downloadsTargetKey;
  final VoidCallback? onDownloadAnimationArrived;

  @override
  State<BrowserTab> createState() => _BrowserTabState();
}

class _BrowserTabState extends State<BrowserTab> {
  final BrowserBridge _bridge = BrowserBridge();
  final GlobalKey _webViewKey = GlobalKey();

  InAppWebViewController? _controller;
  String _currentUrl = BrowserBridge.redgifsHomeUrl;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onSettingsChanged);
  }

  @override
  void didUpdateWidget(covariant BrowserTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings != widget.settings) {
      oldWidget.settings.removeListener(_onSettingsChanged);
      widget.settings.addListener(_onSettingsChanged);
      _applyHideOptions();
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    _injectOverlay(forceReloadAssets: true);
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    widget.controlsController?.detach();
    super.dispose();
  }

  void _onSettingsChanged() {
    _applyHideOptions();
  }

  Future<void> _injectOverlay({bool forceReloadAssets = false}) async {
    final controller = _controller;
    if (controller == null) return;

    try {
      final css = await _bridge.loadOverlayCss(
        forceReload: forceReloadAssets,
      );
      await controller.evaluateJavascript(
        source: _bridge.buildInjectStyleJs(css),
      );
    } catch (_) {
      // Ignore style injection errors when page is mid-navigation.
    }

    try {
      final js = await _bridge.loadInjectorScript(
        forceReload: forceReloadAssets,
      );
      await controller.evaluateJavascript(source: js);
    } catch (_) {
      // Ignore script injection errors when page is mid-navigation.
    }

    await _applyHideOptions();
  }

  Future<void> _applyHideOptions() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.evaluateJavascript(
        source: _bridge.buildApplyHideOptionsJs(
          widget.settings.hiddenPageElements,
        ),
      );
    } catch (_) {
      // WebView may not be ready yet.
    }
  }

  Future<void> _downloadActiveMedia() async {
    final controller = _controller;
    if (controller == null) {
      _showToast('Browser is not ready yet');
      return;
    }

    try {
      // Ensure helper script is loaded before extracting.
      final raw = await controller.evaluateJavascript(
        source: _bridge.buildExtractActiveMediaJs(),
      );
      if (raw == null) {
        _showToast('Could not read active player from page');
        return;
      }

      final jsonString = raw is String ? raw : jsonEncode(raw);
      final decoded = jsonDecode(jsonString);
      if (decoded is! Map) {
        _showToast('Invalid media metadata');
        return;
      }

      final payload = Map<String, dynamic>.from(decoded);
      if (payload['error'] != null) {
        _showToast(payload['error'].toString());
        return;
      }

      final pageUrl = (payload['referer'] ?? _currentUrl).toString();
      final mergedCookie = await _mergeWebViewCookies(
        pageUrl,
        payload['cookie']?.toString(),
      );
      payload['cookie'] = mergedCookie;

      final request = DownloadRequest.fromBridgePayload(payload);
      final result = await widget.downloadManager.enqueueDownload(request);
      if (result.outcome == EnqueueOutcome.enqueued) {
        unawaited(_launchFlyAnimation(payload));
      }
      _showToast(result.message);
    } catch (e) {
      _showToast('Failed to download active media: $e');
    }
  }

  Future<void> _launchFlyAnimation(Map<String, dynamic> payload) async {
    if (!mounted) return;
    final controller = _controller;
    final targetKey = widget.downloadsTargetKey;
    final webViewBox =
        _webViewKey.currentContext?.findRenderObject() as RenderBox?;
    if (controller == null ||
        targetKey == null ||
        webViewBox == null ||
        !webViewBox.hasSize) {
      widget.onDownloadAnimationArrived?.call();
      return;
    }

    final webOrigin = webViewBox.localToGlobal(Offset.zero);
    final webSize = webViewBox.size;

    late final Rect localRect;
    final rawRect = payload['rect'];
    if (rawRect is Map) {
      final rectLeft = (rawRect['left'] as num?)?.toDouble() ?? 0;
      final rectTop = (rawRect['top'] as num?)?.toDouble() ?? 0;
      final rectWidth = (rawRect['width'] as num?)?.toDouble() ?? 160;
      final rectHeight = (rawRect['height'] as num?)?.toDouble() ?? 200;
      localRect = Rect.fromLTWH(rectLeft, rectTop, rectWidth, rectHeight);
    } else {
      localRect = Rect.fromCenter(
        center: Offset(webSize.width / 2, webSize.height / 2),
        width: 180,
        height: 220,
      );
    }

    final sourceRect = localRect.shift(webOrigin);

    // Capture full WebView without `rect` to avoid WebView2 DevTools clip zoom.
    final Uint8List? fullBytes = await controller.takeScreenshot(
      screenshotConfiguration: ScreenshotConfiguration(
        compressFormat: CompressFormat.JPEG,
        quality: 75,
      ),
    );

    ui.Image? fullImage;
    Rect? imageCropRect;
    if (fullBytes != null && fullBytes.isNotEmpty) {
      try {
        final codec = await ui.instantiateImageCodec(fullBytes);
        final frame = await codec.getNextFrame();
        fullImage = frame.image;
        codec.dispose();

        final scaleX = fullImage.width / webSize.width;
        final scaleY = fullImage.height / webSize.height;
        final cropLeft = (localRect.left * scaleX).clamp(
          0.0,
          fullImage.width.toDouble() - 1,
        );
        final cropTop = (localRect.top * scaleY).clamp(
          0.0,
          fullImage.height.toDouble() - 1,
        );
        final cropWidth = (localRect.width * scaleX).clamp(
          1.0,
          fullImage.width.toDouble() - cropLeft,
        );
        final cropHeight = (localRect.height * scaleY).clamp(
          1.0,
          fullImage.height.toDouble() - cropTop,
        );
        imageCropRect = Rect.fromLTWH(cropLeft, cropTop, cropWidth, cropHeight);
      } catch (_) {
        fullImage?.dispose();
        fullImage = null;
        imageCropRect = null;
      }
    }

    if (!mounted) {
      fullImage?.dispose();
      return;
    }

    FlyToDownloadsOverlay.launch(
      context: context,
      sourceRect: sourceRect,
      targetKey: targetKey,
      fullImage: fullImage,
      imageCropRect: imageCropRect,
      onArrived: widget.onDownloadAnimationArrived,
    );
  }

  Future<DomSnapshotResult?> _captureDomSnapshot() async {
    final controller = _controller;
    if (controller == null) return null;

    final raw = await controller.evaluateJavascript(
      source: _bridge.buildDomSnapshotJs(),
    );
    if (raw == null) return null;

    final jsonString = raw is String ? raw : jsonEncode(raw);
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) return null;

    final html = (decoded['html'] ?? '').toString();
    final summaryMap = Map<String, dynamic>.from(decoded)..remove('html');
    final cookies = await _readCookies(BrowserBridge.redgifsHomeUrl);
    summaryMap['cookieNames'] = cookies.keys.toList();
    final prettySummary = const JsonEncoder.withIndent(
      '  ',
    ).convert(summaryMap);

    final debugDir = await _resolveDebugDir();
    await debugDir.create(recursive: true);

    final summaryFile = File(p.join(debugDir.path, 'dom_summary.json'));
    final htmlFile = File(p.join(debugDir.path, 'page_snapshot.html'));

    await summaryFile.writeAsString(prettySummary);
    await htmlFile.writeAsString(html);

    return DomSnapshotResult(
      url: (decoded['url'] ?? _currentUrl).toString(),
      summaryPath: summaryFile.path,
      htmlPath: htmlFile.path,
      landmarkCount: (decoded['landmarkCount'] as num?)?.toInt() ?? 0,
      htmlBytes: utf8.encode(html).length,
    );
  }

  Future<Directory> _resolveDebugDir() async {
    final cwd = Directory.current;
    if (await File(p.join(cwd.path, 'pubspec.yaml')).exists()) {
      return Directory(p.join(cwd.path, '.debug'));
    }
    final supportDir = await getApplicationSupportDirectory();
    return Directory(p.join(supportDir.path, 'debug'));
  }

  Future<void> _refreshNavState() async {
    final controller = _controller;
    if (controller == null) return;
    final canBack = await controller.canGoBack();
    final canForward = await controller.canGoForward();
    final url = await controller.getUrl();
    if (!mounted) return;
    if (url != null) {
      _currentUrl = url.toString();
    }
    widget.controlsController?.updateNavigation(
      canGoBack: canBack,
      canGoForward: canForward,
    );
  }

  CookieManager get _cookieManager =>
      CookieManager.instance(webViewEnvironment: widget.webViewEnvironment);

  Future<Map<String, String>> _readCookies(String url) async {
    final result = <String, String>{};
    try {
      final cookies = await _cookieManager.getCookies(url: WebUri(url));
      for (final cookie in cookies) {
        result[cookie.name] = '${cookie.value}';
      }
    } catch (_) {}
    return result;
  }

  Future<void> _refreshSessionState() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      final raw = await controller.evaluateJavascript(
        source: _bridge.buildReadSessionJs(),
      );
      if (raw == null || !mounted) return;
      final jsonStr = raw is String ? raw : jsonEncode(raw);
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map) {
        final isLoggedIn = decoded['isLoggedIn'] == true;
        final rawUser = decoded['username']?.toString().trim();
        final username = (rawUser != null && rawUser.isNotEmpty)
            ? rawUser
            : null;
        widget.controlsController?.updateSessionInfo(
          BrowserSessionInfo(isLoggedIn: isLoggedIn, username: username),
        );
      }
    } catch (_) {}
  }

  Future<void> _openSignIn() async {
    final controller = _controller;
    if (controller == null) return;
    await controller.loadUrl(
      urlRequest: URLRequest(url: WebUri(BrowserBridge.redgifsLoginUrl)),
    );
  }

  Future<void> _clearSession() async {
    final controller = _controller;
    try {
      await _cookieManager.deleteAllCookies();
    } catch (_) {}
    if (controller != null) {
      try {
        await controller.evaluateJavascript(
          source: _bridge.buildClearWebStorageJs(),
        );
      } catch (_) {}
      try {
        await InAppWebViewController.clearAllCache();
      } catch (_) {}
      await controller.loadUrl(
        urlRequest: URLRequest(url: WebUri(BrowserBridge.redgifsHomeUrl)),
      );
    }
    widget.controlsController?.updateSessionInfo(BrowserSessionInfo.guest);
  }

  Future<bool> _handleCreateWindow(
    InAppWebViewController controller,
    CreateWindowAction createWindowAction,
  ) async {
    if (!mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          clipBehavior: Clip.antiAlias,
          insetPadding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 520,
            height: 680,
            child: Column(
              children: [
                AppBar(
                  automaticallyImplyLeading: false,
                  title: const Text('Sign In'),
                  actions: [
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Expanded(
                  child: InAppWebView(
                    windowId: createWindowAction.windowId,
                    webViewEnvironment: widget.webViewEnvironment,
                    initialSettings: InAppWebViewSettings(
                      javaScriptEnabled: true,
                      javaScriptCanOpenWindowsAutomatically: true,
                    ),
                    onCloseWindow: (_) {
                      if (Navigator.of(dialogContext).canPop()) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    await _refreshSessionState();
    return true;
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

    final nativeCookies = await _readCookies(pageUrl);
    parts.addAll(nativeCookies);

    if (parts.isEmpty) return documentCookie;
    return parts.entries.map((e) => '${e.key}=${e.value}').join('; ');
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
    return KeyedSubtree(
      key: _webViewKey,
      child: InAppWebView(
        webViewEnvironment: widget.webViewEnvironment,
        initialUrlRequest: URLRequest(url: WebUri(BrowserBridge.redgifsHomeUrl)),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
          javaScriptCanOpenWindowsAutomatically: true,
          supportMultipleWindows: true,
          mediaPlaybackRequiresUserGesture: false,
          allowsInlineMediaPlayback: true,
          allowsPictureInPictureMediaPlayback: true,
          transparentBackground: true,
          useOnDownloadStart: true,
        ),
        onWebViewCreated: (controller) {
          _controller = controller;
          widget.controlsController?.attach(
            onBack: () async => controller.goBack(),
            onForward: () async => controller.goForward(),
            onReload: () async => controller.reload(),
            onGoHome: () async => controller.loadUrl(
              urlRequest: URLRequest(url: WebUri(BrowserBridge.redgifsHomeUrl)),
            ),
            onDownloadActiveMedia: _downloadActiveMedia,
            onOpenSignIn: _openSignIn,
            onClearSession: _clearSession,
            onRefreshSession: _refreshSessionState,
            onCaptureDomSnapshot: _captureDomSnapshot,
          );
        },
        onCreateWindow: _handleCreateWindow,
        onLoadStop: (_, _) async {
          await _refreshNavState();
          await _injectOverlay();
          await _refreshSessionState();
        },
        onUpdateVisitedHistory: (_, _, _) async {
          await _refreshNavState();
          await _injectOverlay();
          await _refreshSessionState();
        },
      ),
    );
  }
}
