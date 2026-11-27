import 'package:flutter/foundation.dart';

class DomSnapshotResult {
  const DomSnapshotResult({
    required this.url,
    required this.summaryPath,
    required this.htmlPath,
    required this.landmarkCount,
    required this.htmlBytes,
  });

  final String url;
  final String summaryPath;
  final String htmlPath;
  final int landmarkCount;
  final int htmlBytes;
}

class BrowserSessionInfo {
  const BrowserSessionInfo({required this.isLoggedIn, this.username});

  static const BrowserSessionInfo guest = BrowserSessionInfo(isLoggedIn: false);

  final bool isLoggedIn;
  final String? username;

  @override
  bool operator ==(Object other) {
    return other is BrowserSessionInfo &&
        other.isLoggedIn == isLoggedIn &&
        other.username == username;
  }

  @override
  int get hashCode => Object.hash(isLoggedIn, username);
}

class BrowserControlsController extends ChangeNotifier {
  Future<void> Function()? _onBack;
  Future<void> Function()? _onForward;
  Future<void> Function()? _onReload;
  Future<void> Function()? _onGoHome;
  Future<void> Function()? _onDownloadActiveMedia;
  Future<void> Function()? _onOpenSignIn;
  Future<void> Function()? _onClearSession;
  Future<void> Function()? _onRefreshSession;
  Future<DomSnapshotResult?> Function()? _onCaptureDomSnapshot;

  bool _canGoBack = false;
  bool _canGoForward = false;
  BrowserSessionInfo _sessionInfo = BrowserSessionInfo.guest;

  bool get canGoBack => _canGoBack;
  bool get canGoForward => _canGoForward;
  bool get isAttached => _onReload != null;
  BrowserSessionInfo get sessionInfo => _sessionInfo;

  void attach({
    required Future<void> Function() onBack,
    required Future<void> Function() onForward,
    required Future<void> Function() onReload,
    required Future<void> Function() onGoHome,
    Future<void> Function()? onDownloadActiveMedia,
    Future<void> Function()? onOpenSignIn,
    Future<void> Function()? onClearSession,
    Future<void> Function()? onRefreshSession,
    Future<DomSnapshotResult?> Function()? onCaptureDomSnapshot,
  }) {
    _onBack = onBack;
    _onForward = onForward;
    _onReload = onReload;
    _onGoHome = onGoHome;
    _onDownloadActiveMedia = onDownloadActiveMedia;
    _onOpenSignIn = onOpenSignIn;
    _onClearSession = onClearSession;
    _onRefreshSession = onRefreshSession;
    _onCaptureDomSnapshot = onCaptureDomSnapshot;
    notifyListeners();
  }

  void detach() {
    _onBack = null;
    _onForward = null;
    _onReload = null;
    _onGoHome = null;
    _onDownloadActiveMedia = null;
    _onOpenSignIn = null;
    _onClearSession = null;
    _onRefreshSession = null;
    _onCaptureDomSnapshot = null;
    _canGoBack = false;
    _canGoForward = false;
    _sessionInfo = BrowserSessionInfo.guest;
  }

  void updateNavigation({
    required bool canGoBack,
    required bool canGoForward,
  }) {
    if (_canGoBack == canGoBack && _canGoForward == canGoForward) return;
    _canGoBack = canGoBack;
    _canGoForward = canGoForward;
    notifyListeners();
  }

  void updateSessionInfo(BrowserSessionInfo info) {
    if (_sessionInfo == info) return;
    _sessionInfo = info;
    notifyListeners();
  }

  Future<void> goBack() async {
    if (!_canGoBack) return;
    await _onBack?.call();
  }

  Future<void> goForward() async {
    if (!_canGoForward) return;
    await _onForward?.call();
  }

  Future<void> reload() async {
    await _onReload?.call();
  }

  Future<void> goHome() async {
    await _onGoHome?.call();
  }

  Future<void> downloadActiveMedia() async {
    await _onDownloadActiveMedia?.call();
  }

  Future<void> openSignIn() async {
    await _onOpenSignIn?.call();
  }

  Future<void> clearSession() async {
    await _onClearSession?.call();
  }

  Future<void> refreshSession() async {
    await _onRefreshSession?.call();
  }

  Future<DomSnapshotResult?> captureDomSnapshot() async {
    return _onCaptureDomSnapshot?.call();
  }
}
