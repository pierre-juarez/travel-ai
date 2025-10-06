import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.flight_takeoff, size: 100, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 24),
            Text('Travel Planner', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text(
              'Planifica tus viajes con la ayuda de IA',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.push('/signin'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
                child: const Text('Iniciar Sesión'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => context.push('/signup'),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
                child: const Text('Crear Cuenta'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
