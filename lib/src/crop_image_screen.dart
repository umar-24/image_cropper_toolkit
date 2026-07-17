import 'package:flutter/material.dart';

import 'crop_actions.dart';
import 'crop_image_canvas.dart';
import 'crop_image_controller.dart';
import 'crop_image_models.dart';
import 'crop_screen_header.dart';
import 'crop_transform_toolbar.dart';

/// Full-screen crop UI with default header, canvas, and transform toolbar.
///
/// Use [ImageCropperToolkit.cropImage] for the common navigation flow, or push
/// this widget directly when the host app needs custom routing.
class CropImageScreen extends StatefulWidget {
  /// Creates a crop screen for [imageItem].
  const CropImageScreen({
    super.key,
    required this.imageItem,
    this.config = const CropImageConfig(),
    this.headerBuilder,
    this.bottomBarBuilder,
    this.showHeader = true,
    this.showBottomBar = true,
  });

  /// Full image and optional previous crop data to edit.
  final CropImageItem imageItem;

  /// Visual configuration for the default crop UI.
  final CropImageConfig config;

  /// Optional replacement for the default header.
  final CropBarBuilder? headerBuilder;

  /// Optional replacement for the default transform toolbar.
  final CropBarBuilder? bottomBarBuilder;

  /// Whether to show the default or custom header section.
  final bool showHeader;

  /// Whether to show the default or custom bottom toolbar section.
  final bool showBottomBar;

  @override
  State<CropImageScreen> createState() => _CropImageScreenState();
}

class _CropImageScreenState extends State<CropImageScreen> {
  late final CropImageController controller;

  @override
  void initState() {
    super.initState();
    controller = CropImageController(item: widget.imageItem);
    controller.addListener(_onControllerChanged);
    controller.loadImage();
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    // The controller owns all editing state; the widget only rebuilds the UI.
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final CropActions actions = CropActions(
      cancel: () => Navigator.of(context).maybePop(),
      save: () => _save(isTablet),
      rotateLeft: controller.rotateLeft,
      rotateRight: controller.rotateRight,
      flip: controller.flipImage,
    );

    final EdgeInsets padding = isTablet
        ? widget.config.tabletPadding
        : widget.config.mobilePadding;
    final Widget content = Padding(
      padding: padding,
      child: Column(
        children: [
          if (widget.showHeader) ...[
            if (widget.headerBuilder != null)
              widget.headerBuilder!(context, actions, controller.isProcessing)
            else
              CropScreenHeader(
                actions: actions,
                config: widget.config,
                isProcessing: controller.isProcessing,
                isTablet: isTablet,
              ),
            SizedBox(height: isTablet ? 34 : 24),
          ],
          Expanded(
            child: CropImageCanvas(
              controller: controller,
              config: widget.config,
              isTablet: isTablet,
            ),
          ),
          if (widget.showBottomBar) ...[
            SizedBox(height: isTablet ? 34 : 24),
            if (widget.bottomBarBuilder != null)
              widget.bottomBarBuilder!(
                context,
                actions,
                controller.isProcessing,
              )
            else
              CropTransformToolbar(
                actions: actions,
                config: widget.config,
                isDisabled: controller.isProcessing,
                isTablet: isTablet,
              ),
          ],
        ],
      ),
    );

    return Scaffold(
      backgroundColor: widget.config.backgroundColor,
      body: widget.config.safeArea ? SafeArea(child: content) : content,
    );
  }

  Future<void> _save(bool isTablet) async {
    // Returning through Navigator keeps the public API simple for host apps.
    final CropImageResult? result = await controller.saveCrop(isTablet);
    if (!mounted || result == null) {
      return;
    }

    Navigator.of(context).pop(result);
  }
}
