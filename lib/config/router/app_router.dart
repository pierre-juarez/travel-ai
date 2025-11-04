import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_ai/features/ai_suggestions/presentation/screens/ai_plans_screen.dart';
import 'package:travel_ai/features/ai_suggestions/presentation/screens/plan_detail_screen.dart';
import 'package:travel_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:travel_ai/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:travel_ai/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:travel_ai/features/auth/presentation/screens/welcome_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/expense_tracking_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/home_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/travel_detail_view_screen.dart';
import 'package:travel_ai/features/travel_management/presentation/screens/travel_history_screen.dart';
import 'package:travel_ai/features/travel_planning/presentation/screens/select_destination_screen.dart';
import 'package:travel_ai/features/travel_planning/presentation/screens/travel_detail_screen.dart';
import 'package:travel_ai/features/trips/presentation/screens/my_trips_screen.dart';
import 'package:travel_ai/features/trips/presentation/screens/trip_detail_screen.dart';

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final AuthState authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/welcome',
    redirect: (BuildContext context, GoRouterState state) {
      final bool isGoingToAuth = state.matchedLocation == '/welcome' ||
          state.matchedLocation == '/signin' ||
          state.matchedLocation == '/signup';

      // Si está autenticado y va a pantallas de auth, redirigir a home
      if (authState.status == AuthStatus.authenticated && isGoingToAuth) {
        return '/home';
      }

      // Si no está autenticado y no va a pantallas de auth, redirigir a welcome
      if (authState.status == AuthStatus.unauthenticated && !isGoingToAuth) {
        return '/welcome';
      }

      // En cualquier otro caso, dejar pasar
      return null;
    },
    routes: <RouteBase>[
    GoRoute(path: '/welcome', name: 'welcome', builder: (BuildContext context, GoRouterState state) => const WelcomeScreen()),
    GoRoute(path: '/signin', name: 'signin', builder: (BuildContext context, GoRouterState state) => const SignInScreen()),
    GoRoute(path: '/signup', name: 'signup', builder: (BuildContext context, GoRouterState state) => const SignUpScreen()),
    GoRoute(path: '/home', name: 'home', builder: (BuildContext context, GoRouterState state) => const HomeScreen()),
    GoRoute(
      path: '/ai-plans',
      name: 'ai-plans',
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
      name: 'plan-detail',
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
    GoRoute(
      path: '/travel-history',
      name: 'travel-history',
      builder: (BuildContext context, GoRouterState state) => const TravelHistoryScreen(),
    ),
    GoRoute(
      path: '/travel-detail-view',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> params = state.extra as Map<String, dynamic>;
        return const TravelDetailViewScreen();
      },
    ),
    GoRoute(
      path: '/travel-details',
      name: 'travel-details',
      builder: (BuildContext context, GoRouterState state) {
        final String destination = state.extra as String;
        return TravelDetailsScreen(destination: destination);
      },
    ),
    GoRoute(
      path: '/select-destination',
      name: 'select-destination',
      builder: (BuildContext context, GoRouterState state) => const SelectDestinationScreen(),
    ),
    GoRoute(path: '/my-trips', name: 'my-trips', builder: (BuildContext context, GoRouterState state) => const MyTripsScreen()),
    GoRoute(
      path: '/trips/:tripId',
      name: 'trip-detail',
      builder: (BuildContext context, GoRouterState state) {
        final String tripId = state.pathParameters['tripId']!;
        return TripDetailScreen(tripId: tripId);
      },
    ),
  ],
  );
});
