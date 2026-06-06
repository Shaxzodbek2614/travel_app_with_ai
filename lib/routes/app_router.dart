import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:loyiha/providers/auth_provider.dart';
import 'package:loyiha/data/services/supabase_service.dart';

// Auth screens
import 'package:loyiha/features/auth/login_screen.dart';
import 'package:loyiha/features/auth/register_screen.dart';
import 'package:loyiha/features/auth/forgot_password_screen.dart';

// Main tab screens
import 'package:loyiha/features/home/home_screen.dart';
import 'package:loyiha/features/destination/search_screen.dart';
import 'package:loyiha/features/favorites/favorites_screen.dart';
import 'package:loyiha/features/profile/profile_screen.dart';

// Detail / feature screens
import 'package:loyiha/features/destination/destination_detail_screen.dart';
import 'package:loyiha/features/destination/booking_screen.dart';

// Navigator keys for the shell route branches.
final _rootNavigatorKey = GlobalKey<NavigatorState>();
/// Provides a configured [GoRouter] instance to the widget tree.
///
/// The router watches [authStateProvider] so it re-evaluates its
/// redirect logic whenever the user's authentication status changes.
final routerProvider = Provider<GoRouter>((ref) {
  // Watching the auth state causes the router to refresh on auth changes.
  ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    debugLogDiagnostics: false,

    /// Redirect logic that guards protected routes and prevents
    /// authenticated users from seeing auth screens.
    redirect: (BuildContext context, GoRouterState state) {
      final isAuthenticated = SupabaseService.currentUser != null;
      final currentPath = state.uri.path;

      // Routes that don't require authentication.
      const authRoutes = ['/login', '/register', '/forgot-password'];
      final isAuthRoute = authRoutes.contains(currentPath);

      // If the user is not authenticated and trying to access a
      // protected route, redirect to login.
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // If the user is authenticated but on an auth page, redirect
      // them to the home screen.
      if (isAuthenticated && isAuthRoute) {
        return '/home';
      }

      // No redirect needed.
      return null;
    },

    routes: [
      // ── Auth routes ──────────────────────────────────────────────
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _fadeTransitionPage(
          key: state.pageKey,
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => _fadeTransitionPage(
          key: state.pageKey,
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        pageBuilder: (context, state) => _fadeTransitionPage(
          key: state.pageKey,
          child: const ForgotPasswordScreen(),
        ),
      ),

      // ── Main app shell with bottom navigation ────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) => _fadeTransitionPage(
                  key: state.pageKey,
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),

          // Branch 1: Search
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                pageBuilder: (context, state) => _fadeTransitionPage(
                  key: state.pageKey,
                  child: const SearchScreen(),
                ),
              ),
            ],
          ),

          // Branch 2: Favorites
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                pageBuilder: (context, state) => _fadeTransitionPage(
                  key: state.pageKey,
                  child: const FavoritesScreen(),
                ),
              ),
            ],
          ),

          // Branch 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) => _fadeTransitionPage(
                  key: state.pageKey,
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      // ── Detail routes (pushed above the shell) ───────────────────
      GoRoute(
        path: '/destination/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return _fadeTransitionPage(
            key: state.pageKey,
            child: DestinationDetailScreen(destinationId: id),
          );
        },
      ),
      GoRoute(
        path: '/booking/:id',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return _fadeTransitionPage(
            key: state.pageKey,
            child: BookingScreen(destinationId: id),
          );
        },
      ),
    ],
  );
});

/// Creates a [CustomTransitionPage] with a fade animation.
///
/// Used across all routes for a consistent, smooth transition feel.
CustomTransitionPage<void> _fadeTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}

/// A scaffold wrapper that displays a Material 3 [NavigationBar] at the
/// bottom and swaps the body content based on the active branch.
///
/// The [StatefulNavigationShell] preserves each branch's navigation stack
/// independently, so switching tabs doesn't lose scroll position or state.
class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) {
          // goBranch navigates to the branch's current location, or
          // resets to the initial location if the branch is already active.
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
