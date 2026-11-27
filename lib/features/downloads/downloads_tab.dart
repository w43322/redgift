import 'package:material_ui/material_ui.dart';

import '../../core/download/download_manager.dart';
import '../../core/storage/app_database.dart';
import '../../core/storage/download_status.dart';
import 'video_preview_page.dart';

class DownloadsTab extends StatelessWidget {
  const DownloadsTab({
    super.key,
    required this.database,
    required this.downloadManager,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: _DownloadsListView(
        database: database,
        downloadManager: downloadManager,
      ),
    );
  }
}

class _DownloadsListView extends StatelessWidget {
  const _DownloadsListView({
    required this.database,
    required this.downloadManager,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DownloadRecord>>(
      stream: database.watchAllDownloads(),
      builder: (context, snapshot) {
        final records = snapshot.data ?? const <DownloadRecord>[];
        if (records.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.download_done_rounded, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Text('No downloads yet'),
                SizedBox(height: 4),
                Text(
                  'Click Download on the toolbar while viewing any video or image',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: records.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final record = records[index];
            return _DownloadRecordTile(
              database: database,
              record: record,
              downloadManager: downloadManager,
            );
          },
        );
      },
    );
  }
}

class _DownloadRecordTile extends StatelessWidget {
  const _DownloadRecordTile({
    required this.database,
    required this.record,
    required this.downloadManager,
  });

  final AppDatabase database;
  final DownloadRecord record;
  final DownloadManager downloadManager;

  @override
  Widget build(BuildContext context) {
    final status = DownloadRecordStatus.fromValue(record.status);
    final percent = (record.progress * 100).round().clamp(0, 100);
    final canPreview =
        status == DownloadRecordStatus.completed &&
        record.localFilePath != null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canPreview
            ? () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VideoPreviewPage(
                      database: database,
                      downloadManager: downloadManager,
                      initialRecord: record,
                    ),
                  ),
                );
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PosterThumbnail(posterUrl: record.posterUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.title ?? record.videoId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_statusLabel(status)} · ${record.videoId}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _statusColor(status),
                      ),
                    ),
                    if (status == DownloadRecordStatus.downloading ||
                        status == DownloadRecordStatus.queued ||
                        status == DownloadRecordStatus.paused) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: status == DownloadRecordStatus.queued
                            ? null
                            : record.progress,
                        minHeight: 5,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$percent%',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                    if (status == DownloadRecordStatus.failed &&
                        record.errorMessage != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        record.errorMessage!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              _buildActions(context, status),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, DownloadRecordStatus status) {
    switch (status) {
      case DownloadRecordStatus.downloading:
      case DownloadRecordStatus.queued:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Pause',
              onPressed: () => downloadManager.pauseDownload(record),
              icon: const Icon(Icons.pause_rounded),
            ),
            IconButton(
              tooltip: 'Cancel',
              onPressed: () => downloadManager.cancelDownload(record),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        );
      case DownloadRecordStatus.paused:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Resume',
              onPressed: () => downloadManager.resumeDownload(record),
              icon: const Icon(Icons.play_arrow_rounded),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: () => downloadManager.deleteDownload(record),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        );
      case DownloadRecordStatus.failed:
      case DownloadRecordStatus.canceled:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Retry',
              onPressed: () => downloadManager.retryDownload(record),
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              tooltip: 'Remove record',
              onPressed: () => downloadManager.deleteDownload(record),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        );
      case DownloadRecordStatus.completed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Preview media',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VideoPreviewPage(
                      database: database,
                      downloadManager: downloadManager,
                      initialRecord: record,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.play_circle_outline_rounded),
            ),
            IconButton(
              tooltip: 'Delete file and record',
              onPressed: () => downloadManager.deleteDownload(record),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        );
    }
  }

  String _statusLabel(DownloadRecordStatus status) {
    switch (status) {
      case DownloadRecordStatus.queued:
        return 'Queued';
      case DownloadRecordStatus.downloading:
        return 'Downloading';
      case DownloadRecordStatus.paused:
        return 'Paused';
      case DownloadRecordStatus.completed:
        return 'Completed';
      case DownloadRecordStatus.failed:
        return 'Failed';
      case DownloadRecordStatus.canceled:
        return 'Canceled';
    }
  }

  Color _statusColor(DownloadRecordStatus status) {
    switch (status) {
      case DownloadRecordStatus.completed:
        return Colors.greenAccent.shade400;
      case DownloadRecordStatus.failed:
        return Colors.redAccent.shade200;
      case DownloadRecordStatus.paused:
        return Colors.amberAccent.shade200;
      case DownloadRecordStatus.downloading:
      case DownloadRecordStatus.queued:
        return Colors.lightBlueAccent.shade200;
      case DownloadRecordStatus.canceled:
        return Colors.grey;
    }
  }
}

class _PosterThumbnail extends StatelessWidget {
  const _PosterThumbnail({required this.posterUrl});

  final String? posterUrl;

  @override
  Widget build(BuildContext context) {
    final url = posterUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 56,
        height: 56,
        color: Colors.white10,
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.movie_outlined, color: Colors.white54),
              )
            : const Icon(Icons.movie_outlined, color: Colors.white54),
      ),
    );
  }
}
