import 'dart:math' as math;

import 'package:flutter/material.dart';

class Responsive {
  Responsive._(this.context);

  final BuildContext context;

  static Responsive of(BuildContext context) => Responsive._(context);

  Size get size => MediaQuery.sizeOf(context);
  double get width => size.width;
  double get height => size.height;
  double get shortestSide => math.min(width, height);

  bool get isSmallPhone => width < 360;
  bool get isPhone => width < 600;
  bool get isTablet => width >= 600;

  double scale(
    double base, {
    double minFactor = 0.84,
    double maxFactor = 1.18,
  }) {
    final factor = (shortestSide / 390).clamp(minFactor, maxFactor);
    return base * factor;
  }

  double spacing(double base) => scale(base);

  int adaptiveColumns({
    required double minTileWidth,
    int maxColumns = 6,
  }) {
    final count = (width / minTileWidth).floor();
    return math.max(1, math.min(maxColumns, count));
  }
}

extension ResponsiveContext on BuildContext {
  Responsive get responsive => Responsive.of(this);
}
