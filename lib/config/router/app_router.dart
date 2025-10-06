import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_ai/features/ai_suggestions/presentation/screens/ai_plans_screen.dart';
import 'package:travel_ai/features/ai_suggestions/presentation/screens/plan_detail_screen.dart';
import 'package:travel_ai/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:travel_ai/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:travel_ai/features/auth/presentation/screens/welcome_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/expense_tracking_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/home_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/travel_detail_view_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/travel_history_screen.dart';
import 'package:travel_ai/features/travel_planning/presentation/screens/select_destination_screen.dart';
import 'package:travel_ai/features/travel_planning/presentation/screens/travel_detail_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/welcome',
  routes: <RouteBase>[
    GoRoute(path: '/welcome', builder: (BuildContext context, GoRouterState state) => const WelcomeScreen()),
    GoRoute(path: '/signin', builder: (BuildContext context, GoRouterState state) => const SignInScreen()),
    GoRoute(path: '/signup', builder: (BuildContext context, GoRouterState state) => const SignUpScreen()),
    GoRoute(path: '/home', builder: (BuildContext context, GoRouterState state) => const HomeScreen()),
    GoRoute(
      path: '/ai-plans',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> params = state.extra as Map<String, dynamic>;
        return AiPlansScreen(
          destination: params['destination'],
          numberOfPeople: params['numberOfPeople'],
          numberOfDays: params['numberOfDays'],
          estimatedDate: params['estimatedDate'],
          budget: params['budget'],
        );
      },
    ),
    GoRoute(
      path: '/plan-detail',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> params = state.extra as Map<String, dynamic>;
        return PlanDetailScreen(
          plan: params['plan'],
          destination: params['destination'],
          numberOfPeople: params['numberOfPeople'],
          numberOfDays: params['numberOfDays'],
          estimatedDate: params['estimatedDate'],
          budget: params['budget'],
          totalPrice: params['totalPrice'],
        );
      },
    ),
    GoRoute(
      path: '/expense-tracking',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> params = state.extra as Map<String, dynamic>;
        return const ExpenseTrackingScreen();
      },
    ),
    GoRoute(path: '/travel-history', builder: (BuildContext context, GoRouterState state) => const TravelHistoryScreen()),
    GoRoute(
      path: '/travel-detail-view',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> params = state.extra as Map<String, dynamic>;
        return const TravelDetailViewScreen();
      },
    ),
    GoRoute(
      path: '/travel-details',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> params = state.extra as Map<String, dynamic>;
        return TravelDetailsScreen(destination: params['destination']);
      },
    ),
    GoRoute(path: '/select-destination', builder: (BuildContext context, GoRouterState state) => const SelectDestinationScreen()),
  ],
);
