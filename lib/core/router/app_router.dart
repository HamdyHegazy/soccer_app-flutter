import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:final_whistle_app/cubits/match_details_cubit.dart';
import 'package:final_whistle_app/cubits/settings_cubit.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/screens/fixtures_screen.dart';
import 'package:final_whistle_app/screens/match_details_screen.dart';
import 'package:final_whistle_app/screens/onboarding_screen.dart';
import 'package:final_whistle_app/screens/shell_screen.dart';
import 'package:final_whistle_app/screens/standings_screen.dart';

abstract class AppRoutes {
  static const onboarding = '/onboarding';
  static const fixtures = '/fixtures';
  static const standings = '/standings';
  static const match = '/match/:id';
}

/// Route table of the app.
///
/// Route guard: until the onboarding form is completed every route redirects
/// to /onboarding, and afterwards /onboarding redirects to /fixtures.
GoRouter buildRouter(SettingsCubit settings) {
  return GoRouter(
    initialLocation: AppRoutes.fixtures,
    redirect: (context, state) {
      final bool onboarded = settings.state.onboarded;
      final bool atOnboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!onboarded && !atOnboarding) return AppRoutes.onboarding;
      if (onboarded && atOnboarding) return AppRoutes.fixtures;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScreen(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.fixtures,
              builder: (context, state) => const FixturesScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.standings,
              builder: (context, state) => const StandingsScreen(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: AppRoutes.match,
        // The match is passed from the list as `extra`. Without it (e.g. the
        // app was restarted on this page) go back to the fixtures.
        redirect: (context, state) =>
            state.extra is MatchModel ? null : AppRoutes.fixtures,
        builder: (context, state) {
          final match = state.extra! as MatchModel;
          return BlocProvider(
            create: (_) => MatchDetailsCubit(match),
            child: const MatchDetailsScreen(),
          );
        },
      ),
    ],
  );
}
