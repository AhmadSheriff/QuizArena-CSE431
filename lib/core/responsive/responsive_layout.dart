import 'package:flutter/material.dart';

import 'breakpoints.dart';

/// Picks [wide] on a tablet or in landscape, and [narrow] on a phone in portrait.
///
/// Keep view-models above this widget. The two children are swapped on
/// rotation, so state stored inside only one of them is discarded.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.narrow,
    required this.wide,
  });

  final Widget narrow;
  final Widget wide;

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(MediaQuery.sizeOf(context))) {
      return wide;
    }
    return narrow;
  }
}
