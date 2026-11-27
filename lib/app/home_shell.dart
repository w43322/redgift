import 'package:material_ui/material_ui.dart';

import '../core/download/download_manager.dart';
import '../core/storage/app_database.dart';
import '../core/storage/download_status.dart';
import '../features/browser/browser_tab.dart';
import '../features/downloads/downloads_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.database,
    required this.downloadManager,
    this.browserTabOverride,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;
  final Widget? browserTabOverride;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          widget.browserTabOverride ??
              BrowserTab(
                database: widget.database,
                downloadManager: widget.downloadManager,
              ),
          DownloadsTab(
            database: widget.database,
            downloadManager: widget.downloadManager,
          ),
        ],
      ),
      bottomNavigationBar: StreamBuilder<List<DownloadRecord>>(
        stream: widget.database.watchAllDownloads(),
        builder: (context, snapshot) {
          final activeCount = (snapshot.data ?? const <DownloadRecord>[])
              .where((r) => DownloadRecordStatus.fromValue(r.status).isActive)
              .length;

          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Browse',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeCount > 0,
                  label: Text('$activeCount'),
                  child: const Icon(Icons.download_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeCount > 0,
                  label: Text('$activeCount'),
                  child: const Icon(Icons.download_rounded),
                ),
                label: 'Downloads',
              ),
            ],
          );
        },
      ),
    );
  }
}
