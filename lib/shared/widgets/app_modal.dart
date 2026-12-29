import 'package:flutter/material.dart';
import 'package:sunday_madness_official/core/layout/breakpoints.dart';

/// Phone: Bottom Sheet. Ab 600 px: Dialog, maximal 480 px.
Future<T?> showAppModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final width = MediaQuery.sizeOf(context).width;
  if (AppBreakpoints.isCompact(width)) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      builder: builder,
    );
  }

  return showDialog<T>(
    context: context,
    builder: (context) {
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.dialogMax),
          child: builder(context),
        ),
      );
    },
  );
}
