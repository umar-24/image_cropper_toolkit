import 'package:flutter/material.dart';

import 'crop_canvas_painter.dart';
import 'crop_image_controller.dart';
import 'crop_image_models.dart';

/// Interactive canvas that displays the image and forwards crop gestures.
class CropImageCanvas extends StatelessWidget {
  const CropImageCanvas({
    super.key,
    required this.controller,
    required this.config,
    required this.isTablet,
  });

  final CropImageController controller;
  final CropImageConfig config;

  /// Whether tablet sizing should be used for handles and hit targets.
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final image = controller.displayImage;
    final Rect activeCropRect = controller.cropRect;
    if (image == null) {
      return Center(
        child: CircularProgressIndicator(color: config.primaryColor),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final Size size = constraints.biggest;
        controller.updateImageRect(size);
        // Before the user drags, show either the previous crop or a default box.
        final Rect visibleCropRect = activeCropRect == Rect.zero
            ? controller.visibleInitialOrDefaultCropRect(isTablet)
            : activeCropRect;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            controller.ensureCropRect(isTablet);
            controller.startDrag(details.localPosition, isTablet);
          },
          onPanUpdate: (details) =>
              controller.updateDrag(details.delta, isTablet),
          onPanEnd: (_) => controller.endDrag(),
          child: RepaintBoundary(
            child: CustomPaint(
              size: size,
              painter: CropCanvasPainter(
                image: image,
                imageRect: controller.imageRect,
                cropRect: visibleCropRect,
                isTablet: isTablet,
                cropLineColor: config.resolvedCropLineColor,
                canvasBackgroundColor: config.canvasBackgroundColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
