import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'responsive_layout.dart';

/// Displays a modal bottom sheet on compact mobile viewports (`< 680px`) and a
/// centered, bounded rounded [Dialog] on tablet/desktop viewports (`>= 680px`).
Future<T?> showAdaptiveSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool showDragHandle = false,
  bool showDesktopCloseButton = true,
  double desktopMaxWidth = 540.0,
  double desktopMaxHeightFactor = 0.82,
}) {
  if (!context.isWideLayout) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      showDragHandle: showDragHandle,
      builder: builder,
    );
  }

  return showDialog<T>(
    context: context,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      final viewportHeight = MediaQuery.sizeOf(dialogContext).height;
      final maxHeight = math.max(240.0, viewportHeight * desktopMaxHeightFactor);
      final showHeader = title != null || showDesktopCloseButton;

      return Dialog(
        key: const ValueKey('adaptive_sheet_dialog'),
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          key: const ValueKey('adaptive_sheet_content'),
          constraints: BoxConstraints(
            maxWidth: desktopMaxWidth,
            maxHeight: maxHeight,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHeader) ...[
                Padding(
                  padding: title != null
                      ? const EdgeInsets.fromLTRB(20, 12, 8, 8)
                      : const EdgeInsets.fromLTRB(16, 6, 8, 0),
                  child: Row(
                    children: [
                      if (title != null)
                        Expanded(
                          child: Text(
                            title,
                            style: Theme.of(dialogContext).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      else
                        const Spacer(),
                      if (showDesktopCloseButton)
                        IconButton(
                          key: const ValueKey('adaptive_sheet_close_button'),
                          tooltip: MaterialLocalizations.of(
                            dialogContext,
                          ).closeButtonTooltip,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: const Icon(Icons.close, size: 20),
                        ),
                    ],
                  ),
                ),
                if (title != null)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colors.outlineVariant.withAlpha(110),
                  ),
              ],
              Flexible(child: builder(dialogContext)),
            ],
          ),
        ),
      );
    },
  );
}
