import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/download/download_manager.dart';
import 'core/storage/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final downloadManager = DownloadManager(database);
  await downloadManager.initialize();

  runApp(RedgiftApp(database: database, downloadManager: downloadManager));
}
