import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_ai/features/auth/presentation/screens/welcome_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/welcome',
  routes: <RouteBase>[GoRoute(path: '/welcome', builder: (BuildContext context, GoRouterState state) => const WelcomeScreen())],
);
