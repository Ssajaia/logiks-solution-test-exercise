import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/list_screen.dart';
import '../screens/detail_screen.dart';
import '../screens/form_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const ListScreen(),
    ),
    GoRoute(
      path: '/detail/:id',
      builder: (_, state) => DetailScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/form',
      builder: (_, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return FormScreen(existing: extra?['object']);
      },
    ),
  ],
);
