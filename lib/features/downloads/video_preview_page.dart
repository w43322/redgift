import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/download/download_manager.dart';
import '../../core/network/redgifs_metadata_service.dart';
import '../../core/storage/app_database.dart';

class VideoPreviewPage extends StatefulWidget {
  const VideoPreviewPage({
    super.key,
    required this.database,
    required this.downloadManager,
    required this.initialRecord,
  });

  final AppDatabase database;
  final DownloadManager downloadManager;
  final DownloadRecord initialRecord;

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  VideoPlayerController? _playerController;
  String? _errorText;
  bool _isMuted = false;
  bool _isRefreshingMetadata = false;

  bool get _supportsInlineVideoPlayer =>
      Platform.isIOS || Platform.isMacOS || Platform.isAndroid;

  bool _isImagePath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _refreshLatestMetadata();
  }

  Future<void> _refreshLatestMetadata() async {
    if (_isRefreshingMetadata) return;
    setState(() => _isRefreshingMetadata = true);
    try {
      await widget.downloadManager.refreshMetadata(
        widget.initialRecord.videoId,
      );
    } finally {
      if (mounted) {
        setState(() => _isRefreshingMetadata = false);
      }
    }
  }

  Future<void> _initPlayer() async {
    final path = widget.initialRecord.localFilePath;
    if (path == null || path.isEmpty) {
      setState(() => _errorText = 'Local media path not found');
      return;
    }

    final file = File(path);
    if (!await file.exists()) {
      setState(() => _errorText = 'Local file was moved or deleted:\n$path');
      return;
    }

    if (_isImagePath(path)) {
      return;
    }

    if (!_supportsInlineVideoPlayer) {
      return;
    }

    try {
      final controller = VideoPlayerController.file(file);
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _playerController = controller;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = 'Failed to initialize video: $e');
    }
  }

  @override
  void dispose() {
    _playerController?.dispose();
    super.dispose();
  }

  Future<void> _openWithSystemPlayer(String path) async {
    try {
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', path]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [path]);
      } else if (Platform.isLinux) {
        await Process.run('xdg-open', [path]);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to launch system player: $e')),
      );
    }
  }

  List<String> _parseTags(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  List<NicheMetadata> _parseNiches(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => NicheMetadata.fromJson(Map<String, dynamic>.from(m)))
            .where((n) => n.name.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return '$count';
  }

  String _formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$bytes B';
  }

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DownloadRecord?>(
      stream: widget.database.watchDownloadByVideoId(
        widget.initialRecord.videoId,
      ),
      initialData: widget.initialRecord,
      builder: (context, snapshot) {
        final record = snapshot.data ?? widget.initialRecord;
        final title = record.creatorUsername != null
            ? '@${record.creatorUsername}'
            : (record.title ?? record.videoId);
        final path = record.localFilePath ?? '';

        return Scaffold(
          appBar: AppBar(
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: 'Refresh metadata',
                onPressed: _isRefreshingMetadata
                    ? null
                    : _refreshLatestMetadata,
                icon: _isRefreshingMetadata
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded),
              ),
            ],
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ColoredBox(
                        color: Colors.black,
                        child: Center(child: _buildMediaStage(record, path)),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      flex: 2,
                      child: _buildMetadataPanel(context, record),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  SizedBox(
                    height: (constraints.maxHeight * 0.52).clamp(240.0, 480.0),
                    width: double.infinity,
                    child: ColoredBox(
                      color: Colors.black,
                      child: Center(child: _buildMediaStage(record, path)),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(child: _buildMetadataPanel(context, record)),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMediaStage(DownloadRecord record, String path) {
    if (_errorText != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _errorText!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
      );
    }

    if (_isImagePath(path)) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 5.0,
        child: Image.file(File(path), fit: BoxFit.contain),
      );
    }

    if (!_supportsInlineVideoPlayer) {
      final poster = record.posterUrl;
      return Stack(
        fit: StackFit.expand,
        children: [
          if (poster != null && poster.isNotEmpty)
            Opacity(
              opacity: 0.45,
              child: Image.network(
                poster,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.play_circle_outline_rounded,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    record.fileName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _openWithSystemPlayer(path),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: const Text('Open in System Player'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final controller = _playerController;
    if (controller == null || !controller.value.isInitialized) {
      return const CircularProgressIndicator();
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio > 0
                  ? controller.value.aspectRatio
                  : 16 / 9,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    if (controller.value.isPlaying) {
                      controller.pause();
                    } else {
                      controller.play();
                    }
                  });
                },
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
        VideoProgressIndicator(
          controller,
          allowScrubbing: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                color: Colors.white,
                iconSize: 32,
                onPressed: () {
                  setState(() {
                    if (controller.value.isPlaying) {
                      controller.pause();
                    } else {
                      controller.play();
                    }
                  });
                },
                icon: Icon(
                  controller.value.isPlaying
                      ? Icons.pause_circle_filled_rounded
                      : Icons.play_circle_fill_rounded,
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                color: Colors.white,
                iconSize: 28,
                onPressed: () {
                  setState(() {
                    _isMuted = !_isMuted;
                    controller.setVolume(_isMuted ? 0.0 : 1.0);
                  });
                },
                icon: Icon(
                  _isMuted
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataPanel(BuildContext context, DownloadRecord record) {
    final theme = Theme.of(context);
    final tags = _parseTags(record.tagsJson);
    final niches = _parseNiches(record.nichesJson);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Creator header
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              backgroundImage:
                  (record.creatorAvatarUrl != null &&
                      record.creatorAvatarUrl!.isNotEmpty)
                  ? NetworkImage(record.creatorAvatarUrl!)
                  : null,
              child:
                  (record.creatorAvatarUrl == null ||
                      record.creatorAvatarUrl!.isEmpty)
                  ? const Icon(Icons.person_outline_rounded)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          record.creatorUsername != null
                              ? '@${record.creatorUsername}'
                              : record.videoId,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (record.creatorVerified) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                  if (record.publishedAt != null)
                    Text(
                      'Published ${_formatDate(record.publishedAt!)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),

        if (record.isRemoteDeleted) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 16,
                  color: theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Removed on RedGifs (showing archived local metadata)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        // Stats & technical chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (record.views != null)
              _StatPill(
                icon: Icons.visibility_outlined,
                label: '${_formatCount(record.views!)} views',
              ),
            if (record.likes != null)
              _StatPill(
                icon: Icons.favorite_outline_rounded,
                label: '${_formatCount(record.likes!)} likes',
              ),
            if (record.width != null && record.height != null)
              _StatPill(
                icon: Icons.aspect_ratio_rounded,
                label: '${record.width}×${record.height}',
              ),
            if (record.duration != null && record.duration! > 0)
              _StatPill(
                icon: Icons.timer_outlined,
                label: '${record.duration!.toStringAsFixed(1)}s',
              ),
            if (record.hasAudio != null)
              _StatPill(
                icon: record.hasAudio!
                    ? Icons.volume_up_outlined
                    : Icons.volume_off_outlined,
                label: record.hasAudio! ? 'Audio' : 'Silent',
              ),
            if (record.fileSizeBytes != null)
              _StatPill(
                icon: Icons.storage_rounded,
                label: _formatFileSize(record.fileSizeBytes!),
              ),
          ],
        ),

        if (record.description != null && record.description!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Description',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            record.description!,
            style: theme.textTheme.bodyMedium,
          ),
        ],

        if (tags.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Tags',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in tags)
                Chip(
                  label: Text('#$tag'),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],

        if (niches.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Niches',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final niche in niches)
                Chip(
                  avatar: const Icon(Icons.category_outlined, size: 16),
                  label: Text(niche.name),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],

        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 8),
        SelectableText(
          'ID: ${record.videoId}\n'
          'Watch URL: ${record.watchUrl ?? "https://www.redgifs.com/watch/${record.videoId}"}\n'
          'Metadata synced: ${record.metadataUpdatedAt != null ? record.metadataUpdatedAt!.toLocal().toString().split('.').first : "Not yet synced"}',
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
