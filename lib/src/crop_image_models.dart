import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';

import 'crop_actions.dart';

/// Builder used to replace the default crop screen header or bottom toolbar.
typedef CropBarBuilder =
    Widget Function(
      BuildContext context,
      CropActions actions,
      bool isProcessing,
    );

/// Builds a custom transform toolbar item.
///
/// This can return an [Icon], [Image], SVG widget from the host app, or any
/// other widget. The package intentionally does not depend on SVG packages.
typedef CropToolbarItemBuilder =
    Widget Function(BuildContext context, bool isDisabled, bool isTablet);

/// Source image and previous crop metadata for [CropImageScreen].
class CropImageItem {
  /// Creates an item from the full source image and optional previous crop.
  const CropImageItem({
    required this.fullImage,
    this.previewImage,
    this.cropRectInPixels,
  });

  /// Creates a first-time crop item from a picked or captured image.
  factory CropImageItem.fromXFile(XFile image) {
    return CropImageItem(fullImage: image, previewImage: image);
  }

  /// The full image that should be shown on the crop canvas.
  final XFile fullImage;

  /// Optional caller preview image. The cropper does not use it for editing.
  final XFile? previewImage;

  /// Previous crop rectangle in full-image pixel coordinates.
  final Rect? cropRectInPixels;

  /// Returns a copy with selected fields replaced.
  CropImageItem copyWith({
    XFile? fullImage,
    XFile? previewImage,
    Rect? cropRectInPixels,
  }) {
    return CropImageItem(
      fullImage: fullImage ?? this.fullImage,
      previewImage: previewImage ?? this.previewImage,
      cropRectInPixels: cropRectInPixels ?? this.cropRectInPixels,
    );
  }
}

/// Result returned after saving a crop.
class CropImageResult {
  const CropImageResult({
    required this.fullImage,
    required this.croppedImage,
    required this.cropRectInPixels,
  });

  /// Full working image after any rotate or flip transforms.
  final XFile fullImage;

  /// The cropped PNG output.
  final XFile croppedImage;

  /// Crop rectangle in [fullImage] pixel coordinates.
  final Rect cropRectInPixels;
}

/// Visual configuration for one transform action in the default toolbar.
class CropToolbarItemConfig {
  /// Creates configuration for one toolbar action.
  ///
  /// Use [child] for static widgets and [builder] when the widget needs access
  /// to disabled or tablet state.
  const CropToolbarItemConfig({
    this.child,
    this.icon,
    this.title,
    this.tooltip,
    this.builder,
  });

  /// Static widget for this action, such as an [Icon], [Image], or SVG widget.
  final Widget? child;

  /// Convenience fallback for Material icons.
  final IconData? icon;

  /// Optional text shown under the toolbar widget.
  final String? title;

  /// Optional tooltip used by the default toolbar button.
  final String? tooltip;

  /// Dynamic widget builder for this action.
  ///
  /// Use this when the widget needs disabled/tablet styling from the cropper.
  final CropToolbarItemBuilder? builder;
}

/// Text, colors, and spacing used by the default crop UI.
class CropImageConfig {
  /// Creates the visual and layout configuration for the default crop UI.
  const CropImageConfig({
    this.title = 'Crop Image',
    this.saveLabel = 'Save',
    this.backgroundColor = Colors.white,
    this.canvasBackgroundColor = const Color(0xFFF1F1F1),
    this.primaryColor = const Color(0xFF111827),
    this.saveButtonColor,
    this.saveButtonForegroundColor = Colors.white,
    this.cropLineColor,
    this.textColor = const Color(0xFF111827),
    this.disabledColor = const Color(0xFF9CA3AF),
    this.toolbarItemColor,
    this.toolbarItemTitleColor,
    this.rotateLeftItem = const CropToolbarItemConfig(
      icon: Icons.rotate_left_rounded,
    ),
    this.rotateRightItem = const CropToolbarItemConfig(
      icon: Icons.rotate_right_rounded,
    ),
    this.flipItem = const CropToolbarItemConfig(icon: Icons.flip_rounded),
    this.safeArea = true,
    this.mobilePadding = const EdgeInsets.fromLTRB(24, 9, 24, 24),
    this.tabletPadding = const EdgeInsets.fromLTRB(40, 24, 40, 34),
  });

  final String title;

  /// Label shown inside the default save button.
  final String saveLabel;

  /// Scaffold background color for the crop screen.
  final Color backgroundColor;

  /// Background color drawn behind the image canvas.
  final Color canvasBackgroundColor;

  /// Backward-compatible default for older color fields.
  final Color primaryColor;

  /// Save button background. Defaults to [primaryColor].
  final Color? saveButtonColor;

  /// Save button icon, text, and loader color.
  final Color saveButtonForegroundColor;

  /// Crop outline and rule-of-thirds grid color. Defaults to [primaryColor].
  final Color? cropLineColor;

  /// Text color used by the default header and toolbar icons.
  final Color textColor;

  /// Color used when default toolbar actions are disabled.
  final Color disabledColor;

  /// Default toolbar icon/widget color. Defaults to [textColor].
  final Color? toolbarItemColor;

  /// Default toolbar title color. Defaults to [toolbarItemColor] or [textColor].
  final Color? toolbarItemTitleColor;

  final CropToolbarItemConfig rotateLeftItem;

  /// Default toolbar item used for the rotate-right action.
  final CropToolbarItemConfig rotateRightItem;

  /// Default toolbar item used for the horizontal flip action.
  final CropToolbarItemConfig flipItem;

  /// Whether the crop screen content should be wrapped in [SafeArea].
  final bool safeArea;

  /// Padding used on phones.
  final EdgeInsets mobilePadding;

  /// Padding used on tablets.
  final EdgeInsets tabletPadding;

  /// Effective save button color after applying fallback rules.
  Color get resolvedSaveButtonColor => saveButtonColor ?? primaryColor;

  /// Effective crop line color after applying fallback rules.
  Color get resolvedCropLineColor => cropLineColor ?? primaryColor;

  /// Effective toolbar item color after applying fallback rules.
  Color get resolvedToolbarItemColor => toolbarItemColor ?? textColor;

  /// Effective toolbar title color after applying fallback rules.
  Color get resolvedToolbarItemTitleColor =>
      toolbarItemTitleColor ?? resolvedToolbarItemColor;
}
