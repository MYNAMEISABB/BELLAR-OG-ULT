import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/screens/login_screen.dart';
import 'package:bento_board/screens/complete_profile_screen.dart';
import 'package:bento_board/screens/explore_screen.dart';
import 'package:bento_board/screens/fields_screen.dart';
import 'package:bento_board/screens/nearby_screen.dart';
import 'package:bento_board/screens/profile_screen.dart';
import 'package:bento_board/screens/game_details_screen.dart';
import 'package:bento_board/screens/main_shell.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      // Splash removed from the start flow
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => const NoTransitionPage(child: LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.completeProfile,
        name: 'complete-profile',
        pageBuilder: (context, state) => const NoTransitionPage(child: CompleteProfileScreen()),
      ),
      ShellRoute(
        builder: (context, state, child) {
          int index = 0;
          if (state.matchedLocation.startsWith('/explore')) {
            index = 0;
          } else if (state.matchedLocation.startsWith('/fields')) {
            index = 1;
          } else if (state.matchedLocation.startsWith('/nearby')) {
            index = 2;
          } else if (state.matchedLocation.startsWith('/profile')) {
            index = 3;
          }
          return MainShell(currentIndex: index, child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.explore,
            name: 'explore',
            pageBuilder: (context, state) => const NoTransitionPage(child: ExploreScreen()),
          ),
          GoRoute(
            path: AppRoutes.fields,
            name: 'fields',
            pageBuilder: (context, state) => const NoTransitionPage(child: FieldsScreen()),
          ),
          GoRoute(
            path: AppRoutes.nearby,
            name: 'nearby',
            pageBuilder: (context, state) => const NoTransitionPage(child: NearbyScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            pageBuilder: (context, state) => const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.game}/:id',
        name: 'game',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomTransitionPage(
            child: GameDetailsScreen(gameId: id),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              const begin = Offset(1.0, 0.0);
              const end = Offset.zero;
              const curve = Curves.easeInOut;
              final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
              final offsetAnimation = animation.drive(tween);
              return SlideTransition(position: offsetAnimation, child: child);
            },
          );
        },
      ),
    ],
  );
}

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String completeProfile = '/complete-profile';
  static const String shell = '/shell';
  static const String explore = '/explore';
  static const String fields = '/fields';
  static const String nearby = '/nearby';
  static const String profile = '/profile';
  static const String game = '/game';
}
