import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/bloc/session_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/client_home/presentation/pages/client_home_page.dart';
import '../../features/integrations/presentation/bloc/integrations_bloc.dart';
import '../../features/integrations/presentation/pages/integrations_page.dart';
import '../../features/breeding_requests/presentation/bloc/my_requests_bloc.dart';
import '../../features/breeding_requests/presentation/bloc/staff_requests_bloc.dart';
import '../../features/breeding_requests/presentation/pages/my_requests_page.dart';
import '../../features/breeding_requests/presentation/pages/requests_page.dart';
import '../../features/movements/domain/entities/movement_report.dart';
import '../../features/pair_check/presentation/bloc/pair_check_bloc.dart';
import '../../features/pair_check/presentation/pages/pair_check_page.dart';
import '../../features/movements/presentation/bloc/movements_bloc.dart';
import '../../features/movements/presentation/pages/movements_page.dart';
import '../../features/compatibility_rules/presentation/bloc/rules_bloc.dart';
import '../../features/compatibility_rules/presentation/pages/rules_page.dart';
import '../../features/horses/presentation/details/bloc/horse_details_bloc.dart';
import '../../features/horses/presentation/details/bloc/placements_bloc.dart';
import '../../features/horses/presentation/details/bloc/records_bloc.dart';
import '../../features/horses/presentation/details/bloc/stallion_history_bloc.dart';
import '../../features/horses/presentation/details/pages/horse_details_page.dart';
import '../../features/horses/presentation/form/bloc/horse_form_bloc.dart';
import '../../features/horses/presentation/form/pages/horse_form_page.dart';
import '../../features/horses/presentation/registry/bloc/registry_bloc.dart';
import '../../features/horses/presentation/registry/pages/registry_page.dart';
import '../di/injector.dart';
import '../shell/app_shell.dart';
import '../shell/navigation_destinations.dart';
import 'app_page_transition.dart';
import 'app_routes.dart';

GoRouter createRouter(SessionBloc session) {
  const staffPrefixes = [
    AppRoutes.registry,
    AppRoutes.rules,
    AppRoutes.movements,
    AppRoutes.integrations,
    AppRoutes.pairCheck,
    AppRoutes.requests,
  ];

  return GoRouter(
    initialLocation: AppRoutes.root,
    refreshListenable: _StreamListenable(session.stream),
    redirect: (context, state) {
      final location = state.uri.path;
      final atLogin = location == AppRoutes.login;
      final user = session.state.user;
      if (user == null) return atLogin ? null : AppRoutes.login;
      final home = NavigationDestinations.homeFor(user.role);
      if (atLogin) return home;
      final staffOnly = staffPrefixes.any(location.startsWith);
      if (user.role == UserRole.client && staffOnly) return home;
      if (user.role == UserRole.ranchStaff &&
          (location.startsWith(AppRoutes.client) || location.startsWith(AppRoutes.myRequests))) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => AppTransitionPage(state: state, child: const LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.root,
        redirect: (context, state) {
          final user = session.state.user;
          return user == null ? AppRoutes.login : NavigationDestinations.homeFor(user.role);
        },
      ),
      ShellRoute(
        pageBuilder: (context, state, child) => AppTransitionPage(
          state: state,
          child: AppShell(child: child),
        ),
        routes: [
          GoRoute(
            path: AppRoutes.registry,
            pageBuilder: (context, state) {
              final category = AppRoutes.parseCategory(
                state.uri.queryParameters[AppRoutes.categoryQuery],
              );
              return AppTransitionPage(
                state: state,
                child: BlocProvider(
                  create: (_) => sl<RegistryBloc>(param1: category)..add(const RegistryRequested()),
                  child: const RegistryPage(),
                ),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.horseNew,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => sl<HorseFormBloc>()..add(const HorseFormStarted()),
                child: const HorseFormPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.horsePattern,
            pageBuilder: (context, state) {
              final id = _horseId(state);
              return AppTransitionPage(
                state: state,
                child: MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) =>
                          sl<HorseDetailsBloc>(param1: id)..add(const HorseDetailsRequested()),
                    ),
                    BlocProvider(
                      create: (_) =>
                          sl<PlacementsBloc>(param1: id)..add(const PlacementsRequested()),
                    ),
                    BlocProvider(
                      create: (_) => sl<RecordsBloc>(param1: id)..add(const RecordsRequested()),
                    ),
                    BlocProvider(create: (_) => sl<StallionHistoryBloc>(param1: id)),
                  ],
                  child: const HorseDetailsPage(),
                ),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.horseEditPattern,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) =>
                    sl<HorseFormBloc>(param1: _horseId(state))..add(const HorseFormStarted()),
                child: const HorseFormPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.rules,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => sl<RulesBloc>()..add(const RulesRequested()),
                child: const RulesPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.movements,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => sl<MovementsBloc>()
                  ..add(
                    MovementsRequested(
                      from: MovementPeriods.springFrom,
                      to: MovementPeriods.springTo,
                    ),
                  ),
                child: const MovementsPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.pairCheck,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => sl<PairCheckBloc>()..add(const PairCheckStarted()),
                child: const PairCheckPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.requests,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => sl<StaffRequestsBloc>()..add(const StaffRequestsStarted()),
                child: const RequestsPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.myRequests,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (context) =>
                    sl<MyRequestsBloc>()
                      ..add(MyRequestsStarted(context.read<SessionBloc>().state.user!.id)),
                child: const MyRequestsPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.integrations,
            pageBuilder: (context, state) => AppTransitionPage(
              state: state,
              child: BlocProvider(
                create: (_) => sl<IntegrationsBloc>()..add(const IntegrationsRequested()),
                child: const IntegrationsPage(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.client,
            pageBuilder: (context, state) =>
                AppTransitionPage(state: state, child: const ClientHomePage()),
          ),
        ],
      ),
    ],
  );
}

int _horseId(GoRouterState state) =>
    int.tryParse(state.pathParameters[AppRoutes.horseIdParam] ?? '') ?? 0;

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
