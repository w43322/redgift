import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';

import '../core/download/download_manager.dart';
import '../core/settings/app_settings.dart';
import '../core/storage/app_database.dart';
import 'home_shell.dart';

class RedgiftApp extends StatefulWidget {
  const RedgiftApp({
    super.key,
    required this.database,
    required this.downloadManager,
    this.settings,
    this.webViewEnvironment,
    this.sessionDataPath,
    this.browserTabOverride,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;
  final AppSettingsController? settings;
  final WebViewEnvironment? webViewEnvironment;
  final String? sessionDataPath;
  final Widget? browserTabOverride;

  @override
  State<RedgiftApp> createState() => _RedgiftAppState();
}

class _RedgiftAppState extends State<RedgiftApp> {
  late final AppSettingsController _settings;
  late final bool _ownsSettings;

  @override
  void initState() {
    super.initState();
    if (widget.settings != null) {
      _settings = widget.settings!;
      _ownsSettings = false;
    } else {
      _settings = AppSettingsController(persist: false);
      _ownsSettings = true;
    }
  }

  @override
  void dispose() {
    if (_ownsSettings) {
      _settings.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'redgift',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFE11D48),
      ),
      home: HomeShell(
        database: widget.database,
        downloadManager: widget.downloadManager,
        settings: _settings,
        webViewEnvironment: widget.webViewEnvironment,
        sessionDataPath: widget.sessionDataPath,
        browserTabOverride: widget.browserTabOverride,
      ),
    );
  }
}
