import 'dart:convert';

import 'package:flutter/services.dart';

class BrowserBridge {
  static const String redgifsHomeUrl = 'https://www.redgifs.com/';
  static const String downloadHandlerName = 'redgiftDownload';
  static const String favoriteHandlerName = 'redgiftFavorite';

  static const String _jsAssetPath = 'assets/js/redgifs_injector.js';
  static const String _cssAssetPath = 'assets/css/redgifs_overlay.css';

  String? _cachedJs;
  String? _cachedCss;

  Future<String> loadInjectorScript() async {
    return _cachedJs ??= await rootBundle.loadString(_jsAssetPath);
  }

  Future<String> loadOverlayCss() async {
    return _cachedCss ??= await rootBundle.loadString(_cssAssetPath);
  }

  String buildSyncStateJs({
    required Set<String> downloadedIds,
    required Set<String> favoriteIds,
  }) {
    final downloadedJson = jsonEncode(downloadedIds.toList());
    final favoriteJson = jsonEncode(favoriteIds.toList());
    return 'if (window.__redgiftSyncState) { '
        'window.__redgiftSyncState($downloadedJson, $favoriteJson); '
        '}';
  }
}
