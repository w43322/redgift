import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';

import '../core/download/download_manager.dart';
import '../core/settings/app_settings.dart';
import '../core/storage/app_database.dart';
import '../core/storage/download_status.dart';
import '../features/browser/browser_controls_controller.dart';
import '../features/browser/browser_tab.dart';
import '../features/downloads/downloads_tab.dart';
import '../features/settings/settings_tab.dart';

enum AppSection { browse, downloads, settings }

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.database,
    required this.downloadManager,
    required this.settings,
    this.webViewEnvironment,
    this.sessionDataPath,
    this.browserTabOverride,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;
  final AppSettingsController settings;
  final WebViewEnvironment? webViewEnvironment;
  final String? sessionDataPath;
  final Widget? browserTabOverride;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  static const double _toolbarHeight = 50;

  final BrowserControlsController _browserControls =
      BrowserControlsController();
  final GlobalKey _downloadsNavKey = GlobalKey();
  late final AnimationController _downloadsBounceController;
  late final Animation<double> _downloadsBounceScale;

  AppSection _currentSection = AppSection.browse;

  @override
  void initState() {
    super.initState();
    _downloadsBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _downloadsBounceScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.28,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.28,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_downloadsBounceController);
  }

  @override
  void dispose() {
    _downloadsBounceController.dispose();
    _browserControls.dispose();
    super.dispose();
  }

  void _triggerDownloadsBounce() {
    if (!mounted) return;
    _downloadsBounceController.forward(from: 0);
  }

  void _selectSection(AppSection section) {
    if (_currentSection == section) return;
    setState(() {
      _currentSection = section;
    });
    if (section == AppSection.settings) {
      _browserControls.refreshSession();
    }
  }

  void _runBrowserAction(Future<void> Function() action) {
    if (_currentSection != AppSection.browse) {
      setState(() {
        _currentSection = AppSection.browse;
      });
    }
    action();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.settings, _browserControls]),
      builder: (context, _) {
        final position = widget.settings.toolbarPosition;
        final isTop = position == ToolbarPosition.top;

        final toolbar = _UnifiedToolbar(
          key: const Key('unified_toolbar'),
          height: _toolbarHeight,
          position: position,
          currentSection: _currentSection,
          database: widget.database,
          browserControls: _browserControls,
          downloadsNavKey: _downloadsNavKey,
          downloadsBounceScale: _downloadsBounceScale,
          onSelectSection: _selectSection,
          onBack: () => _runBrowserAction(_browserControls.goBack),
          onForward: () => _runBrowserAction(_browserControls.goForward),
          onReload: () => _runBrowserAction(_browserControls.reload),
          onGoHome: () => _runBrowserAction(_browserControls.goHome),
          onDownloadActive: () =>
              _runBrowserAction(_browserControls.downloadActiveMedia),
        );

        return Scaffold(
          appBar: isTop
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(_toolbarHeight),
                  child: SafeArea(bottom: false, child: toolbar),
                )
              : null,
          body: SafeArea(
            top: !isTop,
            bottom: isTop,
            child: IndexedStack(
              key: const Key('shell_content'),
              index: _currentSection.index,
              children: [
                widget.browserTabOverride ??
                    BrowserTab(
                      database: widget.database,
                      downloadManager: widget.downloadManager,
                      settings: widget.settings,
                      webViewEnvironment: widget.webViewEnvironment,
                      controlsController: _browserControls,
                      downloadsTargetKey: _downloadsNavKey,
                      onDownloadAnimationArrived: _triggerDownloadsBounce,
                    ),
                DownloadsTab(
                  database: widget.database,
                  downloadManager: widget.downloadManager,
                ),
                SettingsTab(
                  settings: widget.settings,
                  downloadManager: widget.downloadManager,
                  browserControls: _browserControls,
                  sessionDataPath: widget.sessionDataPath,
                  onNavigateToBrowse: () => _selectSection(AppSection.browse),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isTop
              ? null
              : SafeArea(top: false, child: toolbar),
        );
      },
    );
  }
}

class _UnifiedToolbar extends StatelessWidget {
  const _UnifiedToolbar({
    super.key,
    required this.height,
    required this.position,
    required this.currentSection,
    required this.database,
    required this.browserControls,
    required this.downloadsNavKey,
    required this.downloadsBounceScale,
    required this.onSelectSection,
    required this.onBack,
    required this.onForward,
    required this.onReload,
    required this.onGoHome,
    required this.onDownloadActive,
  });

  final double height;
  final ToolbarPosition position;
  final AppSection currentSection;
  final AppDatabase database;
  final BrowserControlsController browserControls;
  final GlobalKey downloadsNavKey;
  final Animation<double> downloadsBounceScale;
  final ValueChanged<AppSection> onSelectSection;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onReload;
  final VoidCallback onGoHome;
  final VoidCallback onDownloadActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderSide = BorderSide(
      color: theme.dividerColor.withValues(alpha: 0.25),
    );
    final isTop = position == ToolbarPosition.top;
    final canInteractBrowser = browserControls.isAttached;

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: isTop ? BorderSide.none : borderSide,
          bottom: isTop ? borderSide : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            iconSize: 19,
            onPressed: browserControls.canGoBack ? onBack : null,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
          IconButton(
            tooltip: 'Forward',
            iconSize: 19,
            onPressed: browserControls.canGoForward ? onForward : null,
            icon: const Icon(Icons.arrow_forward_ios_rounded),
          ),
          IconButton(
            tooltip: 'Reload',
            iconSize: 20,
            onPressed: canInteractBrowser ? onReload : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'RedGifs Home',
            iconSize: 20,
            onPressed: canInteractBrowser ? onGoHome : null,
            icon: const Icon(Icons.home_outlined),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Download active media',
            iconSize: 20,
            onPressed: canInteractBrowser ? onDownloadActive : null,
            icon: const Icon(Icons.file_download_outlined),
          ),
          Expanded(
            child: Text(
              'redgift',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
          _NavIconButton(
            tooltip: 'Browse',
            selected: currentSection == AppSection.browse,
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            onPressed: () => onSelectSection(AppSection.browse),
          ),
          ScaleTransition(
            scale: downloadsBounceScale,
            child: KeyedSubtree(
              key: downloadsNavKey,
              child: StreamBuilder<List<DownloadRecord>>(
                stream: database.watchAllDownloads(),
                builder: (context, snapshot) {
                  final activeCount =
                      (snapshot.data ?? const <DownloadRecord>[])
                          .where(
                            (r) => DownloadRecordStatus.fromValue(
                              r.status,
                            ).isActive,
                          )
                          .length;
                  return _NavIconButton(
                    tooltip: 'Downloads',
                    selected: currentSection == AppSection.downloads,
                    icon: Icons.folder_outlined,
                    selectedIcon: Icons.folder_rounded,
                    badgeCount: activeCount,
                    onPressed: () => onSelectSection(AppSection.downloads),
                  );
                },
              ),
            ),
          ),
          _NavIconButton(
            tooltip: 'Settings',
            selected: currentSection == AppSection.settings,
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            onPressed: () => onSelectSection(AppSection.settings),
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.tooltip,
    required this.selected,
    required this.icon,
    required this.selectedIcon,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final String tooltip;
  final bool selected;
  final IconData icon;
  final IconData selectedIcon;
  final VoidCallback onPressed;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final iconWidget = Icon(
      selected ? selectedIcon : icon,
      size: 20,
      color: selected ? colorScheme.onSecondaryContainer : null,
    );

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: selected
          ? IconButton.styleFrom(
              backgroundColor: colorScheme.secondaryContainer,
              foregroundColor: colorScheme.onSecondaryContainer,
            )
          : null,
      icon: badgeCount > 0
          ? Badge(label: Text('$badgeCount'), child: iconWidget)
          : iconWidget,
    );
  }
}
