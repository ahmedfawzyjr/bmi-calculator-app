import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/history_screen.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/input_page.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/result_page.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/settings_screen.dart';
import 'package:bmi_calculator/features/splash/presentation/screens/splash_screen.dart';

/// Fades, scales and slides a page in from the reading-end side.
CustomTransitionPage<void> _page(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppAnimations.normal,
      reverseTransitionDuration: AppAnimations.fast,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppAnimations.defaultCurve,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.15, 0),
              end: Offset.zero,
            ).animate(curved),
            textDirection: Directionality.of(context),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );

GoRouter createRouter({String initialLocation = '/splash'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) => _page(state, const SplashScreen()),
    ),
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => _page(state, const InputPage()),
    ),
    GoRoute(
      path: '/result',
      // A reloaded browser tab has no result to show.
      redirect: (context, state) => state.extra is ResultArguments ? null : '/',
      pageBuilder: (context, state) =>
          _page(state, ResultPage(arguments: state.extra! as ResultArguments)),
    ),
    GoRoute(
      path: '/history',
      pageBuilder: (context, state) => _page(state, const HistoryScreen()),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) => _page(state, const SettingsScreen()),
    ),
  ],
);
