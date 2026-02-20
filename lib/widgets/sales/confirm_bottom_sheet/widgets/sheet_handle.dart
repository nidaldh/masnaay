import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import '../utils/confirm_sheet_styles.dart';

/// Draggable handle indicator for the bottom sheet
///
/// Provides visual cue that the sheet can be dragged and follows
/// Material Design bottom sheet guidelines
class SheetHandle extends StatelessWidget {
  /// Whether to use compact layout with reduced spacing
  final bool compactLayout;

  const SheetHandle({
    super.key,
    required this.compactLayout,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: Sizes.width_40,
        height: Sizes.size_5,
        margin: EdgeInsets.only(
          bottom: compactLayout ? Sizes.height_8 : Sizes.height_10,
        ),
        decoration: ConfirmSheetStyles.handleDecoration(),
      ),
    );
  }
}
