import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/cart_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/main_shell.dart';
import '../screens/not_found_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Навигация GoRouter.
///
/// Deep link: narxoz://store/product/3
///   Android/iOS передают во Flutter путь "/product/3"
///   (схема "narxoz" и хост "store" настраиваются в AndroidManifest / Info.plist).
///   На случай, если хост попадёт в путь, "/store/product/3" перенаправляется.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  redirect: (BuildContext context, GoRouterState state) {
    final path = state.uri.path;
    if (path.startsWith('/store/')) {
      return path.substring('/store'.length);
    }
    return null;
  },
  errorBuilder: (BuildContext context, GoRouterState state) =>
      NotFoundScreen(location: state.uri.toString()),
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (BuildContext context, GoRouterState state,
              StatefulNavigationShell navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: <StatefulShellBranch>[
        StatefulShellBranch(routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) => const HomeScreen(),
          ),
        ]),
        StatefulShellBranch(routes: <RouteBase>[
          GoRoute(
            path: '/favorites',
            builder: (BuildContext context, GoRouterState state) =>
                const FavoritesScreen(),
          ),
        ]),
        StatefulShellBranch(routes: <RouteBase>[
          GoRoute(
            path: '/cart',
            builder: (BuildContext context, GoRouterState state) => const CartScreen(),
          ),
        ]),
        StatefulShellBranch(routes: <RouteBase>[
          GoRoute(
            path: '/profile',
            builder: (BuildContext context, GoRouterState state) =>
                const ProfileScreen(),
          ),
        ]),
      ],
    ),
    // Экран курса поверх нижней навигации (корневой навигатор).
    GoRoute(
      path: '/product/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
        final extra = state.extra;
        final heroTag = extra is String ? extra : 'link-$id';
        return ProductDetailScreen(productId: id, heroTag: heroTag);
      },
    ),
  ],
);
