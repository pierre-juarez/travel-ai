import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Travel Planner'),
      actions: <Widget>[
        IconButton(icon: const Icon(Icons.brightness_6), onPressed: () {}),
        IconButton(icon: const Icon(Icons.logout), onPressed: () {}),
      ],
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: InkWell(
                onTap: () {
                  context.push('/select-destination');
                },
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: <Widget>[
                      Icon(Icons.add_location_alt, size: 48, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 12),
                      Text('Planificar Nuevo Viaje', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text('Crea un plan de viaje con IA', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: InkWell(
                onTap: () {
                  context.push('/travel-history');
                },
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: <Widget>[
                      Icon(Icons.history, size: 48, color: Theme.of(context).colorScheme.secondary),
                      const SizedBox(height: 12),
                      Text('Mis Viajes', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text('Ver y gestionar tus viajes', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
