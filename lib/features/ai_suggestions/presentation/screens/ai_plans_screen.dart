import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';
import 'package:travel_ai/utils/currency_formatter.dart';
import '../providers/ai_plans_provider.dart';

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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(aiPlansProvider.notifier)
          .generatePlans(
            destination: widget.destination,
            numberOfPeople: widget.numberOfPeople,
            numberOfDays: widget.numberOfDays,
            budget: widget.budget,
            startDate: widget.estimatedDate,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final AiPlansState state = ref.watch(aiPlansProvider);

    if (state.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Generando Planes...'), elevation: 0),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(strokeWidth: 3, color: Theme.of(context).colorScheme.primary),
                  ),
                  Icon(Icons.auto_awesome, size: 40, color: Theme.of(context).colorScheme.primary),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'La IA está creando planes personalizados...',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Para ${widget.destination}',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.error_outline, size: 80, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 24),
                Text(
                  'Error al generar planes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(state.error!, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(aiPlansProvider.notifier)
                        .generatePlans(
                          destination: widget.destination,
                          numberOfPeople: widget.numberOfPeople,
                          numberOfDays: widget.numberOfDays,
                          budget: widget.budget,
                          startDate: widget.estimatedDate,
                        );
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Planes Sugeridos'), elevation: 0),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Header con información del viaje
            FadeInDown(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.primary.withOpacity(0.7),
                    ],
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const Icon(Icons.auto_awesome, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          '${state.plans.length} planes generados',
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.numberOfPeople} ${widget.numberOfPeople == 1 ? 'persona' : 'personas'} • ${widget.numberOfDays} ${widget.numberOfDays == 1 ? 'día' : 'días'}',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

            // Lista de planes
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: state.plans.length,
                itemBuilder: (BuildContext context, int index) {
                  final AiPlan plan = state.plans[index];
                  final double totalPrice = plan.totalEstimatedCost;

                  return FadeInUp(
                    delay: Duration(milliseconds: 100 * index),
                    child: Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        onTap: () {
                          context.pushNamed(
                            'plan-detail',
                            extra: <String, dynamic>{
                              'plan': plan,
                              'destination': widget.destination,
                              'numberOfPeople': widget.numberOfPeople,
                              'numberOfDays': widget.numberOfDays,
                              'estimatedDate': widget.estimatedDate,
                              'budget': widget.budget,
                              'totalPrice': totalPrice,
                            },
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              // Header del plan
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          plan.planName,
                                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        _buildPriceTag(context, totalPrice),
                                      ],
                                    ),
                                  ),
                                  _buildPlanIcon(index),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Descripción
                              Text(
                                plan.description,
                                style: Theme.of(context).textTheme.bodyMedium,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 16),

                              // Divider
                              Divider(color: Theme.of(context).colorScheme.outline.withOpacity(0.2)),
                              const SizedBox(height: 12),

                              // Detalles
                              Text.rich(
                                TextSpan(
                                  children: <InlineSpan>[
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Icon(Icons.local_activity, size: 16, color: Theme.of(context).colorScheme.secondary),
                                    ),
                                    TextSpan(
                                      text: ' ${plan.dailyPlans.fold<int>(0, (sum, day) => sum + day.activities.length)} actividades   ',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.secondary),
                                    ),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Icon(Icons.hotel, size: 16, color: Theme.of(context).colorScheme.secondary),
                                    ),
                                    TextSpan(
                                      text: ' ${plan.accommodation.type}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.secondary),
                                    ),
                                  ],
                                ),
                                softWrap: true,
                              ),

                              const SizedBox(height: 16),

                              // Botón Ver Detalles
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () {
                                    context.pushNamed(
                                      'plan-detail',
                                      extra: <String, dynamic>{
                                        'plan': plan,
                                        'destination': widget.destination,
                                        'numberOfPeople': widget.numberOfPeople,
                                        'numberOfDays': widget.numberOfDays,
                                        'estimatedDate': widget.estimatedDate,
                                        'budget': widget.budget,
                                        'totalPrice': totalPrice,
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: const Text('Ver Detalles'),
                                  style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.primary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceTag(BuildContext context, double price) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(Icons.payments_rounded, size: 16, color: Theme.of(context).colorScheme.onPrimaryContainer),
        const SizedBox(width: 4),
        Text(
          CurrencyFormatter.formatSoles(price),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onPrimaryContainer),
        ),
      ],
    ),
  );

  Widget _buildPlanIcon(int index) {
    final List<IconData> icons = <IconData>[Icons.savings, Icons.star, Icons.diamond];
    final List<MaterialColor> colors = <MaterialColor>[Colors.green, Colors.blue, Colors.purple];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors[index % 3].withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Icon(icons[index % 3], color: colors[index % 3], size: 28),
    );
  }
}
