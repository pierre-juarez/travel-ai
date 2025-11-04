import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:travel_ai/features/travel_planning/presentation/providers/travel_details_provider.dart';

class TravelDetailsScreen extends ConsumerStatefulWidget {
  const TravelDetailsScreen({required this.destination, super.key});

  final String destination;

  @override
  ConsumerState<TravelDetailsScreen> createState() => _TravelDetailsScreenState();
}

class _TravelDetailsScreenState extends ConsumerState<TravelDetailsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _budgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Reset al entrar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(travelDetailsProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (BuildContext context, Widget? child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(primary: Theme.of(context).colorScheme.primary, surface: Theme.of(context).colorScheme.surface),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      ref.read(travelDetailsProvider.notifier).updateEstimatedDate(picked);
    }
  }

  void _generatePlan() {
    if (!_formKey.currentState!.validate()) return;

    final TravelDetailsState state = ref.read(travelDetailsProvider);

    if (!state.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Por favor completa todos los campos'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Navegar a la pantalla de planes de IA
    context.pushNamed(
      'ai-plans',
      extra: <String, dynamic>{
        'destination': widget.destination,
        'numberOfPeople': state.numberOfPeople,
        'numberOfDays': state.numberOfDays,
        'estimatedDate': state.estimatedDate,
        'budget': state.budget,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TravelDetailsState state = ref.watch(travelDetailsProvider);
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalles del Viaje'), elevation: 0),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Card de destino
                  FadeInDown(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: <Color>[
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primary.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                              child: const Icon(Icons.location_on, size: 32, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text('Destino', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.destination,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Número de personas
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    child: _buildCounterCard(
                      context: context,
                      title: 'Número de personas',
                      subtitle: 'Viajeros incluidos en el plan',
                      icon: Icons.people,
                      value: state.numberOfPeople,
                      onIncrement: () {
                        ref.read(travelDetailsProvider.notifier).updateNumberOfPeople(state.numberOfPeople + 1);
                      },
                      onDecrement: () {
                        if (state.numberOfPeople > 1) {
                          ref.read(travelDetailsProvider.notifier).updateNumberOfPeople(state.numberOfPeople - 1);
                        }
                      },
                      minValue: 1,
                      maxValue: 20,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Número de días
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: _buildCounterCard(
                      context: context,
                      title: 'Número de días',
                      subtitle: 'Duración del viaje',
                      icon: Icons.calendar_month,
                      value: state.numberOfDays,
                      onIncrement: () {
                        ref.read(travelDetailsProvider.notifier).updateNumberOfDays(state.numberOfDays + 1);
                      },
                      onDecrement: () {
                        if (state.numberOfDays > 1) {
                          ref.read(travelDetailsProvider.notifier).updateNumberOfDays(state.numberOfDays - 1);
                        }
                      },
                      minValue: 1,
                      maxValue: 365,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fecha estimada
                  FadeInUp(
                    delay: const Duration(milliseconds: 300),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        onTap: _selectDate,
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.tertiaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.event, color: Theme.of(context).colorScheme.onTertiaryContainer, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Fecha estimada',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      state.estimatedDate == null
                                          ? 'Seleccionar fecha'
                                          : DateFormat('EEEE, d MMMM yyyy', 'es_ES').format(state.estimatedDate!),
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: state.estimatedDate == null
                                            ? Theme.of(context).colorScheme.outline
                                            : Theme.of(context).colorScheme.primary,
                                        fontWeight: state.estimatedDate == null ? FontWeight.normal : FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.outline),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Presupuesto
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.account_balance_wallet,
                                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        'Presupuesto estimado',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text('Monto total disponible', style: Theme.of(context).textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _budgetController,
                              decoration: InputDecoration(
                                labelText: 'Monto en soles',
                                hintText: '1000.00',
                                prefixText: 'S/ ',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                              validator: (String? value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ingresa un presupuesto';
                                }
                                final double? budget = double.tryParse(value);
                                if (budget == null || budget <= 0) {
                                  return 'Ingresa un monto válido';
                                }
                                if (budget < 100) {
                                  return 'El presupuesto mínimo es S/ 100';
                                }
                                return null;
                              },
                              onChanged: (String value) {
                                final double? budget = double.tryParse(value);
                                if (budget != null) {
                                  ref.read(travelDetailsProvider.notifier).updateBudget(budget);
                                }
                              },
                            ),
                            if (state.budget != null && state.budget! > 0) ...<Widget>[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green.shade200),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Icon(Icons.info_outline, size: 20, color: Colors.green.shade700),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Aproximadamente ${currencyFormat.format(state.budget! / state.numberOfPeople)} por persona',
                                        style: TextStyle(fontSize: 12, color: Colors.green.shade700, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Resumen
                  if (state.numberOfPeople > 0 && state.numberOfDays > 0)
                    FadeInUp(
                      delay: const Duration(milliseconds: 500),
                      child: Card(
                        elevation: 4,
                        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Icon(Icons.summarize, color: Theme.of(context).colorScheme.primary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Resumen del viaje',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildSummaryRow(
                                context,
                                '👥 Viajeros',
                                '${state.numberOfPeople} ${state.numberOfPeople == 1 ? 'persona' : 'personas'}',
                              ),
                              _buildSummaryRow(
                                context,
                                '📅 Duración',
                                '${state.numberOfDays} ${state.numberOfDays == 1 ? 'día' : 'días'}',
                              ),
                              _buildSummaryRow(context, '🗓️ Noches', '${state.numberOfDays - 1} noches'),
                              if (state.estimatedDate != null)
                                _buildSummaryRow(
                                  context,
                                  '📆 Fecha',
                                  DateFormat('d MMM yyyy', 'es_ES').format(state.estimatedDate!),
                                ),
                              if (state.budget != null)
                                _buildSummaryRow(context, '💰 Presupuesto', currencyFormat.format(state.budget)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),

                  // Botón generar plan
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: state.isValid
                            ? LinearGradient(
                                colors: <Color>[Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.tertiary],
                              )
                            : null,
                        boxShadow: state.isValid
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: FilledButton.icon(
                        onPressed: state.isValid ? _generatePlan : null,
                        icon: Icon(state.isValid ? Icons.auto_awesome : Icons.lock, size: 24),
                        label: Text(
                          state.isValid ? 'Generar Plan con IA' : 'Completa todos los campos',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          backgroundColor: state.isValid ? Colors.transparent : Colors.grey,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCounterCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    required int minValue,
    required int maxValue,
  }) => Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.onPrimaryContainer, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Row(
            children: <Widget>[
              IconButton.filled(
                onPressed: value > minValue ? onDecrement : null,
                icon: const Icon(Icons.remove),
                style: IconButton.styleFrom(
                  backgroundColor: value > minValue
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
              Container(
                width: 60,
                alignment: Alignment.center,
                child: Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton.filled(
                onPressed: value < maxValue ? onIncrement : null,
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: value < maxValue
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _buildSummaryRow(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
      ],
    ),
  );
}
