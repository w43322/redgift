import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:drift/drift.dart';

import '../network/redgifs_metadata_service.dart';
import '../network/system_proxy.dart';
import '../settings/app_settings.dart';
import '../storage/app_database.dart';
import '../storage/download_status.dart';
import 'download_request.dart';

enum EnqueueOutcome { enqueued, duplicate, failed }

class EnqueueResult {
  const EnqueueResult({
    required this.outcome,
    required this.message,
    this.existingRecord,
  });

  final EnqueueOutcome outcome;
  final String message;
  final DownloadRecord? existingRecord;
}

class DownloadManager {
  DownloadManager(this._db);

  static const String downloadGroup = 'redgift_videos';
  static const String downloadSubDirectory = 'redgift_videos';

  final AppDatabase _db;
  final RedgifsMetadataService _metadataService = RedgifsMetadataService();
  AppSettingsController? _settings;
  StreamSubscription<TaskUpdate>? _updatesSubscription;
  final Map<String, DownloadTask> _activeTasks = {};
  bool _initialized = false;

  Future<void> initialize({AppSettingsController? settings}) async {
    if (_initialized) return;
    _initialized = true;
    _settings = settings;

    await FileDownloader().configure(
      globalConfig: [
        (Config.holdingQueue, (3, 3, 3)),
        (Config.requestTimeout, const Duration(seconds: 30)),
      ],
    );
    await applyProxySettings(settings);
    await FileDownloader().trackTasks();

    _updatesSubscription = FileDownloader().updates.listen(_handleTaskUpdate);
    await FileDownloader().resumeFromBackground();
  }

  Future<ProxyEndpoint?> applyProxySettings(
    AppSettingsController? settings,
  ) async {
    _settings = settings ?? _settings;
    final mode = _settings?.proxyMode ?? ProxyMode.system;
    ProxyEndpoint? resolved;

    switch (mode) {
      case ProxyMode.direct:
        await FileDownloader().configure(globalConfig: [(Config.proxy, false)]);
        return null;
      case ProxyMode.manual:
        final host = settings?.manualProxyHost.trim() ?? '';
        final port = settings?.manualProxyPort ?? 0;
        if (host.isNotEmpty && port > 0 && port <= 65535) {
          resolved = ProxyEndpoint(host: host, port: port);
          await FileDownloader().configure(
            globalConfig: [(Config.proxy, (resolved.host, resolved.port))],
          );
        } else {
          await FileDownloader().configure(
            globalConfig: [(Config.proxy, false)],
          );
        }
        return resolved;
      case ProxyMode.system:
        resolved = await SystemProxyDetector.detect();
        if (resolved != null) {
          await FileDownloader().configure(
            globalConfig: [(Config.proxy, (resolved.host, resolved.port))],
          );
        } else {
          await FileDownloader().configure(
            globalConfig: [(Config.proxy, false)],
          );
        }
        return resolved;
    }
  }

  Future<void> dispose() async {
    await _updatesSubscription?.cancel();
    _updatesSubscription = null;
  }

  Future<EnqueueResult> enqueueDownload(DownloadRequest request) async {
    final existing = await _db.getDownloadByVideoId(request.videoId);
    if (existing != null) {
      final status = DownloadRecordStatus.fromValue(existing.status);
      if (status.isBlockingDuplicate) {
        final label = status == DownloadRecordStatus.completed
            ? 'Video already downloaded'
            : 'Video is already in the download queue';
        return EnqueueResult(
          outcome: EnqueueOutcome.duplicate,
          message: label,
          existingRecord: existing,
        );
      }
    }

    final taskId = '${request.videoId}_${DateTime.now().millisecondsSinceEpoch}';
    final fileName = request.suggestedFileName();
    final task = DownloadTask(
      taskId: taskId,
      url: request.mp4Url,
      filename: fileName,
      directory: downloadSubDirectory,
      baseDirectory: BaseDirectory.applicationDocuments,
      group: downloadGroup,
      headers: request.buildHeaders(),
      updates: Updates.statusAndProgress,
      allowPause: true,
      retries: 2,
      metaData: request.videoId,
    );

    final now = DateTime.now();
    await _db.upsertDownloadRecord(
      DownloadRecordsCompanion(
        videoId: Value(request.videoId),
        taskId: Value(taskId),
        mp4Url: Value(request.mp4Url),
        posterUrl: Value(request.posterUrl),
        title: Value(request.title),
        referer: Value(request.referer),
        userAgent: Value(request.userAgent),
        cookie: Value(request.cookie),
        fileName: Value(fileName),
        directory: const Value(downloadSubDirectory),
        localFilePath: const Value(null),
        status: Value(DownloadRecordStatus.queued.name),
        progress: const Value(0.0),
        errorMessage: const Value(null),
        createdAt: Value(existing?.createdAt ?? now),
        updatedAt: Value(now),
        mediaType: Value(request.mediaType),
        watchUrl: Value(request.watchUrl),
        width: Value(request.width),
        height: Value(request.height),
        duration: Value(request.duration),
        hasAudio: Value(request.hasAudio),
        creatorUsername: Value(request.creatorUsername),
        creatorDisplayName: Value(request.creatorUsername),
        creatorProfileUrl: Value(request.creatorProfileUrl),
        creatorAvatarUrl: Value(request.creatorAvatarUrl),
        creatorVerified: Value(request.creatorVerified),
        description: Value(request.description),
        tagsJson: Value(request.tagsJson),
        views: Value(request.views),
        likes: Value(request.likes),
      ),
    );

    // Enrich full metadata from RedGifs v2 API in the background.
    unawaited(refreshMetadata(request.videoId));

    _activeTasks[taskId] = task;
    final enqueued = await FileDownloader().enqueue(task);
    if (!enqueued) {
      _activeTasks.remove(taskId);
      await _db.updateDownloadStatus(
        taskId: taskId,
        status: DownloadRecordStatus.failed,
        errorMessage: 'Failed to enqueue native download task',
      );
      return const EnqueueResult(
        outcome: EnqueueOutcome.failed,
        message: 'Failed to enqueue download',
      );
    }

    return const EnqueueResult(
      outcome: EnqueueOutcome.enqueued,
      message: 'Added to download queue',
    );
  }

  Future<bool> refreshMetadata(String videoId) async {
    final result = await _metadataService.fetchMetadata(
      videoId,
      settings: _settings,
    );
    if (result == null) return false;
    if (result.isRemoteDeleted) {
      await _db.markRemoteDeleted(videoId);
      return true;
    }
    if (result.companion != null) {
      await _db.updateMediaMetadata(
        videoId: videoId,
        metadata: result.companion!,
      );
      return true;
    }
    return false;
  }

  Future<bool> pauseDownload(DownloadRecord record) async {
    final task = await _resolveDownloadTask(record);
    if (task == null) return false;
    final paused = await FileDownloader().pause(task);
    if (paused) {
      await _db.updateDownloadStatus(
        taskId: record.taskId,
        status: DownloadRecordStatus.paused,
      );
    }
    return paused;
  }

  Future<bool> resumeDownload(DownloadRecord record) async {
    final task = await _resolveDownloadTask(record);
    if (task == null) {
      final result = await retryDownload(record);
      return result.outcome == EnqueueOutcome.enqueued;
    }
    final resumed = await FileDownloader().resume(task);
    if (resumed) {
      await _db.updateDownloadStatus(
        taskId: record.taskId,
        status: DownloadRecordStatus.downloading,
      );
    }
    return resumed;
  }

  Future<EnqueueResult> retryDownload(DownloadRecord record) async {
    await FileDownloader().cancelTaskWithId(record.taskId);
    _activeTasks.remove(record.taskId);

    await _db.updateDownloadStatus(
      taskId: record.taskId,
      status: DownloadRecordStatus.canceled,
    );

    return enqueueDownload(
      DownloadRequest(
        videoId: record.videoId,
        mp4Url: record.mp4Url,
        posterUrl: record.posterUrl,
        referer: record.referer,
        userAgent: record.userAgent,
        cookie: record.cookie,
        title: record.title,
      ),
    );
  }

  Future<void> cancelDownload(DownloadRecord record) async {
    await FileDownloader().cancelTaskWithId(record.taskId);
    _activeTasks.remove(record.taskId);
    await _db.updateDownloadStatus(
      taskId: record.taskId,
      status: DownloadRecordStatus.canceled,
    );
  }

  Future<void> deleteDownload(
    DownloadRecord record, {
    bool deleteFile = true,
  }) async {
    final status = DownloadRecordStatus.fromValue(record.status);
    if (status.isActive || status == DownloadRecordStatus.paused) {
      await FileDownloader().cancelTaskWithId(record.taskId);
      _activeTasks.remove(record.taskId);
    }

    if (deleteFile && record.localFilePath != null) {
      final file = File(record.localFilePath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    await _db.deleteDownloadRecord(record.videoId);
  }

  Future<DownloadTask?> _resolveDownloadTask(DownloadRecord record) async {
    final cached = _activeTasks[record.taskId];
    if (cached != null) return cached;

    final tracked = await FileDownloader().database.recordForId(record.taskId);
    final task = tracked?.task;
    if (task is DownloadTask) {
      _activeTasks[record.taskId] = task;
      return task;
    }
    return null;
  }

  Future<void> _handleTaskUpdate(TaskUpdate update) async {
    final taskId = update.task.taskId;
    if (update is TaskProgressUpdate) {
      if (update.progress >= 0) {
        await _db.updateDownloadProgress(
          taskId: taskId,
          progress: update.progress,
          status: DownloadRecordStatus.downloading,
        );
      }
      return;
    }

    if (update is TaskStatusUpdate) {
      switch (update.status) {
        case TaskStatus.enqueued:
        case TaskStatus.waitingToRetry:
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.queued,
          );
          break;
        case TaskStatus.running:
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.downloading,
          );
          break;
        case TaskStatus.paused:
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.paused,
          );
          break;
        case TaskStatus.complete:
          final filePath = await update.task.filePath();
          _activeTasks.remove(taskId);
          int? fileSizeBytes;
          try {
            final f = File(filePath);
            if (await f.exists()) {
              fileSizeBytes = await f.length();
            }
          } catch (_) {}
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.completed,
            localFilePath: filePath,
            progress: 1.0,
            fileSizeBytes: fileSizeBytes,
          );
          break;
        case TaskStatus.failed:
        case TaskStatus.notFound:
          _activeTasks.remove(taskId);
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.failed,
            errorMessage: update.exception?.description ?? 'Download failed (${update.status.name})',
          );
          break;
        case TaskStatus.canceled:
          _activeTasks.remove(taskId);
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.canceled,
          );
          break;
      }
    }
  }
}
