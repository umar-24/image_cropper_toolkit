import 'package:flutter/material.dart';

import 'crop_actions.dart';
import 'crop_image_models.dart';

/// Default bottom toolbar for rotate and flip actions.
class CropTransformToolbar extends StatelessWidget {
  const CropTransformToolbar({
    super.key,
    required this.actions,
    required this.config,
    required this.isDisabled,
    required this.isTablet,
  });

  final CropActions actions;

  /// Visual configuration and toolbar item widgets.
  final CropImageConfig config;

  /// Disables all transform buttons while image work is in progress.
  final bool isDisabled;

  /// Whether tablet sizing should be used.
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CropTransformButton(
          item: config.rotateLeftItem,
          onTap: actions.rotateLeft,
          isDisabled: isDisabled,
          config: config,
          isTablet: isTablet,
        ),
        SizedBox(width: isTablet ? 68 : 42),
        CropTransformButton(
          item: config.rotateRightItem,
          onTap: actions.rotateRight,
          isDisabled: isDisabled,
          config: config,
          isTablet: isTablet,
        ),
        SizedBox(width: isTablet ? 68 : 42),
        CropTransformButton(
          item: config.flipItem,
          onTap: actions.flip,
          isDisabled: isDisabled,
          config: config,
          isTablet: isTablet,
        ),
      ],
    );
  }
}

/// A single transform action button in the default toolbar.
class CropTransformButton extends StatelessWidget {
  const CropTransformButton({
    super.key,
    required this.item,
    required this.onTap,
    required this.isDisabled,
    required this.config,
    required this.isTablet,
  });

  final CropToolbarItemConfig item;

  /// Command to run when the button is tapped.
  final Future<void> Function() onTap;
  final bool isDisabled;
  final CropImageConfig config;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    // Priority: dynamic builder, static child, then Material icon fallback.
    final Widget itemContent =
        item.builder?.call(context, isDisabled, isTablet) ??
        item.child ??
        Icon(
          item.icon ?? Icons.crop_rotate_rounded,
          size: isTablet ? 56 : 36,
          color: isDisabled
              ? config.disabledColor
              : config.resolvedToolbarItemColor,
        );
    final Widget child = item.title == null
        ? itemContent
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              itemContent,
              SizedBox(height: isTablet ? 8 : 5),
              Text(
                item.title!,
                style: TextStyle(
                  color: isDisabled
                      ? config.disabledColor
                      : config.resolvedToolbarItemTitleColor,
                  fontSize: isTablet ? 18 : 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );

    final Widget button = InkWell(
      onTap: isDisabled ? null : onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 8 : 6),
        child: IconTheme.merge(
          data: IconThemeData(
            size: isTablet ? 56 : 36,
            color: isDisabled
                ? config.disabledColor
                : config.resolvedToolbarItemColor,
          ),
          child: child,
        ),
      ),
    );

    if (item.tooltip == null) {
      return button;
    }

    return Tooltip(message: item.tooltip!, child: button);
  }
}
