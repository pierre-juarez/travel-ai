import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import 'package:travel_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:travel_ai/config/theme/theme_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtener el usuario actual
    final AsyncValue<String?> currentUserAsync = ref.watch(currentUserProvider);
    final ThemeMode currentTheme = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Planner'),
        actions: <Widget>[
          FadeIn(
            child: IconButton(
              icon: Icon(
                currentTheme == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              ),
              onPressed: () async {
                await ref.read(themeProvider.notifier).toggleTheme();
              },
              tooltip: currentTheme == ThemeMode.dark ? 'Modo claro' : 'Modo oscuro',
            ),
          ),
          FadeIn(
            delay: const Duration(milliseconds: 100),
            child: IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final bool? shouldLogout = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext context) => AlertDialog(
                    title: const Text('Cerrar sesión'),
                    content: const Text('¿Estás seguro que deseas cerrar sesión?'),
                    actions: <Widget>[
                      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
                      FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Cerrar sesión')),
                    ],
                  ),
                );

                if (shouldLogout == true && context.mounted) {
                  await ref.read(authProvider.notifier).signOut();
                  if (context.mounted) {
                    context.goNamed('welcome');
                  }
                }
              },
              tooltip: 'Cerrar sesión',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Mensaje de bienvenida
              FadeInDown(
                duration: const Duration(milliseconds: 500),
                child: currentUserAsync.when(
                  data: (String? userId) => Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(Icons.waving_hand, color: Theme.of(context).colorScheme.onPrimaryContainer),
                              const SizedBox(width: 8),
                              Text(
                                '¡Bienvenido!',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Planifica tu próxima aventura con la ayuda de IA',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 24),

              // Planificar Nuevo Viaje
              FadeInUp(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 100),
                child: Card(
                  elevation: 2,
                  child: InkWell(
                    onTap: () => context.pushNamed('select-destination'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: <Color>[
                            Theme.of(context).colorScheme.primaryContainer,
                            Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.add_location_alt, size: 48, color: Theme.of(context).colorScheme.primary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Planificar Nuevo Viaje',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Crea un plan de viaje personalizado con IA',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Chip(
                            avatar: const Icon(Icons.auto_awesome, size: 18),
                            label: const Text('Powered by AI'),
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Mis Viajes
              FadeInUp(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 200),
                child: Card(
                  elevation: 2,
                  child: InkWell(
                    onTap: () => context.pushNamed('my-trips'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(24.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: <Color>[
                            Theme.of(context).colorScheme.secondaryContainer,
                            Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.luggage, size: 48, color: Theme.of(context).colorScheme.secondary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Mis Viajes',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ver y gestionar tus viajes confirmados',
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Features adicionales
              FadeInUp(
                duration: const Duration(milliseconds: 600),
                delay: const Duration(milliseconds: 300),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Card(
                        child: InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(const SnackBar(content: Text('Función próximamente'), duration: Duration(seconds: 1)));
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: <Widget>[
                                Icon(Icons.explore, size: 32, color: Theme.of(context).colorScheme.tertiary),
                                const SizedBox(height: 8),
                                Text('Explorar', style: Theme.of(context).textTheme.titleSmall),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(const SnackBar(content: Text('Función próximamente'), duration: Duration(seconds: 1)));
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: <Widget>[
                                Icon(Icons.favorite, size: 32, color: Theme.of(context).colorScheme.error),
                                const SizedBox(height: 8),
                                Text('Favoritos', style: Theme.of(context).textTheme.titleSmall),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
