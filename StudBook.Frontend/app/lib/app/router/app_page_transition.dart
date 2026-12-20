import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppTransitionPage<T> extends CustomTransitionPage<T> {
  AppTransitionPage({required GoRouterState state, required Widget child})
    : super(
        key: state.pageKey,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        child: _OpaquePage(child: child),
        transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
      );
}

class _OpaquePage extends StatelessWidget {
  const _OpaquePage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: Theme.of(context).colorScheme.surface, child: child);
}
