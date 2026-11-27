import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:drift/drift.dart';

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
  StreamSubscription<TaskUpdate>? _updatesSubscription;
  final Map<String, DownloadTask> _activeTasks = {};
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    await FileDownloader().configure(
      globalConfig: [(Config.holdingQueue, (3, 3, 3))],
    );
    await FileDownloader().trackTasks();

    _updatesSubscription = FileDownloader().updates.listen(_handleTaskUpdate);
    await FileDownloader().resumeFromBackground();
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
      ),
    );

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
          await _db.updateDownloadStatus(
            taskId: taskId,
            status: DownloadRecordStatus.completed,
            localFilePath: filePath,
            progress: 1.0,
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
