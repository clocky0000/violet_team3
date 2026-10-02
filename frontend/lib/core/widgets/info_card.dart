import 'package:flutter/material.dart';

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.shadows,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    if (shadows != null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: shadows,
        ),
        child: Padding(padding: padding, child: child),
      );
    }

    return Card(
      child: Padding(padding: padding, child: child),
    );
  }
}
