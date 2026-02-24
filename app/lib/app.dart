import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'providers/theme_provider.dart';
import 'ui/theme/app_colors.dart';
import 'ui/theme/app_theme.dart';
import 'ui/home/home_screen.dart';
import 'ui/saved/saved_screen.dart';
import 'ui/my/my_screen.dart';
import 'ui/detail/detail_screen.dart';
import 'ui/search/search_screen.dart';
import 'ui/notification/notification_screen.dart';
import 'ui/my/contact_screen.dart';
import 'ui/my/fav_brands_screen.dart';
import 'ui/auth/login_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, __, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/saved', builder: (_, __) => const SavedScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/my', builder: (_, __) => const MyScreen()),
        ]),
      ],
    ),
    GoRoute(
      path: '/detail/:id',
      parentNavigatorKey: _rootKey,
      builder: (_, state) => DetailScreen(eventId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/search',
      parentNavigatorKey: _rootKey,
      builder: (_, __) => const SearchScreen(),
    ),
    GoRoute(
      path: '/notifications',
      parentNavigatorKey: _rootKey,
      builder: (_, __) => const NotificationScreen(),
    ),
    GoRoute(
      path: '/contact',
      parentNavigatorKey: _rootKey,
      builder: (_, __) => const ContactScreen(),
    ),
    GoRoute(
      path: '/fav-brands',
      parentNavigatorKey: _rootKey,
      builder: (_, __) => const FavBrandsScreen(),
    ),
    GoRoute(
      path: '/login',
      parentNavigatorKey: _rootKey,
      builder: (_, __) => const LoginScreen(),
    ),
  ],
);

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'CollaboPop',
      theme: AppTheme.from(theme),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

class _Shell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const _Shell({required this.shell});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i),
        backgroundColor: c.background,
        indicatorColor: c.accent,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.bookmark), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'My'),
        ],
      ),
    );
  }
}
