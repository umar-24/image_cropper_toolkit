import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper_toolkit/image_cropper_toolkit.dart';
import 'package:image_cropper_toolkit/src/crop_geometry.dart';

void main() {
  // These tests cover the non-UI crop math that must stay stable for repeat
  // cropping and saving.
  test('default config keeps expected labels and colors', () {
    const config = CropImageConfig();

    expect(config.title, 'Crop Image');
    expect(config.saveLabel, 'Save');
    expect(config.safeArea, isTrue);
    expect(config.canvasBackgroundColor, const Color(0xFFF1F1F1));
    expect(config.resolvedSaveButtonColor, config.primaryColor);
    expect(config.resolvedCropLineColor, config.primaryColor);
    expect(config.rotateLeftItem.icon, Icons.rotate_left_rounded);
    expect(config.rotateRightItem.icon, Icons.rotate_right_rounded);
    expect(config.flipItem.icon, Icons.flip_rounded);
  });

  test('maps visible crop rect to image pixels', () {
    final rect = cropRectToImagePixels(
      cropRect: const Rect.fromLTWH(20, 30, 50, 40),
      imageRect: const Rect.fromLTWH(10, 20, 100, 80),
      imageSize: const Size(1000, 800),
    );

    expect(rect, const Rect.fromLTWH(100, 100, 500, 400));
  });

  test('maps previous image pixel crop back to visible rect', () {
    final rect = imagePixelsToVisibleCropRect(
      pixelRect: const Rect.fromLTWH(100, 100, 500, 400),
      imageRect: const Rect.fromLTWH(10, 20, 100, 80),
      imageSize: const Size(1000, 800),
    );

    expect(rect, const Rect.fromLTWH(20, 30, 50, 40));
  });

  test('clamps crop rect inside image bounds with minimum size', () {
    final rect = clampRectToBounds(
      rect: const Rect.fromLTWH(-10, -20, 30, 40),
      bounds: const Rect.fromLTWH(0, 0, 100, 80),
      minSize: 50,
    );

    expect(rect, const Rect.fromLTWH(0, 0, 50, 50));
  });
}
