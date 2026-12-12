import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:studbook_app/app/router/app_page_transition.dart';

void main() {
  testWidgets('screens replace each other without a transition', (tester) async {
    final router = GoRouter(
      initialLocation: '/a',
      routes: [
        GoRoute(
          path: '/a',
          pageBuilder: (context, state) => AppTransitionPage(
            state: state,
            child: const Center(child: Text('Registry')),
          ),
        ),
        GoRoute(
          path: '/b',
          pageBuilder: (context, state) => AppTransitionPage(
            state: state,
            child: const Center(child: Text('Rules')),
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    router.go('/b');
    await tester.pump();

    expect(find.text('Rules'), findsOneWidget);
    expect(find.text('Registry'), findsNothing);
    expect(find.byType(FadeTransition), findsNothing);
  });
}
