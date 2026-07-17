import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints the fitted image, crop grid, crop border, and corner handles.
class CropCanvasPainter extends CustomPainter {
  const CropCanvasPainter({
    required this.image,
    required this.imageRect,
    required this.cropRect,
    required this.isTablet,
    required this.cropLineColor,
    required this.canvasBackgroundColor,
  });

  final ui.Image image;
  final Rect imageRect;
  final Rect cropRect;
  final bool isTablet;
  final Color cropLineColor;
  final Color canvasBackgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    // Fill the canvas first so transparent images remain readable.
    final Paint backgroundPaint = Paint()..color = canvasBackgroundColor;
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      imageRect,
      Paint()..filterQuality = FilterQuality.high,
    );

    if (cropRect == Rect.zero) {
      return;
    }

    // Draw grid before the border so the frame stays visually crisp.
    _drawCropGrid(canvas);
    _drawCropFrame(canvas);
    _drawHandles(canvas);
  }

  /// Draws the outer crop rectangle.
  void _drawCropFrame(Canvas canvas) {
    final Paint framePaint = Paint()
      ..color = cropLineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isTablet ? 2.5 : 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawRect(cropRect, framePaint);
  }

  /// Draws rule-of-thirds guides inside the crop rectangle.
  void _drawCropGrid(Canvas canvas) {
    final Paint gridPaint = Paint()
      ..color = cropLineColor
      ..strokeWidth = isTablet ? 1.5 : 1;
    final double thirdWidth = cropRect.width / 3;
    final double thirdHeight = cropRect.height / 3;

    for (int index = 1; index < 3; index++) {
      final double x = cropRect.left + thirdWidth * index;
      canvas.drawLine(
        Offset(x, cropRect.top),
        Offset(x, cropRect.bottom),
        gridPaint,
      );

      final double y = cropRect.top + thirdHeight * index;
      canvas.drawLine(
        Offset(cropRect.left, y),
        Offset(cropRect.right, y),
        gridPaint,
      );
    }
  }

  /// Draws draggable corner handles.
  void _drawHandles(Canvas canvas) {
    final Paint handlePaint = Paint()..color = cropLineColor;
    final double radius = isTablet ? 18 : 12;
    canvas.drawCircle(cropRect.topLeft, radius, handlePaint);
    canvas.drawCircle(cropRect.topRight, radius, handlePaint);
    canvas.drawCircle(cropRect.bottomLeft, radius, handlePaint);
    canvas.drawCircle(cropRect.bottomRight, radius, handlePaint);
  }

  @override
  bool shouldRepaint(covariant CropCanvasPainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.imageRect != imageRect ||
        oldDelegate.cropRect != cropRect ||
        oldDelegate.cropLineColor != cropLineColor ||
        oldDelegate.canvasBackgroundColor != canvasBackgroundColor;
  }
}
