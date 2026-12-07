import 'package:flutter/material.dart';

/// Shortest side, in logical pixels, at which a portrait layout is treated
/// as a tablet.
const double tabletShortestSide = 600;

/// Wide layout for a tablet, or for any device in landscape.
///
/// Phone portrait stays narrow: one column of answers. A phone turned
/// sideways uses the wide layout, including the 2×2 answer grid.
bool isWideLayout(Size size) {
  final landscape = size.width > size.height;
  return landscape || size.shortestSide >= tabletShortestSide;
}

extension ResponsiveContext on BuildContext {
  bool get isWide => isWideLayout(MediaQuery.sizeOf(this));
}
