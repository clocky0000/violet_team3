import 'package:flutter/material.dart';

import '../router.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.activeRoute,
    required this.title,
    required this.child,
  });

  final String activeRoute;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          _NavButton(
            label: '고객 페이지',
            route: AppRoutes.customer,
            activeRoute: activeRoute,
          ),
          const SizedBox(width: 8),
          _NavButton(
            label: '상담사 페이지',
            route: AppRoutes.seller,
            activeRoute: activeRoute,
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.route,
    required this.activeRoute,
  });

  final String label;
  final String route;
  final String activeRoute;

  @override
  Widget build(BuildContext context) {
    final isActive = route == activeRoute;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: isActive
          ? FilledButton(onPressed: null, child: Text(label))
          : OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pushReplacementNamed(route),
              child: Text(label),
            ),
    );
  }
}
