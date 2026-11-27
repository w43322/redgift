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

  // Rich playback metadata
  TextColumn get mediaType => text().withDefault(const Constant('video'))();
  TextColumn get watchUrl => text().nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  RealColumn get duration => real().nullable()();
  BoolColumn get hasAudio => boolean().nullable()();
  DateTimeColumn get publishedAt => dateTime().nullable()();

  TextColumn get creatorUsername => text().nullable()();
  TextColumn get creatorDisplayName => text().nullable()();
  TextColumn get creatorProfileUrl => text().nullable()();
  TextColumn get creatorAvatarUrl => text().nullable()();
  BoolColumn get creatorVerified =>
      boolean().withDefault(const Constant(false))();

  TextColumn get description => text().nullable()();
  TextColumn get tagsJson => text().nullable()();
  TextColumn get nichesJson => text().nullable()();

  IntColumn get views => integer().nullable()();
  IntColumn get likes => integer().nullable()();
  IntColumn get fileSizeBytes => integer().nullable()();
  BoolColumn get isRemoteDeleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get metadataUpdatedAt => dateTime().nullable()();
  TextColumn get rawMetadataJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {videoId};
}

@DriftDatabase(tables: [DownloadRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'redgift'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Rebuild cleanly on schema revision as requested.
      await m.deleteTable('local_favorites');
      await m.deleteTable('download_records');
      await m.createAll();
    },
  );

  Stream<List<DownloadRecord>> watchAllDownloads() {
    return (select(downloadRecords)..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<DownloadRecord?> watchDownloadByVideoId(String videoId) {
    return (select(
      downloadRecords,
    )..where((t) => t.videoId.equals(videoId))).watchSingleOrNull();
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
    int? fileSizeBytes,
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
        fileSizeBytes: fileSizeBytes != null
            ? Value(fileSizeBytes)
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateMediaMetadata({
    required String videoId,
    required DownloadRecordsCompanion metadata,
  }) {
    return (update(
      downloadRecords,
    )..where((t) => t.videoId.equals(videoId))).write(metadata);
  }

  Future<void> markRemoteDeleted(String videoId) {
    return (update(
      downloadRecords,
    )..where((t) => t.videoId.equals(videoId))).write(
      DownloadRecordsCompanion(
        isRemoteDeleted: const Value(true),
        metadataUpdatedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteDownloadRecord(String videoId) {
    return (delete(
      downloadRecords,
    )..where((t) => t.videoId.equals(videoId))).go();
  }
}
