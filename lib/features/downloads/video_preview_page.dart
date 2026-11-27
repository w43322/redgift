import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../core/storage/app_database.dart';

class VideoPreviewPage extends StatefulWidget {
  const VideoPreviewPage({super.key, required this.record});

  final DownloadRecord record;

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  VideoPlayerController? _playerController;
  String? _errorText;
  bool _isMuted = false;

  bool get _supportsInlineVideoPlayer =>
      Platform.isIOS || Platform.isMacOS || Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final path = widget.record.localFilePath;
    if (path == null || path.isEmpty) {
      setState(() => _errorText = 'Local video path not found');
      return;
    }

    final file = File(path);
    if (!await file.exists()) {
      setState(() => _errorText = 'Local file was moved or deleted:\n$path');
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to launch system player: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.record.title ?? widget.record.videoId;
    final path = widget.record.localFilePath ?? '';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Center(child: _buildBody(path)),
    );
  }

  Widget _buildBody(String path) {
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

    if (!_supportsInlineVideoPlayer) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.video_file_rounded,
              size: 64,
              color: Colors.white70,
            ),
            const SizedBox(height: 16),
            Text(
              widget.record.fileName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              path,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _openWithSystemPlayer(path),
              icon: const Icon(Icons.open_in_new_rounded),
              label: const Text('Open in System Player'),
            ),
          ],
        ),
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
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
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
        ),
      ],
    );
  }
}
