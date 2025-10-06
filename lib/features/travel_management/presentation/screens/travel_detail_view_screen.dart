import 'package:flutter/material.dart';

class TravelDetailViewScreen extends StatelessWidget {
  const TravelDetailViewScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('plan.planName')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Información del Viaje', style: Theme.of(context).textTheme.titleLarge),
                    const Divider(height: 24),
                    _buildInfoRow(Icons.location_on, 'Destino', 'plan.destination'),
                    _buildInfoRow(Icons.people, 'Personas', 'plan.numberOfPeople'),
                    _buildInfoRow(Icons.calendar_today, 'Días', 'plan.numberOfDays'),
                    _buildInfoRow(
                      Icons.event,
                      'Fecha',
                      '${'plan.estimatedDate.day'}/${'plan.estimatedDate.month'}/${'plan.estimatedDate.year'}',
                    ),
                    _buildInfoRow(Icons.account_balance_wallet, 'Presupuesto', 'S/ ${'plan.budget.toStringAsFixed(2)'}'),
                    _buildInfoRow(Icons.price_check, 'Total Estimado', 'S/ ${'plan.totalEstimatedPrice.toStringAsFixed(2)'}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Actividades', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Alojamiento', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        const Icon(Icons.hotel),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Text('plan.accommodation.type', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text(
                                'S/ ${'plan.accommodation.pricePerNightPerPerson.toStringAsFixed(2)'} por noche por persona',
                                style: TextStyle(color: Theme.of(context).colorScheme.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Comidas', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildInfoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: <Widget>[
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Text('$label: '),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}
