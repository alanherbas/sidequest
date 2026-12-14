import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../views/app_shell.dart';
import '../views/auth/auth_view.dart';
import '../views/explore/explore_view.dart';
import '../views/map/map_view.dart';
import '../views/profile/profile_view.dart';
import '../views/quests/create_quest_view.dart';
import '../views/quests/detail_view.dart';
import '../views/quests/quest_log_view.dart';
import '../views/quests/edit_quest_view.dart';
import '../views/quests/complete_quest_view.dart';
import '../views/quests/experience_view.dart';

GoRouter buildRouter(AuthViewModel auth) => GoRouter(
  initialLocation: '/explore',
  refreshListenable: auth,
  redirect: (context, state) {
    final path = state.uri.path;
    final isAuth = path == '/login' || path == '/register';
    if (auth.initializing) return path == '/loading' ? null : '/loading';
    if (!auth.signedIn) return isAuth ? null : '/login';
    if (isAuth || path == '/loading') return '/explore';
    return null;
  },
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('RUTA NO DISPONIBLE')),
    body: Center(
      child: TextButton(
        onPressed: () => context.go('/explore'),
        child: const Text('VOLVER AL TABLERO'),
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: '/complete/:id',
      builder: (_, state) =>
          CompleteQuestView(questId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/experience/:id',
      builder: (_, state) =>
          ExperienceView(questId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/edit/:id',
      builder: (_, state) =>
          EditQuestView(questId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/loading',
      builder: (_, state) =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
    ),
    GoRoute(path: '/login', builder: (_, state) => const AuthView()),
    GoRoute(
      path: '/register',
      builder: (_, state) => const AuthView(register: true),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/explore', builder: (_, state) => const ExploreView()),
        GoRoute(
          path: '/map',
          builder: (_, state) => MapView(
            key: ValueKey(state.uri.toString()),
            questId: state.uri.queryParameters['quest'],
          ),
        ),
        GoRoute(
          path: '/create',
          builder: (_, state) => const CreateQuestView(),
        ),
        GoRoute(path: '/log', builder: (_, state) => const QuestLogView()),
        GoRoute(path: '/profile', builder: (_, state) => const ProfileView()),
      ],
    ),
    GoRoute(
      path: '/quest/:id',
      builder: (_, state) => DetailView(
        key: ValueKey(state.pathParameters['id']),
        questId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/select-location',
      builder: (_, state) {
        final lat = double.tryParse(state.uri.queryParameters['lat'] ?? '');
        final lon = double.tryParse(state.uri.queryParameters['lon'] ?? '');
        return MapView(
          selectLocation: true,
          initialLocation: lat == null || lon == null ? null : LatLng(lat, lon),
        );
      },
    ),
  ],
);
