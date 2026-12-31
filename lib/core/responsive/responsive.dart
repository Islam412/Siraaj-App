import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../core/l10n/app_l10n.dart';
import '../../../core/theme/app_text.dart';

/// Shared responsive helpers used across every screen so the app works on
/// narrow phones (320px+), tablets, landscape and wide web/desktop windows.
class Responsive {
  Responsive._();

  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 1024;
  static const double wideContentWidth = 1120;
  static const double compactContentWidth = 720;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static bool isCompact(BuildContext context) =>
      width(context) < compactBreakpoint;

  static bool isMedium(BuildContext context) {
    final w = width(context);
    return w >= compactBreakpoint && w < expandedBreakpoint;
  }

  static bool isExpanded(BuildContext context) =>
      width(context) >= expandedBreakpoint;

  /// Responsive page padding (tighter on small phones, roomier on wide screens).
  static double pagePadding(BuildContext context) {
    final w = width(context);
    if (w < 360) return 10;
    if (w < compactBreakpoint) return 16;
    if (w < expandedBreakpoint) return 20;
    return 28;
  }

  static EdgeInsets pageInsets(
    BuildContext context, {
    double top = 0,
    double bottom = 0,
  }) {
    final p = pagePadding(context);
    return EdgeInsets.fromLTRB(
        p, top == 0 ? p : top, p, bottom == 0 ? p : bottom);
  }

  /// Clamp any preferred dialog width to the available screen width.
  static double dialogWidth(BuildContext context, double preferred) {
    return math.min(preferred, math.max(240, width(context) - 32));
  }

  /// Clamp any preferred bottom sheet height to the available screen height.
  static double sheetHeight(
    BuildContext context, {
    double fraction = 0.88,
    double max = 680,
  }) {
    return math.min(height(context) * fraction, max);
  }

  /// Returns a safe max-width for a bottom sheet panel.
  static double sheetWidth(BuildContext context, {double max = 640}) {
    return math.min(max, math.max(240, width(context) - 24));
  }
}

/// Centers page content and caps its width on wide screens.
class CenteredContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? margin;
  final bool fillHeight;

  const CenteredContent({
    super.key,
    required this.child,
    this.maxWidth = Responsive.wideContentWidth,
    this.margin,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget result = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          minHeight: fillHeight ? double.infinity : 0,
        ),
        child: child,
      ),
    );
    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }
    return result;
  }
}

/// Adaptive AppBar title: icon + single-line ellipsized text that never
/// overflows on narrow widths or large text scales.
class ResponsiveAppBarTitle extends StatelessWidget {
  final IconData? icon;
  final String title;
  final Color? iconColor;
  final Color? textColor;
  final double fontSize;
  final double iconSize;
  final FontWeight fontWeight;

  const ResponsiveAppBarTitle({
    super.key,
    this.icon,
    required this.title,
    this.iconColor,
    this.textColor,
    this.fontSize = 22,
    this.iconSize = 24,
    this.fontWeight = FontWeight.bold,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedColor = textColor ??
        Theme.of(context).appBarTheme.titleTextStyle?.color ??
        Theme.of(context).appBarTheme.foregroundColor ??
        Colors.white;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: iconColor, size: iconSize),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            localizedScreenTitle(title, context.isEnglish),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.amiri(
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: resolvedColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// Scrollable, height- and width-clamped bottom sheet body. Prevents vertical
/// overflow for long content (e.g. Asma Allah meanings / Zakat details) on
/// small screens and keeps content readable on wide screens.
class ResponsiveSheetBody extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;
  final double maxHeightFraction;

  const ResponsiveSheetBody({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.maxWidth = 640,
    this.maxHeightFraction = 0.88,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.sheetWidth(context, max: maxWidth),
            maxHeight: Responsive.sheetHeight(
              context,
              fraction: maxHeightFraction,
            ),
          ),
          child: SingleChildScrollView(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
