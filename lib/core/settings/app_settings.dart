import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum ToolbarPosition {
  top,
  bottom;

  static ToolbarPosition fromName(String? value) {
    for (final item in ToolbarPosition.values) {
      if (item.name == value) return item;
    }
    return ToolbarPosition.top;
  }
}

enum ProxyMode {
  system,
  manual,
  direct;

  static ProxyMode fromName(String? value) {
    for (final item in ProxyMode.values) {
      if (item.name == value) return item;
    }
    return ProxyMode.system;
  }
}

enum PageHideGroup {
  globalChrome(
    title: 'Global Chrome',
    subtitle: 'Top bar, announcement banner, and right sidebar',
  ),
  continuousFeed(
    title: 'Continuous Feed',
    subtitle: 'Home and Niche continuous scrolling feeds',
  ),
  pagedFeed(
    title: 'Paged Feed',
    subtitle: 'Explore, Creator, and other per-screen feeds',
  );

  const PageHideGroup({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  List<PageHideOption> get options => [
    for (final option in PageHideOption.values)
      if (option.group == this) option,
  ];
}

enum PageHideOption {
  // 1. Global Chrome
  topNavPromoButtons(
    group: PageHideGroup.globalChrome,
    cssClass: 'redgift-hide-top-promo-tabs',
    title: 'Top Bar: Watch Live Sex & AI Porn',
    subtitle: 'Hide "Watch Live Sex" and "AI Porn" buttons (keeps centering)',
    defaultEnabled: false,
  ),
  announcementBar(
    group: PageHideGroup.globalChrome,
    cssClass: 'redgift-hide-announcement-bar',
    title: 'Announcement Banner Below Search',
    subtitle: 'Hide the "AI PORN will change the way you FAP / Try Free" bar',
    defaultEnabled: false,
  ),
  rightSidebarOnlyFans(
    group: PageHideGroup.globalChrome,
    cssClass: 'redgift-hide-right-onlyfans',
    title: 'Right Sidebar: OnlyFans Creators',
    subtitle: 'Hide the sticky right sidebar (keeps feed centering)',
    defaultEnabled: false,
  ),

  // 2. Continuous Feed (Home & Niche)
  feedVideoAds(
    group: PageHideGroup.continuousFeed,
    cssClass: 'redgift-hide-feed-ads',
    title: 'External Ad Cards',
    subtitle: 'Hide external-link ad cards (keeps normal boost/promo videos)',
    defaultEnabled: false,
  ),
  feedTrendingNiches(
    group: PageHideGroup.continuousFeed,
    cssClass: 'redgift-hide-feed-trending-niches',
    title: 'Trending Niches',
    subtitle: 'Hide the "Trending Niches" module',
    defaultEnabled: false,
  ),
  feedTrendingCreators(
    group: PageHideGroup.continuousFeed,
    cssClass: 'redgift-hide-feed-trending-creators',
    title: 'Trending Creators',
    subtitle: 'Hide the "Trending Creators" module',
    defaultEnabled: false,
  ),
  feedOnlyFansCreators(
    group: PageHideGroup.continuousFeed,
    cssClass: 'redgift-hide-feed-onlyfans',
    title: 'OnlyFans Creators Module',
    subtitle: 'Hide "OnlyFans creators you might enjoy:"',
    defaultEnabled: false,
  ),
  feedNicheExplorer(
    group: PageHideGroup.continuousFeed,
    cssClass: 'redgift-hide-feed-niche-explorer',
    title: 'Niches You Might Also Like',
    subtitle: 'Hide the "Niches you might also like:" recommendation block',
    defaultEnabled: false,
  ),
  feedLiveCams(
    group: PageHideGroup.continuousFeed,
    cssClass: 'redgift-hide-feed-live-cams',
    title: 'Live Cam / Join Live',
    subtitle: 'Hide "is online now / Join Live" (rgcams) cards',
    defaultEnabled: false,
  ),

  // 3. Paged Feed (Explore, Creator, etc.)
  exploreVideoAds(
    group: PageHideGroup.pagedFeed,
    cssClass: 'redgift-hide-explore-ads',
    title: 'External Ad Cards',
    subtitle: 'Hide external-link ad cards (keeps normal boost/promo videos)',
    defaultEnabled: false,
  ),
  exploreSuggestedCreators(
    group: PageHideGroup.pagedFeed,
    cssClass: 'redgift-hide-explore-suggested-creators',
    title: 'Suggested Creators',
    subtitle: 'Hide the "Suggested Creators" module',
    defaultEnabled: false,
  ),
  exploreOnlyFansCreators(
    group: PageHideGroup.pagedFeed,
    cssClass: 'redgift-hide-explore-onlyfans',
    title: 'OnlyFans Creators Module',
    subtitle: 'Hide "OnlyFans creators you might enjoy:"',
    defaultEnabled: false,
  ),
  exploreLiveCams(
    group: PageHideGroup.pagedFeed,
    cssClass: 'redgift-hide-explore-live-cams',
    title: 'Live Cam / Join Live',
    subtitle: 'Hide "is online now / Join Live" (rgcams) cards',
    defaultEnabled: false,
  );

  const PageHideOption({
    required this.group,
    required this.cssClass,
    required this.title,
    required this.subtitle,
    required this.defaultEnabled,
  });

  final PageHideGroup group;
  final String cssClass;
  final String title;
  final String subtitle;
  final bool defaultEnabled;

  static Set<PageHideOption> get defaultSet => {
    for (final option in PageHideOption.values)
      if (option.defaultEnabled) option,
  };

  static PageHideOption? tryFromName(String? value) {
    for (final option in PageHideOption.values) {
      if (option.name == value) return option;
    }
    return null;
  }
}

class AppSettingsController extends ChangeNotifier {
  AppSettingsController({
    ToolbarPosition initialToolbarPosition = ToolbarPosition.top,
    Set<PageHideOption>? initialHiddenPageElements,
    ProxyMode initialProxyMode = ProxyMode.system,
    String initialManualProxyHost = '127.0.0.1',
    int initialManualProxyPort = 7890,
    this.persist = true,
    File? settingsFileOverride,
  }) : _toolbarPosition = initialToolbarPosition,
       _hiddenPageElements = Set<PageHideOption>.from(
         initialHiddenPageElements ?? PageHideOption.defaultSet,
       ),
       _proxyMode = initialProxyMode,
       _manualProxyHost = initialManualProxyHost,
       _manualProxyPort = initialManualProxyPort,
       _settingsFile = settingsFileOverride;

  static const String _settingsFileName = 'redgift_settings.json';

  final bool persist;
  File? _settingsFile;
  ToolbarPosition _toolbarPosition;
  Set<PageHideOption> _hiddenPageElements;
  ProxyMode _proxyMode;
  String _manualProxyHost;
  int _manualProxyPort;

  ToolbarPosition get toolbarPosition => _toolbarPosition;
  Set<PageHideOption> get hiddenPageElements =>
      Set<PageHideOption>.unmodifiable(_hiddenPageElements);
  ProxyMode get proxyMode => _proxyMode;
  String get manualProxyHost => _manualProxyHost;
  int get manualProxyPort => _manualProxyPort;

  bool isHidden(PageHideOption option) => _hiddenPageElements.contains(option);

  Future<void> load() async {
    if (!persist) return;
    try {
      final file = await _ensureSettingsFile();
      if (!file.existsSync()) return;
      final raw = file.readAsStringSync();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        var changed = false;

        final nextPos = ToolbarPosition.fromName(
          decoded['toolbarPosition']?.toString(),
        );
        if (nextPos != _toolbarPosition) {
          _toolbarPosition = nextPos;
          changed = true;
        }

        final rawHidden = decoded['hiddenPageElements'];
        if (rawHidden is List) {
          final parsed = <PageHideOption>{};
          for (final item in rawHidden) {
            final opt = PageHideOption.tryFromName(item?.toString());
            if (opt != null) parsed.add(opt);
          }
          if (!setEquals(parsed, _hiddenPageElements)) {
            _hiddenPageElements = parsed;
            changed = true;
          }
        }

        final nextProxyMode = ProxyMode.fromName(
          decoded['proxyMode']?.toString(),
        );
        if (nextProxyMode != _proxyMode) {
          _proxyMode = nextProxyMode;
          changed = true;
        }

        final rawHost = decoded['manualProxyHost']?.toString().trim();
        if (rawHost != null && rawHost.isNotEmpty && rawHost != _manualProxyHost) {
          _manualProxyHost = rawHost;
          changed = true;
        }

        final rawPort = decoded['manualProxyPort'];
        final parsedPort = rawPort is int
            ? rawPort
            : int.tryParse(rawPort?.toString() ?? '');
        if (parsedPort != null &&
            parsedPort > 0 &&
            parsedPort <= 65535 &&
            parsedPort != _manualProxyPort) {
          _manualProxyPort = parsedPort;
          changed = true;
        }

        if (changed) {
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Failed to load settings: $e');
    }
  }

  Future<void> setToolbarPosition(ToolbarPosition position) async {
    if (_toolbarPosition == position) return;
    _toolbarPosition = position;
    notifyListeners();
    await _save();
  }

  Future<void> setHidden(PageHideOption option, bool hidden) async {
    final currentlyHidden = _hiddenPageElements.contains(option);
    if (currentlyHidden == hidden) return;
    if (hidden) {
      _hiddenPageElements.add(option);
    } else {
      _hiddenPageElements.remove(option);
    }
    notifyListeners();
    await _save();
  }

  Future<void> setProxyConfig({
    required ProxyMode mode,
    String? host,
    int? port,
  }) async {
    final nextHost = (host ?? _manualProxyHost).trim();
    final nextPort = port ?? _manualProxyPort;
    final changed =
        _proxyMode != mode ||
        (nextHost.isNotEmpty && _manualProxyHost != nextHost) ||
        (nextPort > 0 && nextPort <= 65535 && _manualProxyPort != nextPort);
    if (!changed) return;

    _proxyMode = mode;
    if (nextHost.isNotEmpty) {
      _manualProxyHost = nextHost;
    }
    if (nextPort > 0 && nextPort <= 65535) {
      _manualProxyPort = nextPort;
    }
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    if (!persist) return;
    try {
      final file = await _ensureSettingsFile();
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      final payload = jsonEncode({
        'toolbarPosition': _toolbarPosition.name,
        'hiddenPageElements': _hiddenPageElements.map((e) => e.name).toList(),
        'proxyMode': _proxyMode.name,
        'manualProxyHost': _manualProxyHost,
        'manualProxyPort': _manualProxyPort,
      });
      file.writeAsStringSync(payload, flush: true);
    } catch (e) {
      debugPrint('Failed to save settings: $e');
    }
  }

  Future<File> _ensureSettingsFile() async {
    final existing = _settingsFile;
    if (existing != null) return existing;
    final dir = await getApplicationSupportDirectory();
    final resolved = File(p.join(dir.path, _settingsFileName));
    _settingsFile = resolved;
    return resolved;
  }
}
