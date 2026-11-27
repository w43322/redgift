import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:redgift/app/app.dart';
import 'package:redgift/core/download/download_manager.dart';
import 'package:redgift/core/download/download_request.dart';
import 'package:redgift/core/network/redgifs_metadata_service.dart';
import 'package:redgift/core/network/system_proxy.dart';
import 'package:redgift/core/settings/app_settings.dart';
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

    test('preserves image file extensions for image downloads', () {
      final jpgReq = DownloadRequest.fromBridgePayload({
        'videoId': 'severallastdairycow',
        'mp4Url': 'https://media.redgifs.com/SeveralLastDairycow-large.jpg',
      });
      expect(jpgReq.suggestedFileName(), 'redgift_severallastdairycow.jpg');

      final webpReq = DownloadRequest.fromBridgePayload({
        'videoId': 'sampleimg',
        'mp4Url': 'https://media.redgifs.com/SampleImg.webp',
      });
      expect(webpReq.suggestedFileName(), 'redgift_sampleimg.webp');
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

    test('tracks downloads and progress', () async {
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
    });
  });

  group('BrowserBridge', () {
    test('builds extract active media JS call', () {
      final bridge = BrowserBridge();
      final js = bridge.buildExtractActiveMediaJs();
      expect(js, contains('__redgiftExtractActiveMedia'));
    });

    test('builds hide-options JS with active CSS classes', () {
      final bridge = BrowserBridge();
      final js = bridge.buildApplyHideOptionsJs({
        PageHideOption.topNavPromoButtons,
        PageHideOption.announcementBar,
        PageHideOption.feedLiveCams,
      });
      expect(js, contains(PageHideOption.topNavPromoButtons.cssClass));
      expect(js, contains(PageHideOption.announcementBar.cssClass));
      expect(js, contains(PageHideOption.feedLiveCams.cssClass));
    });
  });

  group('RedgifsMetadataService', () {
    test('parses v2 gif, user, and niches JSON into DownloadRecordsCompanion', () {
      const sampleJson = '''
{
  "gif": {
    "id": "slatebluesteepbass",
    "type": 1,
    "createDate": 1795716626,
    "hasAudio": true,
    "width": 1080,
    "height": 1920,
    "duration": 16.4,
    "views": 75761,
    "likes": 444,
    "tags": ["Ass", "Blonde"],
    "niches": ["just-boobs"],
    "userName": "ravie",
    "description": "Sample description",
    "verified": true,
    "urls": {
      "hd": "https://media.redgifs.com/SlateblueSteepBass.mp4",
      "poster": "https://media.redgifs.com/SlateblueSteepBass-poster.jpg"
    }
  },
  "user": {
    "username": "ravie",
    "name": "Ravie",
    "profileImageUrl": "https://userpic.redgifs.com/avatar.png",
    "verified": true,
    "url": "https://www.redgifs.com/users/ravie"
  },
  "niches": [
    {"id": "just-boobs", "name": "Just Boobs", "thumbnail": "https://userpic.redgifs.com/niche.jpg"}
  ]
}
''';
      final companion = RedgifsMetadataService.parseApiResponse(sampleJson);
      expect(companion, isNotNull);
      expect(companion!.mediaType.value, 'video');
      expect(companion.width.value, 1080);
      expect(companion.height.value, 1920);
      expect(companion.duration.value, closeTo(16.4, 0.01));
      expect(companion.hasAudio.value, isTrue);
      expect(companion.views.value, 75761);
      expect(companion.likes.value, 444);
      expect(companion.creatorUsername.value, 'ravie');
      expect(companion.creatorVerified.value, isTrue);
      expect(companion.description.value, 'Sample description');
      expect(companion.tagsJson.value, contains('Blonde'));
      expect(companion.nichesJson.value, contains('Just Boobs'));
      expect(companion.rawMetadataJson.value, sampleJson);
    });
  });

  group('SystemProxyDetector', () {
    test('parses URL, host:port, and Windows per-scheme proxy strings', () {
      final p1 = SystemProxyDetector.parseProxyString('http://127.0.0.1:28889');
      expect(p1?.host, '127.0.0.1');
      expect(p1?.port, 28889);

      final p2 = SystemProxyDetector.parseProxyString('127.0.0.1:7890');
      expect(p2?.host, '127.0.0.1');
      expect(p2?.port, 7890);

      final p3 = SystemProxyDetector.parseProxyString(
        'http=127.0.0.1:1080;https=127.0.0.1:1081',
      );
      expect(p3?.host, '127.0.0.1');
      expect(p3?.port, 1081);

      expect(SystemProxyDetector.parseProxyString(''), isNull);
    });

    test('parses macOS scutil --proxy output', () {
      const sample = '''
<dictionary> {
  HTTPEnable : 1
  HTTPPort : 7890
  HTTPProxy : 127.0.0.1
  HTTPSEnable : 1
  HTTPSPort : 7891
  HTTPSProxy : 127.0.0.1
}
''';
      final parsed = SystemProxyDetector.parseMacOsScutilOutput(sample);
      expect(parsed?.host, '127.0.0.1');
      expect(parsed?.port, 7891);
    });
  });

  group('AppSettingsController persistence', () {
    test('saves and reloads toolbar position, proxy, and hidden elements', () async {
      final tempDir = await Directory.systemTemp.createTemp('redgift_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final settingsFile = File(p.join(tempDir.path, 'redgift_settings.json'));
      final writer = AppSettingsController(settingsFileOverride: settingsFile);
      await writer.setToolbarPosition(ToolbarPosition.bottom);
      await writer.setHidden(PageHideOption.announcementBar, true);
      await writer.setHidden(PageHideOption.feedLiveCams, true);
      await writer.setProxyConfig(
        mode: ProxyMode.manual,
        host: '127.0.0.1',
        port: 28889,
      );
      writer.dispose();

      final reader = AppSettingsController(settingsFileOverride: settingsFile);
      await reader.load();
      expect(reader.toolbarPosition, ToolbarPosition.bottom);
      expect(reader.isHidden(PageHideOption.announcementBar), isTrue);
      expect(reader.isHidden(PageHideOption.feedLiveCams), isTrue);
      expect(reader.isHidden(PageHideOption.topNavPromoButtons), isFalse);
      expect(reader.proxyMode, ProxyMode.manual);
      expect(reader.manualProxyHost, '127.0.0.1');
      expect(reader.manualProxyPort, 28889);
      reader.dispose();
    });
  });

  testWidgets(
    'RedgiftApp renders unified toolbar with download button, switches sections, and moves toolbar top/bottom',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final manager = DownloadManager(db);
      final settings = AppSettingsController(persist: false);

      await tester.pumpWidget(
        RedgiftApp(
          database: db,
          downloadManager: manager,
          settings: settings,
          browserTabOverride: const Center(child: Text('WebView Stub')),
        ),
      );
      await tester.pump();

      final toolbarFinder = find.byKey(const Key('unified_toolbar'));
      final contentFinder = find.byKey(const Key('shell_content'));

      expect(toolbarFinder, findsOneWidget);
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.byTooltip('Forward'), findsOneWidget);
      expect(find.byTooltip('Reload'), findsOneWidget);
      expect(find.byTooltip('RedGifs Home'), findsOneWidget);
      expect(find.byTooltip('Download active media'), findsOneWidget);
      expect(find.byTooltip('Browse'), findsOneWidget);
      expect(find.byTooltip('Downloads'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);
      expect(find.text('WebView Stub'), findsOneWidget);

      // Default toolbar position is top.
      expect(
        tester.getTopLeft(toolbarFinder).dy,
        lessThan(tester.getTopLeft(contentFinder).dy),
      );

      // Switch to Downloads section (no Favorites tab).
      await tester.tap(find.byTooltip('Downloads'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Downloads'), findsOneWidget);
      expect(find.text('Favorites'), findsNothing);
      expect(find.text('No downloads yet'), findsOneWidget);

      // Switch to Settings section and move toolbar to bottom.
      await tester.tap(find.byTooltip('Settings'));
      await tester.pump();
      expect(find.text('Account & Session'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Toolbar Position'), 200);
      expect(find.text('Toolbar Position'), findsOneWidget);

      await tester.tap(find.text('Bottom'));
      await tester.pump();

      expect(settings.toolbarPosition, ToolbarPosition.bottom);
      expect(
        tester.getTopLeft(toolbarFinder).dy,
        greaterThan(tester.getTopLeft(contentFinder).dy),
      );

      // Move toolbar back to top.
      await tester.tap(find.text('Top'));
      await tester.pump();

      expect(settings.toolbarPosition, ToolbarPosition.top);
      expect(
        tester.getTopLeft(toolbarFinder).dy,
        lessThan(tester.getTopLeft(contentFinder).dy),
      );

      // Expand Global Chrome collapsible group and toggle an option.
      expect(settings.isHidden(PageHideOption.announcementBar), isFalse);
      await tester.scrollUntilVisible(
        find.text(PageHideGroup.globalChrome.title),
        200,
      );
      await tester.tap(find.text(PageHideGroup.globalChrome.title));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(PageHideOption.announcementBar.title),
        200,
      );
      await tester.tap(find.text(PageHideOption.announcementBar.title));
      await tester.pump();
      expect(settings.isHidden(PageHideOption.announcementBar), isTrue);

      // Expand Continuous Feed group and toggle Niches You Might Also Like.
      expect(settings.isHidden(PageHideOption.feedNicheExplorer), isFalse);
      await tester.scrollUntilVisible(
        find.text(PageHideGroup.continuousFeed.title),
        200,
      );
      await tester.tap(find.text(PageHideGroup.continuousFeed.title));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(PageHideOption.feedNicheExplorer.title),
        200,
      );
      await tester.tap(find.text(PageHideOption.feedNicheExplorer.title));
      await tester.pump();
      expect(settings.isHidden(PageHideOption.feedNicheExplorer), isTrue);

      // Expand Paged Feed collapsible group and toggle Suggested Creators.
      expect(
        settings.isHidden(PageHideOption.exploreSuggestedCreators),
        isFalse,
      );
      await tester.scrollUntilVisible(
        find.text(PageHideGroup.pagedFeed.title),
        200,
      );
      await tester.tap(find.text(PageHideGroup.pagedFeed.title));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(PageHideOption.exploreSuggestedCreators.title),
        200,
      );
      await tester.tap(find.text(PageHideOption.exploreSuggestedCreators.title));
      await tester.pump();
      expect(
        settings.isHidden(PageHideOption.exploreSuggestedCreators),
        isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      settings.dispose();
      await db.close();
    },
  );
}
