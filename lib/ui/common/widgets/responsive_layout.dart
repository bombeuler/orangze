import 'package:flutter/material.dart';

/// Unified responsive layout breakpoints across mobile and desktop targets.
const double kCompactBreakpoint = 680.0;
const double kSplitLayoutBreakpoint = 840.0;
const double kExpandedBreakpoint = 1080.0;

enum ScreenLayoutSize { compact, medium, expanded }

extension ResponsiveLayoutContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  ScreenLayoutSize get layoutSize {
    final width = screenWidth;
    if (width >= kExpandedBreakpoint) return ScreenLayoutSize.expanded;
    if (width >= kCompactBreakpoint) return ScreenLayoutSize.medium;
    return ScreenLayoutSize.compact;
  }

  bool get isCompact => screenWidth < kCompactBreakpoint;
  bool get isWideLayout => screenWidth >= kCompactBreakpoint;
  bool get useSplitLayout => screenWidth >= kSplitLayoutBreakpoint;
  bool get isExpandedDesktop => screenWidth >= kExpandedBreakpoint;
}

/// Exposes whether [MainShell] is currently rendering sidebar navigation and
/// whether the expanded desktop sidebar already provides primary actions.
class DesktopShellScope extends InheritedWidget {
  const DesktopShellScope({
    super.key,
    required this.hasSidebarNavigation,
    required this.hasExpandedSidebar,
    required super.child,
  });

  final bool hasSidebarNavigation;
  final bool hasExpandedSidebar;

  static bool hasSidebarNavigationOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<DesktopShellScope>()
            ?.hasSidebarNavigation ??
        false;
  }

  static bool hasExpandedSidebarOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<DesktopShellScope>()
            ?.hasExpandedSidebar ??
        false;
  }

  @override
  bool updateShouldNotify(DesktopShellScope oldWidget) {
    return hasSidebarNavigation != oldWidget.hasSidebarNavigation ||
        hasExpandedSidebar != oldWidget.hasExpandedSidebar;
  }
}

/// Centers content horizontally and constrains its maximum width on wide screens
/// while remaining full-width on compact mobile layouts.
class CenteredContentContainer extends StatelessWidget {
  const CenteredContentContainer({
    super.key,
    required this.child,
    this.maxWidth = 820.0,
    this.padding,
    this.shrinkWrapHeight = false,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrapHeight;

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.infinity, child: child),
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: shrinkWrapHeight ? 1.0 : null,
      child: content,
    );
  }
}

int adaptiveGridColumns(
  double width, {
  double minTileWidth = 280,
  int minColumns = 1,
  int maxColumns = 4,
}) {
  if (width <= 0 || minTileWidth <= 0) return minColumns;
  return (width / minTileWidth).floor().clamp(minColumns, maxColumns);
}
