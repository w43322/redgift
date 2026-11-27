import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class FlyToDownloadsOverlay {
  static void launch({
    required BuildContext context,
    required Rect sourceRect,
    required GlobalKey targetKey,
    ui.Image? fullImage,
    Rect? imageCropRect,
    VoidCallback? onArrived,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final targetBox =
        targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null || targetBox == null || !targetBox.hasSize) {
      fullImage?.dispose();
      onArrived?.call();
      return;
    }

    final targetOrigin = targetBox.localToGlobal(Offset.zero);
    final targetCenter = Offset(
      targetOrigin.dx + targetBox.size.width / 2,
      targetOrigin.dy + targetBox.size.height / 2,
    );

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FlyToDownloadsAnimation(
        sourceRect: sourceRect,
        targetCenter: targetCenter,
        fullImage: fullImage,
        imageCropRect: imageCropRect,
        onComplete: () {
          entry.remove();
          onArrived?.call();
        },
      ),
    );
    overlay.insert(entry);
  }
}

class _FlyToDownloadsAnimation extends StatefulWidget {
  const _FlyToDownloadsAnimation({
    required this.sourceRect,
    required this.targetCenter,
    required this.onComplete,
    this.fullImage,
    this.imageCropRect,
  });

  final Rect sourceRect;
  final Offset targetCenter;
  final ui.Image? fullImage;
  final Rect? imageCropRect;
  final VoidCallback onComplete;

  @override
  State<_FlyToDownloadsAnimation> createState() =>
      _FlyToDownloadsAnimationState();
}

class _FlyToDownloadsAnimationState extends State<_FlyToDownloadsAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.fullImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startCenter = widget.sourceRect.center;
    final endCenter = widget.targetCenter;
    final controlPoint = Offset(
      (startCenter.dx + endCenter.dx) / 2,
      (startCenter.dy < endCenter.dy ? startCenter.dy : endCenter.dy) - 48,
    );

    final rawW = widget.sourceRect.width > 0 ? widget.sourceRect.width : 160.0;
    final rawH = widget.sourceRect.height > 0 ? widget.sourceRect.height : 200.0;
    final maxScale = (260.0 / rawW) < (320.0 / rawH)
        ? (260.0 / rawW)
        : (320.0 / rawH);
    final fitScale = maxScale < 1.0 ? maxScale : 1.0;
    final startW = (rawW * fitScale).clamp(48.0, 260.0);
    final startH = (rawH * fitScale).clamp(48.0, 320.0);
    const endSize = 24.0;
    final image = widget.fullImage;
    final cropRect = widget.imageCropRect;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final flyT = Curves.easeInOutCubic.transform(_controller.value);

          final inv = 1.0 - flyT;
          final x =
              inv * inv * startCenter.dx +
              2 * inv * flyT * controlPoint.dx +
              flyT * flyT * endCenter.dx;
          final y =
              inv * inv * startCenter.dy +
              2 * inv * flyT * controlPoint.dy +
              flyT * flyT * endCenter.dy;

          final width = ui.lerpDouble(startW, endSize, flyT)!;
          final height = ui.lerpDouble(startH, endSize, flyT)!;
          final radius = ui.lerpDouble(14.0, 12.0, flyT)!;
          final opacity = flyT > 0.85
              ? (1.0 - (flyT - 0.85) / 0.15).clamp(0.0, 1.0)
              : 1.0;

          return Stack(
            children: [
              Positioned(
                left: x - width / 2,
                top: y - height / 2,
                width: width,
                height: height,
                child: Opacity(
                  opacity: opacity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black54,
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: image != null && cropRect != null
                          ? CustomPaint(
                              painter: _CroppedImagePainter(
                                image: image,
                                srcRect: cropRect,
                              ),
                            )
                          : _fallbackPlaceholder(context),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _fallbackPlaceholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Icon(
        Icons.download_rounded,
        color: scheme.primary,
        size: 32,
      ),
    );
  }
}

class _CroppedImagePainter extends CustomPainter {
  const _CroppedImagePainter({required this.image, required this.srcRect});

  final ui.Image image;
  final Rect srcRect;

  @override
  void paint(Canvas canvas, Size size) {
    final dstRect = Offset.zero & size;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    canvas.drawImageRect(image, srcRect, dstRect, paint);
  }

  @override
  bool shouldRepaint(covariant _CroppedImagePainter oldDelegate) {
    return oldDelegate.image != image || oldDelegate.srcRect != srcRect;
  }
}
