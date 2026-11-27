import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redgift/app/app.dart';
import 'package:redgift/core/download/download_manager.dart';
import 'package:redgift/core/download/download_request.dart';
import 'package:redgift/core/storage/app_database.dart';
import 'package:redgift/core/storage/download_status.dart';
import 'package:redgift/features/browser/browser_bridge.dart';

void main() {
  group('DownloadRequest', () {
    test('parses JSBridge payload and builds anti-hotlink headers', () {
      final request = DownloadRequest.fromBridgePayload({
        'videoId': 'SampleVideo123',
        'mp4Url': 'https://media.redgifs.com/SampleVideo123-mobile.mp4',
        'posterUrl': 'https://thumbs4.redgifs.com/SampleVideo123-poster.jpg',
        'referer': 'https://www.redgifs.com/watch/samplevideo123',
        'userAgent': 'Mozilla/5.0 TestAgent',
        'cookie': 'session=abc123',
      });

      expect(request.videoId, 'SampleVideo123');
      expect(request.suggestedFileName(), 'redgift_SampleVideo123.mp4');

      final headers = request.buildHeaders();
      expect(headers['Referer'], 'https://www.redgifs.com/watch/samplevideo123');
      expect(headers['User-Agent'], 'Mozilla/5.0 TestAgent');
      expect(headers['Cookie'], 'session=abc123');
      expect(headers['Origin'], 'https://www.redgifs.com');
    });

    test('derives videoId from mp4Url when missing', () {
      final request = DownloadRequest.fromBridgePayload({
        'mp4Url': 'https://media.redgifs.com/DerivedClip.mp4',
      });
      expect(request.videoId, 'DerivedClip');
    });
  });

  group('AppDatabase', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('tracks downloads, progress, and favorites', () async {
      await db.upsertDownloadRecord(
        DownloadRecordsCompanion.insert(
          videoId: 'vid001',
          taskId: 'task_1',
          mp4Url: 'https://media.redgifs.com/vid001.mp4',
          fileName: 'redgift_vid001.mp4',
          directory: 'redgift_videos',
        ),
      );

      final fetched = await db.getDownloadByVideoId('vid001');
      expect(fetched, isNotNull);
      expect(fetched!.status, DownloadRecordStatus.queued.name);

      await db.updateDownloadProgress(
        taskId: 'task_1',
        progress: 0.65,
        status: DownloadRecordStatus.downloading,
      );
      final updated = await db.getDownloadByTaskId('task_1');
      expect(updated!.progress, closeTo(0.65, 0.001));
      expect(updated.status, DownloadRecordStatus.downloading.name);

      final added = await db.toggleFavorite(
        videoId: 'vid001',
        mp4Url: 'https://media.redgifs.com/vid001.mp4',
      );
      expect(added, isTrue);

      final removed = await db.toggleFavorite(
        videoId: 'vid001',
        mp4Url: 'https://media.redgifs.com/vid001.mp4',
      );
      expect(removed, isFalse);
    });
  });

  group('BrowserBridge', () {
    test('builds valid JS state sync call', () {
      final bridge = BrowserBridge();
      final js = bridge.buildSyncStateJs(
        downloadedIds: {'v1'},
        favoriteIds: {'v2'},
      );
      expect(js, contains('__redgiftSyncState'));
      expect(js, contains('"v1"'));
      expect(js, contains('"v2"'));
    });
  });

  testWidgets('RedgiftApp renders 2-tab shell and switches to Downloads tab', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final manager = DownloadManager(db);

    await tester.pumpWidget(
      RedgiftApp(
        database: db,
        downloadManager: manager,
        browserTabOverride: const Center(child: Text('WebView Stub')),
      ),
    );
    await tester.pump();

    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Downloads'), findsOneWidget);
    expect(find.text('WebView Stub'), findsOneWidget);

    await tester.tap(find.text('Downloads'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Library'), findsOneWidget);
    expect(find.text('No downloads yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  });
}
