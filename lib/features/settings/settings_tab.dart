import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/download/download_manager.dart';
import '../../core/network/system_proxy.dart';
import '../../core/settings/app_settings.dart';
import '../browser/browser_controls_controller.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({
    super.key,
    required this.settings,
    this.downloadManager,
    this.browserControls,
    this.sessionDataPath,
    this.onNavigateToBrowse,
  });

  final AppSettingsController settings;
  final DownloadManager? downloadManager;
  final BrowserControlsController? browserControls;
  final String? sessionDataPath;
  final VoidCallback? onNavigateToBrowse;

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late final TextEditingController _proxyHostController;
  late final TextEditingController _proxyPortController;

  bool _isExporting = false;
  bool _isClearingSession = false;
  DomSnapshotResult? _lastSnapshot;
  String? _exportError;

  String? _proxyStatusText;
  String? _proxyErrorText;

  @override
  void initState() {
    super.initState();
    _proxyHostController = TextEditingController(
      text: widget.settings.manualProxyHost,
    );
    _proxyPortController = TextEditingController(
      text: '${widget.settings.manualProxyPort}',
    );
    _refreshProxyStatus();
  }

  @override
  void dispose() {
    _proxyHostController.dispose();
    _proxyPortController.dispose();
    super.dispose();
  }

  Future<void> _refreshProxyStatus() async {
    final mode = widget.settings.proxyMode;
    String status;
    switch (mode) {
      case ProxyMode.direct:
        status = 'Direct connection (proxy disabled)';
        break;
      case ProxyMode.manual:
        status =
            'Manual proxy: ${widget.settings.manualProxyHost}:${widget.settings.manualProxyPort}';
        break;
      case ProxyMode.system:
        if (Platform.isIOS) {
          status = 'Following iOS system proxy / VPN automatically';
        } else {
          final detected = await SystemProxyDetector.detect();
          status = detected != null
              ? 'Detected system proxy: $detected'
              : 'No system proxy detected (using direct connection)';
        }
        break;
    }
    if (!mounted) return;
    setState(() {
      _proxyStatusText = status;
    });
  }

  Future<void> _selectProxyMode(ProxyMode mode) async {
    setState(() => _proxyErrorText = null);
    await widget.settings.setProxyConfig(mode: mode);
    await widget.downloadManager?.applyProxySettings(widget.settings);
    await _refreshProxyStatus();
  }

  Future<void> _applyManualProxy() async {
    final host = _proxyHostController.text.trim();
    final port = int.tryParse(_proxyPortController.text.trim());
    if (host.isEmpty || port == null || port <= 0 || port > 65535) {
      setState(() {
        _proxyErrorText = 'Enter a valid host and port (1–65535).';
      });
      return;
    }

    setState(() => _proxyErrorText = null);
    await widget.settings.setProxyConfig(
      mode: ProxyMode.manual,
      host: host,
      port: port,
    );
    await widget.downloadManager?.applyProxySettings(widget.settings);
    await _refreshProxyStatus();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Download proxy updated to $host:$port'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _exportDomSnapshot() async {
    final controls = widget.browserControls;
    if (controls == null || !controls.isAttached) {
      setState(() {
        _exportError = 'Open a page in Browse first so the WebView is active.';
      });
      return;
    }

    setState(() {
      _isExporting = true;
      _exportError = null;
    });

    try {
      final result = await controls.captureDomSnapshot();
      if (!mounted) return;
      if (result == null) {
        setState(() {
          _exportError = 'Could not read DOM from the active page.';
        });
      } else {
        setState(() {
          _lastSnapshot = result;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Exported DOM snapshot (${result.landmarkCount} landmarks) to ${result.summaryPath}',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _exportError = 'Snapshot failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _openSignIn() async {
    widget.onNavigateToBrowse?.call();
    await widget.browserControls?.openSignIn();
  }

  Future<void> _clearSession() async {
    setState(() => _isClearingSession = true);
    try {
      await widget.browserControls?.clearSession();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Session cookies, web storage, and cache cleared'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
    } finally {
      if (mounted) {
        setState(() => _isClearingSession = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listenables = <Listenable>[
      widget.settings,
      if (widget.browserControls != null) widget.browserControls!,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: Listenable.merge(listenables),
        builder: (context, _) {
          final position = widget.settings.toolbarPosition;
          final proxyMode = widget.settings.proxyMode;
          final session =
              widget.browserControls?.sessionInfo ?? BrowserSessionInfo.guest;
          final browserReady = widget.browserControls?.isAttached ?? false;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SectionHeader(title: 'Account & Session', theme: theme),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            session.isLoggedIn
                                ? Icons.verified_user_outlined
                                : Icons.person_outline_rounded,
                            size: 20,
                            color: session.isLoggedIn
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              session.isLoggedIn
                                  ? 'Signed in as @${session.username ?? "user"}'
                                  : 'Guest (not signed in)',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Session cookies and login state are persisted automatically by the WebView.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (widget.sessionDataPath != null) ...[
                        const SizedBox(height: 6),
                        SelectableText(
                          'Storage: ${widget.sessionDataPath}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: browserReady ? _openSignIn : null,
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: Text(
                              session.isLoggedIn ? 'Switch Account' : 'Sign In',
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: (!browserReady || _isClearingSession)
                                ? null
                                : _clearSession,
                            icon: _isClearingSession
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.logout_rounded, size: 18),
                            label: Text(
                              _isClearingSession
                                  ? 'Clearing...'
                                  : 'Clear Session',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SectionHeader(title: 'Interface', theme: theme),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Toolbar Position',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose whether the unified browser and navigation toolbar sits at the top or bottom of the window.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<ToolbarPosition>(
                        segments: const [
                          ButtonSegment<ToolbarPosition>(
                            value: ToolbarPosition.top,
                            icon: Icon(Icons.vertical_align_top_rounded),
                            label: Text('Top'),
                          ),
                          ButtonSegment<ToolbarPosition>(
                            value: ToolbarPosition.bottom,
                            icon: Icon(Icons.vertical_align_bottom_rounded),
                            label: Text('Bottom'),
                          ),
                        ],
                        selected: {position},
                        onSelectionChanged: (selection) {
                          if (selection.isEmpty) return;
                          widget.settings.setToolbarPosition(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SectionHeader(title: 'Network', theme: theme),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download Proxy',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Applies to media downloads. System mode reads the OS proxy automatically on Windows/macOS and follows URLSession on iOS.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<ProxyMode>(
                        segments: const [
                          ButtonSegment<ProxyMode>(
                            value: ProxyMode.system,
                            icon: Icon(Icons.settings_ethernet_rounded),
                            label: Text('System'),
                          ),
                          ButtonSegment<ProxyMode>(
                            value: ProxyMode.manual,
                            icon: Icon(Icons.tune_rounded),
                            label: Text('Manual'),
                          ),
                          ButtonSegment<ProxyMode>(
                            value: ProxyMode.direct,
                            icon: Icon(Icons.public_rounded),
                            label: Text('Direct'),
                          ),
                        ],
                        selected: {proxyMode},
                        onSelectionChanged: (selection) {
                          if (selection.isEmpty) return;
                          _selectProxyMode(selection.first);
                        },
                      ),
                      if (proxyMode == ProxyMode.manual) ...[
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _proxyHostController,
                                decoration: const InputDecoration(
                                  labelText: 'Host',
                                  hintText: '127.0.0.1',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: _proxyPortController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Port',
                                  hintText: '7890',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed: _applyManualProxy,
                              child: const Text('Apply'),
                            ),
                          ],
                        ),
                      ],
                      if (_proxyErrorText != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _proxyErrorText!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      if (_proxyStatusText != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _proxyStatusText!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SectionHeader(title: 'Hide Page Elements', theme: theme),
              const SizedBox(height: 8),
              for (final group in PageHideGroup.values) ...[
                _HideGroupCard(group: group, settings: widget.settings),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 10),
              _SectionHeader(title: 'Developer', theme: theme),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Live Page HTML & DOM Snapshot',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Exports the current rendered WebView HTML and landmark selectors into .debug/ while keeping your VS Code F5 session running.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _isExporting ? null : _exportDomSnapshot,
                        icon: _isExporting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.code_rounded),
                        label: Text(
                          _isExporting
                              ? 'Exporting...'
                              : 'Export DOM Snapshot',
                        ),
                      ),
                      if (_exportError != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _exportError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                      if (_lastSnapshot != null) ...[
                        const SizedBox(height: 10),
                        SelectableText(
                          'URL: ${_lastSnapshot!.url}\n'
                          'Summary: ${_lastSnapshot!.summaryPath} (${_lastSnapshot!.landmarkCount} landmarks)\n'
                          'HTML: ${_lastSnapshot!.htmlPath} (${(_lastSnapshot!.htmlBytes / 1024).toStringAsFixed(1)} KB)',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HideGroupCard extends StatelessWidget {
  const _HideGroupCard({required this.group, required this.settings});

  final PageHideGroup group;
  final AppSettingsController settings;

  IconData _groupIcon(PageHideGroup group) {
    switch (group) {
      case PageHideGroup.globalChrome:
        return Icons.web_asset_outlined;
      case PageHideGroup.continuousFeed:
        return Icons.view_stream_outlined;
      case PageHideGroup.pagedFeed:
        return Icons.view_carousel_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final options = group.options;
    final activeCount = options.where(settings.isHidden).length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: Key('hide_group_${group.name}'),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(_groupIcon(group)),
        title: Text(
          group.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${group.subtitle} ($activeCount/${options.length} active)',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        children: [
          for (var i = 0; i < options.length; i++) ...[
            const Divider(height: 1),
            SwitchListTile(
              title: Text(options[i].title),
              subtitle: Text(options[i].subtitle),
              value: settings.isHidden(options[i]),
              onChanged: (value) {
                settings.setHidden(options[i], value);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.theme});

  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
