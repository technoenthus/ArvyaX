import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/ambience/screens/ambience_detail_screen.dart';
import '../../features/ambience/screens/home_screen.dart';
import '../../features/journal/screens/history_screen.dart';
import '../../features/journal/screens/journal_detail_screen.dart';
import '../../features/journal/screens/reflection_screen.dart';
import '../../features/player/screens/session_player_screen.dart';
import '../../features/player/widgets/mini_player.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => _MainScaffold(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/ambience/:id',
          builder: (context, state) => AmbienceDetailScreen(
            ambienceId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const HistoryScreen(),
          routes: [
            GoRoute(
              path: ':entryId',
              builder: (context, state) => JournalDetailScreen(
                entryId: state.pathParameters['entryId']!,
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/player',
      builder: (context, state) => const SessionPlayerScreen(),
    ),
    GoRoute(
      path: '/reflection',
      builder: (context, state) => const ReflectionScreen(),
    ),
  ],
);

class _MainScaffold extends StatelessWidget {
  final Widget child;
  const _MainScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(child: child),
          const MiniPlayer(),
        ],
      ),
    );
  }
}
