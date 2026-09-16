import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/info/info_page_screen.dart';
import '../features/info/info_screen.dart';
import '../features/map/map_screen.dart';
import '../features/news/news_detail_screen.dart';
import '../features/news/news_screen.dart';
import '../features/program/program_item_detail_screen.dart';
import '../features/program/program_screen.dart';
import 'scaffold_with_nav.dart';

/// Spodní lišta: Domů · Program · Plánek · Aktuality · Info.
/// Každá záložka má vlastní navigační zásobník (StatefulShellRoute).
final router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => ScaffoldWithNav(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/program',
            builder: (context, state) => const ProgramScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => ProgramItemDetailScreen(id: int.parse(state.pathParameters['id']!)),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/planek', builder: (context, state) => const MapScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/aktuality',
            builder: (context, state) => const NewsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => NewsDetailScreen(id: int.parse(state.pathParameters['id']!)),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/info',
            builder: (context, state) => const InfoScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => InfoPageScreen(id: int.parse(state.pathParameters['id']!)),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);

/// Detail položky programu se otevírá v záložce Program, ať odkud se na něj klikne.
void openProgramItem(BuildContext context, int id) => context.go('/program/$id');

void openNewsItem(BuildContext context, int id) => context.go('/aktuality/$id');
