import 'package:go_router/go_router.dart';
import 'package:rik_and_morty/features/navigation/routes.dart';

import 'package:rik_and_morty/features/favorites/presentation/screens/favorites_screen.dart';
import '../characters/presentation/screens/characters_screen.dart';
import 'main_navigation.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: Routes.characters,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return MainNavigation(child: child);
      },
      routes: [
        GoRoute(
          path: Routes.characters,
          builder: (context, state) =>  CharactersScreen(),
        ),
        GoRoute(
          path: Routes.favorites,
          builder: (context, state) => const FavoritesScreen(),
        ),
      ],
    ),
  ],
);
