import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlanDetailScreen extends ConsumerStatefulWidget {
  const PlanDetailScreen({
    required this.plan,
    required this.destination,
    required this.numberOfPeople,
    required this.numberOfDays,
    required this.estimatedDate,
    required this.budget,
    required this.totalPrice,
    super.key,
  });
  final Map<String, dynamic> plan;
  final String destination;
  final int numberOfPeople;
  final int numberOfDays;
  final DateTime estimatedDate;
  final double budget;
  final double totalPrice;

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> {
  final bool _isConfirming = false;

  Future<void> _confirmPlan() async {}

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.plan['planName'])),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text('Resumen', style: Theme.of(context).textTheme.titleLarge),
                        Chip(
                          label: Text(
                            'S/ ${widget.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(widget.plan['description']),
                    const Divider(height: 24),
                    _buildInfoRow(Icons.location_on, 'Destino', widget.destination),
                    _buildInfoRow(Icons.people, 'Personas', '${widget.numberOfPeople}'),
                    _buildInfoRow(Icons.calendar_today, 'Días', '${widget.numberOfDays}'),
                    _buildInfoRow(
                      Icons.event,
                      'Fecha',
                      '${widget.estimatedDate.day}/${widget.estimatedDate.month}/${widget.estimatedDate.year}',
                    ),
                    _buildInfoRow(Icons.account_balance_wallet, 'Presupuesto', 'S/ ${widget.budget.toStringAsFixed(2)}'),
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
                    ...(widget.plan['activities'] as List).map(
                      (activity) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Icon(Icons.check_circle, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(activity['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text(activity['description'], style: Theme.of(context).textTheme.bodySmall),
                                  Text(
                                    'S/ ${activity['pricePerPerson']} por persona',
                                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
                              Text(widget.plan['accommodation']['type'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text(
                                'S/ ${widget.plan['accommodation']['pricePerNightPerPerson']} por noche por persona',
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
                    ...(widget.plan['meals'] as List).map(
                      (meal) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(Icons.restaurant, size: 20),
                                const SizedBox(width: 12),
                                Text(meal['name']),
                              ],
                            ),
                            Text(
                              'S/ ${meal['pricePerPerson']}',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isConfirming ? null : _confirmPlan,
              icon: _isConfirming
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: Text(_isConfirming ? 'Guardando...' : 'Confirmar Plan'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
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
