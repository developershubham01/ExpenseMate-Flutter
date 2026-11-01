import 'package:flutter/material.dart';

/// Responsive wrapper adhering to DESIGN.md Section 5:
/// - Constrains max content width on tablets and wide screens (720–900dp)
/// - Centers content horizontally with natural margins on wide screens
/// - Remains full width on mobile screens (320–600dp)
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 840,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    Widget content = child;

    if (padding != null) {
      content = Padding(
        padding: padding!,
        child: content,
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(
          width: double.infinity,
          child: content,
        ),
      ),
    );
  }
}
