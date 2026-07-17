import 'dart:ui';

/// Converts a crop rectangle from canvas coordinates into source-image pixels.
///
/// The crop UI draws the image inside [imageRect] using `BoxFit.contain`.
/// Saving needs the same rectangle expressed in the decoded image's pixel
/// coordinate space.
Rect cropRectToImagePixels({
  required Rect cropRect,
  required Rect imageRect,
  required Size imageSize,
}) {
  final double scaleX = imageSize.width / imageRect.width;
  final double scaleY = imageSize.height / imageRect.height;
  final double sourceLeft = ((cropRect.left - imageRect.left) * scaleX).clamp(
    0,
    imageSize.width - 1,
  );
  final double sourceTop = ((cropRect.top - imageRect.top) * scaleY).clamp(
    0,
    imageSize.height - 1,
  );

  return Rect.fromLTWH(
    sourceLeft,
    sourceTop,
    (cropRect.width * scaleX).clamp(1, imageSize.width - sourceLeft),
    (cropRect.height * scaleY).clamp(1, imageSize.height - sourceTop),
  );
}

/// Converts a previously saved pixel crop back into visible canvas coordinates.
///
/// This is what makes repeat-crop possible: the full image is shown again, and
/// the old crop rectangle is placed over the same image area.
Rect imagePixelsToVisibleCropRect({
  required Rect pixelRect,
  required Rect imageRect,
  required Size imageSize,
}) {
  final double scaleX = imageRect.width / imageSize.width;
  final double scaleY = imageRect.height / imageSize.height;

  return Rect.fromLTWH(
    imageRect.left + pixelRect.left * scaleX,
    imageRect.top + pixelRect.top * scaleY,
    pixelRect.width * scaleX,
    pixelRect.height * scaleY,
  );
}

/// Keeps [rect] fully inside [bounds] and enforces a minimum side length.
Rect clampRectToBounds({
  required Rect rect,
  required Rect bounds,
  required double minSize,
}) {
  final double width = rect.width.clamp(minSize, bounds.width).toDouble();
  final double height = rect.height.clamp(minSize, bounds.height).toDouble();

  return Rect.fromLTWH(
    rect.left.clamp(bounds.left, bounds.right - width).toDouble(),
    rect.top.clamp(bounds.top, bounds.bottom - height).toDouble(),
    width,
    height,
  );
}
