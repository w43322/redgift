import 'dart:io';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/download/download_manager.dart';
import 'core/settings/app_settings.dart';
import 'core/storage/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = AppSettingsController();
  await settings.load();

  WebViewEnvironment? webViewEnvironment;
  String? sessionDataPath;
  if (Platform.isWindows) {
    try {
      final supportDir = await getApplicationSupportDirectory();
      final dataDir = Directory(p.join(supportDir.path, 'webview2_data'));
      if (!dataDir.existsSync()) {
        dataDir.createSync(recursive: true);
      }
      sessionDataPath = dataDir.path;
      webViewEnvironment = await WebViewEnvironment.create(
        settings: WebViewEnvironmentSettings(userDataFolder: dataDir.path),
      );
    } catch (e) {
      debugPrint('Failed to initialize persistent WebViewEnvironment: $e');
    }
  }

  final database = AppDatabase();
  final downloadManager = DownloadManager(database);
  await downloadManager.initialize(settings: settings);

  runApp(
    RedgiftApp(
      database: database,
      downloadManager: downloadManager,
      settings: settings,
      webViewEnvironment: webViewEnvironment,
      sessionDataPath: sessionDataPath,
    ),
  );
}
