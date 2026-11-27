import 'package:material_ui/material_ui.dart';

import '../core/download/download_manager.dart';
import '../core/storage/app_database.dart';
import 'home_shell.dart';

class RedgiftApp extends StatelessWidget {
  const RedgiftApp({
    super.key,
    required this.database,
    required this.downloadManager,
    this.browserTabOverride,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;
  final Widget? browserTabOverride;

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
        database: database,
        downloadManager: downloadManager,
        browserTabOverride: browserTabOverride,
      ),
    );
  }
}
