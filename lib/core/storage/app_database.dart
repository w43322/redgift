import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'download_status.dart';

part 'app_database.g.dart';

class DownloadRecords extends Table {
  TextColumn get videoId => text()();
  TextColumn get taskId => text()();
  TextColumn get mp4Url => text()();
  TextColumn get posterUrl => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get referer => text().nullable()();
  TextColumn get userAgent => text().nullable()();
  TextColumn get cookie => text().nullable()();
  TextColumn get fileName => text()();
  TextColumn get directory => text()();
  TextColumn get localFilePath => text().nullable()();
  TextColumn get status =>
      text().withDefault(Constant(DownloadRecordStatus.queued.name))();
  RealColumn get progress => real().withDefault(const Constant(0.0))();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

class LocalFavorites extends Table {
  TextColumn get videoId => text()();
  TextColumn get mp4Url => text()();
  TextColumn get posterUrl => text().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get pageUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

@DriftDatabase(tables: [DownloadRecords, LocalFavorites])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'redgift'));

  @override
  int get schemaVersion => 1;

  Stream<List<DownloadRecord>> watchAllDownloads() {
    return (select(downloadRecords)..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<Set<String>> watchTrackedDownloadVideoIds() {
    return select(downloadRecords).watch().map((rows) {
      return rows
          .where(
            (r) => DownloadRecordStatus.fromValue(r.status).isBlockingDuplicate,
          )
          .map((r) => r.videoId)
          .toSet();
    });
  }

  Future<DownloadRecord?> getDownloadByVideoId(String videoId) {
    return (select(
      downloadRecords,
    )..where((t) => t.videoId.equals(videoId))).getSingleOrNull();
  }

  Future<DownloadRecord?> getDownloadByTaskId(String taskId) {
    return (select(
      downloadRecords,
    )..where((t) => t.taskId.equals(taskId))).getSingleOrNull();
  }

  Future<void> upsertDownloadRecord(DownloadRecordsCompanion entry) {
    return into(downloadRecords).insertOnConflictUpdate(entry);
  }

  Future<void> updateDownloadProgress({
    required String taskId,
    required double progress,
    DownloadRecordStatus? status,
  }) {
    final clamped = progress.clamp(0.0, 1.0);
    return (update(
      downloadRecords,
    )..where((t) => t.taskId.equals(taskId))).write(
      DownloadRecordsCompanion(
        progress: Value(clamped),
        status: status != null ? Value(status.name) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateDownloadStatus({
    required String taskId,
    required DownloadRecordStatus status,
    String? localFilePath,
    String? errorMessage,
    double? progress,
  }) {
    return (update(
      downloadRecords,
    )..where((t) => t.taskId.equals(taskId))).write(
      DownloadRecordsCompanion(
        status: Value(status.name),
        localFilePath: localFilePath != null
            ? Value(localFilePath)
            : const Value.absent(),
        errorMessage: Value(errorMessage),
        progress: progress != null
            ? Value(progress.clamp(0.0, 1.0))
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteDownloadRecord(String videoId) {
    return (delete(
      downloadRecords,
    )..where((t) => t.videoId.equals(videoId))).go();
  }

  Stream<List<LocalFavorite>> watchAllFavorites() {
    return (select(localFavorites)..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<Set<String>> watchFavoriteVideoIds() {
    return select(
      localFavorites,
    ).watch().map((rows) => rows.map((r) => r.videoId).toSet());
  }

  Future<bool> toggleFavorite({
    required String videoId,
    required String mp4Url,
    String? posterUrl,
    String? title,
    String? pageUrl,
  }) async {
    final existing = await (select(
      localFavorites,
    )..where((t) => t.videoId.equals(videoId))).getSingleOrNull();
    if (existing != null) {
      await (delete(
        localFavorites,
      )..where((t) => t.videoId.equals(videoId))).go();
      return false;
    }

    await into(localFavorites).insertOnConflictUpdate(
      LocalFavoritesCompanion.insert(
        videoId: videoId,
        mp4Url: mp4Url,
        posterUrl: Value(posterUrl),
        title: Value(title),
        pageUrl: Value(pageUrl),
      ),
    );
    return true;
  }

  Future<int> removeFavorite(String videoId) {
    return (delete(
      localFavorites,
    )..where((t) => t.videoId.equals(videoId))).go();
  }
}
