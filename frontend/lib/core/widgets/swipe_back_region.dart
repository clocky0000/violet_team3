import 'package:flutter/material.dart';

/// Edge swipes use the visible header's action, including in-page form steps.
class SwipeBackRegion extends StatefulWidget {
  const SwipeBackRegion({super.key, required this.child});
  final Widget child;

  @override
  State<SwipeBackRegion> createState() => _SwipeBackRegionState();
}

class _SwipeBackRegionState extends State<SwipeBackRegion> {
  final Map<Object, VoidCallback> callbacks = {};
  Offset? start;
  double distance = 0;

  @override
  Widget build(BuildContext context) => _BackScope(
    region: this,
    child: GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragDown: (details) {
        start = details.localPosition.dx <= 24 ? details.localPosition : null;
        distance = 0;
      },
      onHorizontalDragUpdate: (details) {
        if (start != null) distance += details.delta.dx;
      },
      onHorizontalDragCancel: () => start = null,
      onHorizontalDragEnd: (details) {
        final shouldGoBack =
            start != null &&
            distance >= 72 &&
            (details.primaryVelocity ?? 0) >= 0;
        start = null;
        if (shouldGoBack &&
            callbacks.isNotEmpty &&
            (ModalRoute.of(context)?.isCurrent ?? false)) {
          callbacks.values.last();
        }
      },
      child: widget.child,
    ),
  );
}

class _BackScope extends InheritedWidget {
  const _BackScope({required this.region, required super.child});
  final _SwipeBackRegionState region;
  @override
  bool updateShouldNotify(_BackScope oldWidget) => oldWidget.region != region;
}

class SwipeBackTarget extends StatefulWidget {
  const SwipeBackTarget({super.key, required this.onBack, required this.child});
  final VoidCallback? onBack;
  final Widget child;
  @override
  State<SwipeBackTarget> createState() => _SwipeBackTargetState();
}

class _SwipeBackTargetState extends State<SwipeBackTarget> {
  _SwipeBackRegionState? region;
  void register() {
    region?.callbacks.remove(this);
    if (widget.onBack != null) region?.callbacks[this] = widget.onBack!;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    region?.callbacks.remove(this);
    region = context.dependOnInheritedWidgetOfExactType<_BackScope>()?.region;
    register();
  }

  @override
  void didUpdateWidget(SwipeBackTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    register();
  }

  @override
  void dispose() {
    region?.callbacks.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
