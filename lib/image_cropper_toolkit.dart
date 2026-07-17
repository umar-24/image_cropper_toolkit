library;

import 'package:flutter/material.dart';

import 'src/crop_image_models.dart';
import 'src/crop_image_screen.dart';

export 'package:cross_file/cross_file.dart' show XFile;

export 'src/crop_actions.dart';
export 'src/crop_image_models.dart';
export 'src/crop_image_screen.dart';

/// Convenience entry point for opening the cropper from a host app.
///
/// Most apps should call [cropImage] instead of manually pushing
/// [CropImageScreen]. The helper returns `null` when the user leaves the screen
/// without saving.
class ImageCropperToolkit {
  const ImageCropperToolkit._();

  /// Pushes a [CropImageScreen] and returns the saved crop result.
  ///
  /// [imageItem.fullImage] is always treated as the editable full-size source.
  /// Store the returned [CropImageResult.fullImage] and
  /// [CropImageResult.cropRectInPixels] to support crop-again flows.
  static Future<CropImageResult?> cropImage({
    required BuildContext context,
    required CropImageItem imageItem,
    CropImageConfig config = const CropImageConfig(),
    CropBarBuilder? headerBuilder,
    CropBarBuilder? bottomBarBuilder,
    bool showHeader = true,
    bool showBottomBar = true,
  }) {
    return Navigator.of(context).push<CropImageResult>(
      MaterialPageRoute(
        builder: (_) => CropImageScreen(
          imageItem: imageItem,
          config: config,
          headerBuilder: headerBuilder,
          bottomBarBuilder: bottomBarBuilder,
          showHeader: showHeader,
          showBottomBar: showBottomBar,
        ),
      ),
    );
  }
}
