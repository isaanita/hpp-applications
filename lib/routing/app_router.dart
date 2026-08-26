import 'package:go_router/go_router.dart';

import '../features/ingredients/ingredients_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/ingredients',
  routes: [
    GoRoute(
      path: '/ingredients',
      builder: (context, state) => const IngredientsScreen(),
    ),
  ],
);

