import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';
import 'package:travel_ai/features/trips/presentation/providers/trips_provider.dart';
import 'package:travel_ai/utils/currency_formatter.dart';
import 'package:travel_ai/utils/date_formatter.dart';

class MyTripsScreen extends ConsumerStatefulWidget {
  const MyTripsScreen({super.key});

  @override
  ConsumerState<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends ConsumerState<MyTripsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Trip>> tripsAsync = ref.watch(userTripsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Viajes'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const <Widget>[
            Tab(icon: Icon(Icons.all_inbox), text: 'Todos'),
            Tab(icon: Icon(Icons.calendar_today), text: 'Planificados'),
            Tab(icon: Icon(Icons.flight_takeoff), text: 'En Progreso'),
            Tab(icon: Icon(Icons.check_circle), text: 'Completados'),
          ],
        ),
      ),
      body: tripsAsync.when(
        data: (List<Trip> trips) {
          if (trips.isEmpty) {
            return _buildEmptyState();
          }

          return TabBarView(
            controller: _tabController,
            children: <Widget>[
              _buildTripsList(trips),
              _buildTripsList(trips.where((Trip t) => t.status == TripStatus.planned).toList()),
              _buildTripsList(trips.where((Trip t) => t.status == TripStatus.inProgress).toList()),
              _buildTripsList(trips.where((Trip t) => t.status == TripStatus.completed).toList()),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error al cargar viajes: $error'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => ref.invalidate(userTripsStreamProvider), child: const Text('Reintentar')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(Icons.luggage_outlined, size: 120, color: Colors.grey[400]),
        const SizedBox(height: 24),
        Text('No tienes viajes confirmados', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.grey[600])),
        const SizedBox(height: 12),
        Text(
          'Confirma un plan para empezar a planificar tu viaje',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: () => context.go('/home'),
          icon: const Icon(Icons.add),
          label: const Text('Crear un viaje'),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)),
        ),
      ],
    ),
  );

  Widget _buildTripsList(List<Trip> trips) {
    if (trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No hay viajes en esta categoría', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trips.length,
      itemBuilder: (BuildContext context, int index) {
        final Trip trip = trips[index];
        return TripCard(trip: trip);
      },
    );
  }
}

class TripCard extends ConsumerWidget {
  const TripCard({required this.trip, super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Color statusColor = _getStatusColor(trip.status);
    final IconData statusIcon = _getStatusIcon(trip.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/trips/${trip.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Header con gradiente
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: LinearGradient(colors: <Color>[statusColor, statusColor.withOpacity(0.7)])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          trip.destination,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(statusIcon, size: 16, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              trip.status.displayName,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(trip.plan.planName, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9))),
                ],
              ),
            ),

            // Contenido
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: <Widget>[
                  // Información del viaje
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _buildInfoItem(
                          context,
                          Icons.calendar_today,
                          'Fecha',
                          DateFormatter.formatShortEs(trip.estimatedDate),
                        ),
                      ),
                      Expanded(child: _buildInfoItem(context, Icons.people, 'Personas', '${trip.numberOfPeople}')),
                      Expanded(child: _buildInfoItem(context, Icons.nights_stay, 'Días', '${trip.numberOfDays}')),
                    ],
                  ),

                  const Divider(height: 24),

                  // Presupuesto
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Presupuesto Original', style: Theme.of(context).textTheme.bodySmall),
                          Text(
                            CurrencyFormatter.formatSoles(trip.originalBudget),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text('Costo Estimado', style: Theme.of(context).textTheme.bodySmall),
                          Text(
                            CurrencyFormatter.formatSoles(trip.totalEstimatedCost),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: trip.totalEstimatedCost > trip.originalBudget ? Colors.orange : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Botón de ver detalles
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/trips/${trip.id}'),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Ver Detalles'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, String value) => Column(
    children: <Widget>[
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 4),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
    ],
  );

  Color _getStatusColor(TripStatus status) {
    switch (status) {
      case TripStatus.planned:
        return Colors.blue;
      case TripStatus.inProgress:
        return Colors.orange;
      case TripStatus.completed:
        return Colors.green;
      case TripStatus.cancelled:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(TripStatus status) {
    switch (status) {
      case TripStatus.planned:
        return Icons.calendar_today;
      case TripStatus.inProgress:
        return Icons.flight_takeoff;
      case TripStatus.completed:
        return Icons.check_circle;
      case TripStatus.cancelled:
        return Icons.cancel;
    }
  }
}
