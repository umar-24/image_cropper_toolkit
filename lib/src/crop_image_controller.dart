import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';

import 'crop_geometry.dart';
import 'crop_image_models.dart';

/// Current drag target for the crop rectangle.
enum CropDragMode { none, move, topLeft, topRight, bottomLeft, bottomRight }

/// Owns all image editing state for [CropImageScreen].
///
/// The controller keeps UI coordinates and image pixel coordinates separate.
/// The visible crop rectangle is stored in canvas coordinates while save
/// results are converted back to source-image pixels.
class CropImageController extends ChangeNotifier {
  CropImageController({required this.item});

  /// Input image and optional previous crop metadata.
  final CropImageItem item;

  /// Decoded image currently being edited.
  ui.Image? displayImage;

  /// Current crop rectangle in canvas coordinates.
  Rect cropRect = Rect.zero;

  /// Area where [displayImage] is drawn inside the canvas.
  Rect imageRect = Rect.zero;

  /// Drag mode selected by the most recent pointer down event.
  CropDragMode dragMode = CropDragMode.none;

  /// Prevents repeatedly applying an initial crop rectangle after first layout.
  bool hasAppliedInitialCropRect = false;

  /// True while loading, transforming, or saving image bytes.
  bool isProcessing = false;

  /// Reads and decodes the full source image.
  Future<void> loadImage() async {
    _setProcessing(true);
    try {
      final Uint8List bytes = await item.fullImage.readAsBytes();
      displayImage?.dispose();
      displayImage = await decodeImage(bytes);
      cropRect = Rect.zero;
      hasAppliedInitialCropRect = false;
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  /// Decodes image bytes into a drawable [ui.Image].
  Future<ui.Image> decodeImage(Uint8List bytes) async {
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }

  /// Calculates the fitted image area for the current canvas size.
  void updateImageRect(Size canvasSize) {
    final ui.Image? image = displayImage;
    if (image == null || canvasSize.isEmpty) {
      return;
    }

    final Size imageSize = Size(
      image.width.toDouble(),
      image.height.toDouble(),
    );
    final Size fittedSize = applyBoxFit(
      BoxFit.contain,
      imageSize,
      canvasSize,
    ).destination;
    final Rect nextRect = Rect.fromLTWH(
      (canvasSize.width - fittedSize.width) / 2,
      (canvasSize.height - fittedSize.height) / 2,
      fittedSize.width,
      fittedSize.height,
    );

    if (nextRect != imageRect) {
      imageRect = nextRect;
    }
  }

  /// Returns the previous crop rectangle if available; otherwise the default.
  Rect visibleInitialOrDefaultCropRect(bool isTablet) {
    final ui.Image? image = displayImage;
    if (image == null || imageRect == Rect.zero) {
      return Rect.zero;
    }

    if (!hasAppliedInitialCropRect && item.cropRectInPixels != null) {
      return clampRectToImage(
        imagePixelsToVisibleCropRect(
          pixelRect: item.cropRectInPixels!,
          imageRect: imageRect,
          imageSize: Size(image.width.toDouble(), image.height.toDouble()),
        ),
        isTablet,
      );
    }

    return defaultCropRect();
  }

  /// Creates the default centered crop rectangle.
  Rect defaultCropRect() {
    if (imageRect == Rect.zero) {
      return Rect.zero;
    }

    return Rect.fromCenter(
      center: imageRect.center,
      width: imageRect.width * 0.74,
      height: imageRect.height * 0.38,
    );
  }

  /// Materializes the visible crop rectangle before the first drag/save.
  void ensureCropRect(bool isTablet) {
    if (cropRect != Rect.zero) {
      return;
    }

    final Rect rect = visibleInitialOrDefaultCropRect(isTablet);
    if (rect == Rect.zero) {
      return;
    }

    cropRect = rect;
    hasAppliedInitialCropRect = true;
    notifyListeners();
  }

  /// Keeps a crop rectangle inside the displayed image area.
  Rect clampRectToImage(Rect rect, bool isTablet) {
    return clampRectToBounds(
      rect: rect,
      bounds: imageRect,
      minSize: isTablet ? 110 : 76,
    );
  }

  /// Chooses whether the user is moving the crop box or resizing a corner.
  void startDrag(Offset position, bool isTablet) {
    final double hitSize = isTablet ? 52 : 34;
    final Rect rect = cropRect;

    if ((position - rect.topLeft).distance <= hitSize) {
      dragMode = CropDragMode.topLeft;
    } else if ((position - rect.topRight).distance <= hitSize) {
      dragMode = CropDragMode.topRight;
    } else if ((position - rect.bottomLeft).distance <= hitSize) {
      dragMode = CropDragMode.bottomLeft;
    } else if ((position - rect.bottomRight).distance <= hitSize) {
      dragMode = CropDragMode.bottomRight;
    } else if (rect.contains(position)) {
      dragMode = CropDragMode.move;
    } else {
      dragMode = CropDragMode.none;
    }
  }

  /// Applies a drag delta to the active move/resize mode.
  void updateDrag(Offset delta, bool isTablet) {
    final double minSize = isTablet ? 110 : 76;
    Rect rect = cropRect;

    switch (dragMode) {
      case CropDragMode.move:
        final Rect next = rect.shift(delta);
        cropRect = Rect.fromLTWH(
          next.left.clamp(imageRect.left, imageRect.right - next.width),
          next.top.clamp(imageRect.top, imageRect.bottom - next.height),
          next.width,
          next.height,
        );
        notifyListeners();
        return;
      case CropDragMode.topLeft:
        rect = Rect.fromLTRB(
          (rect.left + delta.dx).clamp(imageRect.left, rect.right - minSize),
          (rect.top + delta.dy).clamp(imageRect.top, rect.bottom - minSize),
          rect.right,
          rect.bottom,
        );
        break;
      case CropDragMode.topRight:
        rect = Rect.fromLTRB(
          rect.left,
          (rect.top + delta.dy).clamp(imageRect.top, rect.bottom - minSize),
          (rect.right + delta.dx).clamp(rect.left + minSize, imageRect.right),
          rect.bottom,
        );
        break;
      case CropDragMode.bottomLeft:
        rect = Rect.fromLTRB(
          (rect.left + delta.dx).clamp(imageRect.left, rect.right - minSize),
          rect.top,
          rect.right,
          (rect.bottom + delta.dy).clamp(rect.top + minSize, imageRect.bottom),
        );
        break;
      case CropDragMode.bottomRight:
        rect = Rect.fromLTRB(
          rect.left,
          rect.top,
          (rect.right + delta.dx).clamp(rect.left + minSize, imageRect.right),
          (rect.bottom + delta.dy).clamp(rect.top + minSize, imageRect.bottom),
        );
        break;
      case CropDragMode.none:
        return;
    }

    cropRect = rect;
    notifyListeners();
  }

  /// Clears active drag state after a pointer gesture ends.
  void endDrag() {
    dragMode = CropDragMode.none;
  }

  /// Rotates the full working image left and resets the crop rectangle.
  Future<void> rotateLeft() async {
    await transformImage(
      outputSizeFor: (image) =>
          Size(image.height.toDouble(), image.width.toDouble()),
      transform: (canvas, image) {
        canvas.translate(0, image.width.toDouble());
        canvas.rotate(-math.pi / 2);
      },
    );
  }

  /// Rotates the full working image right and resets the crop rectangle.
  Future<void> rotateRight() async {
    await transformImage(
      outputSizeFor: (image) =>
          Size(image.height.toDouble(), image.width.toDouble()),
      transform: (canvas, image) {
        canvas.translate(image.height.toDouble(), 0);
        canvas.rotate(math.pi / 2);
      },
    );
  }

  /// Mirrors the full working image horizontally and resets the crop rectangle.
  Future<void> flipImage() async {
    await transformImage(
      outputSizeFor: (image) =>
          Size(image.width.toDouble(), image.height.toDouble()),
      transform: (canvas, image) {
        canvas.translate(image.width.toDouble(), 0);
        canvas.scale(-1, 1);
      },
    );
  }

  /// Applies a canvas transform to the full working image.
  ///
  /// This produces a new full image for future crop-again flows; it does not
  /// crop the image.
  Future<void> transformImage({
    required Size Function(ui.Image image) outputSizeFor,
    required void Function(Canvas canvas, ui.Image image) transform,
  }) async {
    final ui.Image? sourceImage = displayImage;
    if (sourceImage == null || isProcessing) {
      return;
    }

    _setProcessing(true);
    try {
      final Size outputSize = outputSizeFor(sourceImage);
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      transform(canvas, sourceImage);
      canvas.drawImage(sourceImage, Offset.zero, Paint());
      final ui.Image transformedImage = await recorder.endRecording().toImage(
        outputSize.width.round(),
        outputSize.height.round(),
      );

      displayImage = transformedImage;
      cropRect = Rect.zero;
      hasAppliedInitialCropRect = true;
      sourceImage.dispose();
      notifyListeners();
    } finally {
      _setProcessing(false);
    }
  }

  /// Saves the current visible crop and returns full/cropped output files.
  Future<CropImageResult?> saveCrop(bool isTablet) async {
    final ui.Image? sourceImage = displayImage;
    if (sourceImage == null || imageRect == Rect.zero || isProcessing) {
      return null;
    }

    _setProcessing(true);
    try {
      final Rect visibleRect = cropRect == Rect.zero
          ? visibleInitialOrDefaultCropRect(isTablet)
          : cropRect;
      // Persist the crop in source-image pixels so it can be restored later.
      final Rect sourceRect = cropRectToImagePixels(
        cropRect: visibleRect,
        imageRect: imageRect,
        imageSize: Size(
          sourceImage.width.toDouble(),
          sourceImage.height.toDouble(),
        ),
      );

      final XFile savedFullImage = await saveImageToTempFile(
        sourceImage,
        'image_cropper_toolkit_full',
      );
      // Render only the selected source rectangle into a new PNG image.
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final Canvas canvas = Canvas(recorder);
      final Rect destinationRect = Rect.fromLTWH(
        0,
        0,
        sourceRect.width,
        sourceRect.height,
      );
      canvas.drawImageRect(sourceImage, sourceRect, destinationRect, Paint());
      final ui.Image croppedImage = await recorder.endRecording().toImage(
        sourceRect.width.round(),
        sourceRect.height.round(),
      );
      final ByteData? pngBytes = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      croppedImage.dispose();

      if (pngBytes == null) {
        return null;
      }

      final File outputFile = File(
        '${Directory.systemTemp.path}/image_cropper_toolkit_crop_${DateTime.now().microsecondsSinceEpoch}.png',
      );
      await outputFile.writeAsBytes(pngBytes.buffer.asUint8List(), flush: true);

      return CropImageResult(
        fullImage: savedFullImage,
        croppedImage: XFile(outputFile.path),
        cropRectInPixels: sourceRect,
      );
    } finally {
      _setProcessing(false);
    }
  }

  /// Writes a [ui.Image] to a temporary PNG file and returns it as [XFile].
  Future<XFile> saveImageToTempFile(ui.Image image, String prefix) async {
    final ByteData? pngBytes = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (pngBytes == null) {
      return item.fullImage;
    }

    final File outputFile = File(
      '${Directory.systemTemp.path}/${prefix}_${DateTime.now().microsecondsSinceEpoch}.png',
    );
    await outputFile.writeAsBytes(pngBytes.buffer.asUint8List(), flush: true);
    return XFile(outputFile.path);
  }

  /// Updates busy state and notifies listeners only when the value changes.
  void _setProcessing(bool value) {
    if (isProcessing == value) {
      return;
    }

    isProcessing = value;
    notifyListeners();
  }

  @override
  void dispose() {
    displayImage?.dispose();
    super.dispose();
  }
}
