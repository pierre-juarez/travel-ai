import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AiPlansScreen extends ConsumerStatefulWidget {
  const AiPlansScreen({
    required this.destination,
    required this.numberOfPeople,
    required this.numberOfDays,
    required this.estimatedDate,
    required this.budget,
    super.key,
  });
  final String destination;
  final int numberOfPeople;
  final int numberOfDays;
  final DateTime estimatedDate;
  final double budget;

  @override
  ConsumerState<AiPlansScreen> createState() => _AiPlansScreenState();
}

class _AiPlansScreenState extends ConsumerState<AiPlansScreen> {
  List<Map<String, dynamic>>? _plans;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    try {
      _plans = <Map<String, dynamic>>[
        <String, dynamic>{
          'planName': 'Plan Económico - ${widget.destination}',
          'description': 'Viaje enfocado en experiencias auténticas con presupuesto ajustado',
          'activities': <Map<String, Object>>[
            <String, Object>{'name': 'City Tour', 'description': 'Recorrido por principales atractivos', 'pricePerPerson': 30.0},
            <String, Object>{'name': 'Visita a Mercado Local', 'description': 'Experiencia gastronómica', 'pricePerPerson': 15.0},
            <String, Object>{'name': 'Caminata Guiada', 'description': 'Exploración de naturaleza', 'pricePerPerson': 25.0},
          ],
          'accommodation': <String, Object>{'type': 'Hostal', 'pricePerNightPerPerson': 40.0},
          'meals': <Map<String, Object>>[
            <String, Object>{'name': 'Desayuno', 'pricePerPerson': 10.0},
            <String, Object>{'name': 'Almuerzo', 'pricePerPerson': 20.0},
            <String, Object>{'name': 'Cena', 'pricePerPerson': 25.0},
          ],
        },
        // ... más planes
      ];
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  double _calculateTotalPrice(Map<String, dynamic> plan) {
    double total = 0;

    // Activities
    final List activities = plan['activities'] as List;
    for (var activity in activities) {
      total += (activity['pricePerPerson'] as num).toDouble() * widget.numberOfPeople;
    }

    // Accommodation
    final accommodation = plan['accommodation'];
    total += (accommodation['pricePerNightPerPerson'] as num).toDouble() * widget.numberOfDays * widget.numberOfPeople;

    // Meals
    final List meals = plan['meals'] as List;
    for (var meal in meals) {
      total += (meal['pricePerPerson'] as num).toDouble() * widget.numberOfDays * widget.numberOfPeople;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Generando Planes...')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('La IA está creando planes personalizados...'),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $_error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _loadPlans();
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Planes Sugeridos')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: _plans!.length,
          itemBuilder: (BuildContext context, int index) {
            final Map<String, dynamic> plan = _plans![index];
            final double totalPrice = _calculateTotalPrice(plan);

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: InkWell(
                onTap: () {
                  final Map<String, dynamic> params = <String, dynamic>{
                    'destination': widget.destination,
                    'numberOfPeople': widget.numberOfPeople,
                    'numberOfDays': widget.numberOfDays,
                    'estimatedDate': widget.estimatedDate,
                    'budget': widget.budget,
                    'totalPrice': totalPrice,
                  };
                  context.push('/plan-detail', extra: params);
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(child: Text(plan['planName'], style: Theme.of(context).textTheme.titleLarge)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'S/ ${totalPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(plan['description'], style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Icon(Icons.local_activity, size: 16, color: Theme.of(context).colorScheme.secondary),
                          const SizedBox(width: 8),
                          Text(
                            '${(plan['activities'] as List).length} actividades',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: 16),
                          Icon(Icons.hotel, size: 16, color: Theme.of(context).colorScheme.secondary),
                          const SizedBox(width: 8),
                          Text(plan['accommodation']['type'], style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            final Map<String, dynamic> params = <String, dynamic>{
                              'destination': widget.destination,
                              'numberOfPeople': widget.numberOfPeople,
                              'numberOfDays': widget.numberOfDays,
                              'estimatedDate': widget.estimatedDate,
                              'budget': widget.budget,
                              'totalPrice': totalPrice,
                            };
                            context.push('/plan-detail', extra: params);
                          },
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Ver Detalles'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
