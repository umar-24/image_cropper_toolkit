import 'package:flutter/material.dart';

import 'crop_actions.dart';
import 'crop_image_models.dart';

/// Default top bar with back, title, and save action.
class CropScreenHeader extends StatelessWidget {
  const CropScreenHeader({
    super.key,
    required this.actions,
    required this.config,
    required this.isProcessing,
    required this.isTablet,
  });

  final CropActions actions;

  /// Visual configuration for colors and labels.
  final CropImageConfig config;

  /// Whether to show a loader and disable the save button.
  final bool isProcessing;

  /// Whether tablet sizing should be used.
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: actions.cancel,
          borderRadius: BorderRadius.circular(isTablet ? 18 : 12),
          child: SizedBox(
            width: isTablet ? 34 : 22,
            height: isTablet ? 34 : 22,
            child: Icon(
              Icons.arrow_back_rounded,
              size: isTablet ? 34 : 22,
              color: config.textColor,
            ),
          ),
        ),
        SizedBox(width: isTablet ? 18 : 14),
        Text(
          config.title,
          style: TextStyle(
            fontSize: isTablet ? 26 : 20,
            fontWeight: FontWeight.w600,
            color: config.textColor,
          ),
        ),
        const Spacer(),
        Material(
          color: config.resolvedSaveButtonColor,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            onTap: isProcessing ? null : actions.save,
            borderRadius: BorderRadius.circular(9),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 22 : 14,
                vertical: isTablet ? 14 : 10,
              ),
              child: Row(
                children: [
                  if (isProcessing)
                    SizedBox(
                      width: isTablet ? 24 : 18,
                      height: isTablet ? 24 : 18,
                      child: CircularProgressIndicator(
                        color: config.saveButtonForegroundColor,
                        strokeWidth: 2,
                      ),
                    )
                  else
                    Icon(
                      Icons.check_rounded,
                      size: isTablet ? 24 : 18,
                      color: config.saveButtonForegroundColor,
                    ),
                  SizedBox(width: isTablet ? 10 : 7),
                  Text(
                    config.saveLabel,
                    style: TextStyle(
                      color: config.saveButtonForegroundColor,
                      fontSize: isTablet ? 22 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
