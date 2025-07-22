// =======================>> Flutter Core
import 'package:flutter/material.dart';

// A reusable helper function for showing a custom bottom sheet
void showCustomBottomSheet({
  required BuildContext context, // Required to show the bottom sheet
  required Widget Function(BuildContext) builder, // Custom content builder for the sheet
  bool isScrollControlled = true, // Default to true to allow full height
  bool useRootNavigator = false,
  Color? backgroundColor,
  ShapeBorder? shape = const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
  ), // Default top rounded corners
  Color? barrierColor,
  bool enableDrag = true,
  double? elevation,
  bool isDismissible = true,
  bool? showDragHandle, // For newer Flutter versions (if applicable)
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    backgroundColor: backgroundColor ?? Colors.white,
    shape: shape,
    barrierColor: barrierColor,
    enableDrag: enableDrag,
    elevation: elevation ?? 8.0,
    isDismissible: isDismissible,
    // Optional drag handle if supported in Flutter version
    // showDragHandle: showDragHandle,
    builder: (context) {
      return SafeArea(
        top: false, // Disable top safe area to avoid extra padding with app bar
        child: builder(context), // Remove extra padding to let content define height
      );
    },
  );
}