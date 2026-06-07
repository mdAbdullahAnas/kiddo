import 'package:go_router/go_router.dart';
import '../features/splash/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/math/math_level_selection_screen.dart';
import '../features/math/math_game_screen.dart';

import '../features/geometry/geometry_level_selection_screen.dart';
import '../features/geometry/geometry_game_screen.dart';

import '../features/matching/matching_level_selection_screen.dart';
import '../features/matching/matching_game_screen.dart';

import '../features/guessing/guessing_level_selection_screen.dart';
import '../features/guessing/guessing_game_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/math-levels',
      builder: (context, state) => const MathLevelSelectionScreen(),
    ),
    GoRoute(
      path: '/math-game/:level',
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return MathGameScreen(level: level);
      },
    ),
    GoRoute(
      path: '/geometry-levels',
      builder: (context, state) => const GeometryLevelSelectionScreen(),
    ),
    GoRoute(
      path: '/geometry-game/:level',
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return GeometryGameScreen(level: level);
      },
    ),
    GoRoute(
      path: '/matching-levels',
      builder: (context, state) => const MatchingLevelSelectionScreen(),
    ),
    GoRoute(
      path: '/matching-game/:level',
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return MatchingGameScreen(level: level);
      },
    ),
    GoRoute(
      path: '/guessing-levels',
      builder: (context, state) => const GuessingLevelSelectionScreen(),
    ),
    GoRoute(
      path: '/guessing-game/:level',
      builder: (context, state) {
        final level = int.parse(state.pathParameters['level']!);
        return GuessingGameScreen(level: level);
      },
    ),
  ],
);
