import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/accommodation.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/activity.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/ai_plan.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/meal.dart';
import 'package:travel_ai/features/ai_suggestions/infrastructure/models/ai_plan_model.dart';

import 'package:animate_do/animate_do.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/daily_plan.dart';
import 'package:travel_ai/features/auth/presentation/providers/auth_provider.dart';
import 'package:travel_ai/features/trips/domain/entities/expense.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';
import 'package:travel_ai/features/trips/presentation/providers/trips_provider.dart';
import 'package:travel_ai/utils/currency_formatter.dart';
import 'package:travel_ai/utils/date_formatter.dart';
import 'package:uuid/uuid.dart';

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

  final AiPlanModel plan;
  final String destination;
  final int numberOfPeople;
  final int numberOfDays;
  final DateTime estimatedDate;
  final double budget;
  final double totalPrice;

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isConfirming = false;
  int? _expandedDayIndex; // NUEVO: Controlar qué día está expandido
  String _selectedAccommodationType = 'todos'; // Filtro de alojamiento: 'todos', 'hotel', 'airbnb', 'hostel'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmPlan() async {
    setState(() => _isConfirming = true);

    try {
      // Obtener el userId actual
      final AuthState authState = ref.read(authProvider);
      if (authState.userId == null) {
        throw Exception('Usuario no autenticado');
      }

      // Generar ID único para el viaje
      const Uuid uuid = Uuid();
      final String tripId = uuid.v4();

      // Crear el viaje
      final Trip trip = Trip(
        id: tripId,
        userId: authState.userId!,
        plan: widget.plan,
        destination: widget.destination,
        numberOfPeople: widget.numberOfPeople,
        numberOfDays: widget.numberOfDays,
        estimatedDate: widget.estimatedDate,
        originalBudget: widget.budget,
        totalEstimatedCost: widget.totalPrice,
        status: TripStatus.planned,
        confirmedAt: DateTime.now(),
      );

      // Guardar el viaje
      final TripActions actions = ref.read(tripActionsProvider);
      await actions.saveTrip(trip);

      // Crear gastos estimados basados en el plan
      await _createEstimatedExpenses(trip, actions);

      if (mounted) {
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Plan guardado exitosamente!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Navegar de vuelta al home
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar el plan: $e'), backgroundColor: Colors.red));
        setState(() => _isConfirming = false);
      }
    }
  }

  /// Crea gastos estimados basados en el costBreakdown del plan
  Future<void> _createEstimatedExpenses(Trip trip, TripActions actions) async {
    const Uuid uuid = Uuid();
    final CostBreakdown breakdown = trip.plan.costBreakdown;

    // Crear gastos estimados por categoría
    final List<Expense> expenses = <Expense>[
      // Actividades
      if (breakdown.activitiesTotal > 0)
        Expense(
          id: uuid.v4(),
          tripId: trip.id,
          category: ExpenseCategory.activities,
          amount: breakdown.activitiesTotal,
          description: 'Actividades planificadas',
          date: trip.plan.startDate,
          isEstimated: true,
        ),
      // Alojamiento
      if (breakdown.accommodationTotal > 0)
        Expense(
          id: uuid.v4(),
          tripId: trip.id,
          category: ExpenseCategory.accommodation,
          amount: breakdown.accommodationTotal,
          description: 'Alojamiento - ${trip.plan.accommodation.type}',
          date: trip.plan.startDate,
          isEstimated: true,
        ),
      // Comidas
      if (breakdown.mealsTotal > 0)
        Expense(
          id: uuid.v4(),
          tripId: trip.id,
          category: ExpenseCategory.meals,
          amount: breakdown.mealsTotal,
          description: 'Comidas del viaje',
          date: trip.plan.startDate,
          isEstimated: true,
        ),
      // Transporte
      if (breakdown.transportTotal > 0)
        Expense(
          id: uuid.v4(),
          tripId: trip.id,
          category: ExpenseCategory.transport,
          amount: breakdown.transportTotal,
          description: 'Transporte',
          date: trip.plan.startDate,
          isEstimated: true,
        ),
      // Contingencia
      if (breakdown.contingencyTotal > 0)
        Expense(
          id: uuid.v4(),
          tripId: trip.id,
          category: ExpenseCategory.other,
          amount: breakdown.contingencyTotal,
          description: 'Contingencia (10%)',
          date: trip.plan.startDate,
          isEstimated: true,
        ),
    ];

    // Guardar todos los gastos
    for (final Expense expense in expenses) {
      await actions.addExpense(expense);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double budgetDifference = widget.totalPrice - widget.budget;
    final double budgetPercentage = (budgetDifference / widget.budget * 100);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.plan.planName),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const <Widget>[
            Tab(icon: Icon(Icons.summarize), text: 'Resumen'),
            Tab(icon: Icon(Icons.calendar_today), text: 'Itinerario'),
            Tab(icon: Icon(Icons.hotel), text: 'Alojamiento'),
            Tab(icon: Icon(Icons.restaurant), text: 'Comidas'),
            Tab(icon: Icon(Icons.receipt_long), text: 'Costos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: <Widget>[
          _buildSummaryTab(budgetDifference, budgetPercentage),
          _buildItineraryTab(),
          _buildAccommodationTab(),
          _buildMealsTab(),
          _buildCostsTab(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: _isConfirming ? null : _confirmPlan,
            icon: _isConfirming
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check_circle),
            label: Text(
              _isConfirming ? 'Guardando...' : 'Confirmar y Guardar Plan',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== TAB 1: RESUMEN ====================
  Widget _buildSummaryTab(double budgetDifference, double budgetPercentage) => SingleChildScrollView(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Header Card
        FadeInDown(
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: <Widget>[
                  Text(
                    widget.plan.planName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    avatar: Icon(_getBudgetIcon(widget.plan.budgetCategory), size: 18),
                    label: Text(_getBudgetLabel(widget.plan.budgetCategory), style: const TextStyle(fontWeight: FontWeight.bold)),
                    backgroundColor: _getBudgetColor(widget.plan.budgetCategory),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Descripción
        FadeInUp(
          delay: const Duration(milliseconds: 100),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(widget.plan.description, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Información del Viaje
        FadeInUp(
          delay: const Duration(milliseconds: 200),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Información del Viaje',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(Icons.location_on, 'Destino', widget.destination),
                  _buildInfoRow(
                    Icons.people,
                    'Viajeros',
                    '${widget.numberOfPeople} ${widget.numberOfPeople == 1 ? 'persona' : 'personas'}',
                  ),
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Duración',
                    '${widget.numberOfDays} ${widget.numberOfDays == 1 ? 'día' : 'días'}',
                  ),
                  _buildInfoRow(Icons.event, 'Fecha de inicio', DateFormatter.formatLongEs(widget.plan.startDate)),
                  _buildInfoRow(Icons.event_available, 'Fecha de regreso', DateFormatter.formatLongEs(widget.plan.endDate)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Comparación de Presupuesto
        FadeInUp(
          delay: const Duration(milliseconds: 300),
          child: Card(
            color: budgetDifference > 0 ? Colors.orange.shade50 : Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        budgetDifference > 0 ? Icons.trending_up : Icons.trending_down,
                        color: budgetDifference > 0 ? Colors.orange.shade700 : Colors.green.shade700,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Comparación de Presupuesto',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildBudgetRow('Presupuesto planificado', widget.budget, Colors.blue),
                  _buildBudgetRow('Costo total del plan', widget.totalPrice, budgetDifference > 0 ? Colors.orange : Colors.green),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        budgetDifference > 0 ? 'Excede presupuesto:' : 'Bajo presupuesto:',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            CurrencyFormatter.formatSoles(budgetDifference.abs()),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: budgetDifference > 0 ? Colors.orange.shade700 : Colors.green.shade700,
                            ),
                          ),
                          Text(
                            '${budgetPercentage > 0 ? '+' : ''}${budgetPercentage.toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  // ==================== TAB 2: ITINERARIO ====================
  // ==================== TAB 2: ITINERARIO ====================
  Widget _buildItineraryTab() => ListView.builder(
    padding: const EdgeInsets.all(16.0),
    itemCount: widget.plan.dailyPlans.length,
    itemBuilder: (BuildContext context, int index) {
      final DailyPlan dailyPlan = widget.plan.dailyPlans[index];

      return FadeInUp(
        delay: Duration(milliseconds: 100 * index),
        child: Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: PageStorageKey<int>(index),
              onExpansionChanged: (bool expanded) {
                if (expanded && _expandedDayIndex != index) {
                  setState(() {
                    _expandedDayIndex = index;
                  });
                } else if (!expanded && _expandedDayIndex == index) {
                  setState(() {
                    _expandedDayIndex = null;
                  });
                }
              },
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  'Día\n${dailyPlan.day}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            title: Text(DateFormatter.formatLongEs(dailyPlan.date), style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Costo estimado: ${CurrencyFormatter.formatSoles(dailyPlan.estimatedDailyCost)} /persona',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Agrupar actividades por horario
                    ..._buildActivitiesByTimeOfDay(dailyPlan.activities, false),

                    // Actividades alternativas
                    if (dailyPlan.alternativeActivities.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).colorScheme.secondary.withOpacity(0.5)),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.swap_horiz, color: Theme.of(context).colorScheme.secondary),
                            const SizedBox(width: 8),
                            Text(
                              'Actividades Alternativas',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._buildActivitiesByTimeOfDay(dailyPlan.alternativeActivities, true),
                    ],
                  ],
                ),
              ),
            ],
          ),
          ),
        ),
      );
    },
  );

  // Método para agrupar por horario
  List<Widget> _buildActivitiesByTimeOfDay(List<Activity> activities, bool isAlternative) {
    // Agrupar por horario
    final Map<String, List<Activity>> grouped = <String, List<Activity>>{};
    for (final Activity activity in activities) {
      if (!grouped.containsKey(activity.timeOfDay)) {
        grouped[activity.timeOfDay] = <Activity>[];
      }
      grouped[activity.timeOfDay]!.add(activity);
    }

    // Orden de horarios
    final List<String> order = <String>['mañana', 'media mañana', 'tarde', 'media tarde', 'noche'];
    final List<Widget> widgets = <Widget>[];

    for (final String timeOfDay in order) {
      if (grouped.containsKey(timeOfDay)) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(_getTimeIcon(timeOfDay), size: 18, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      _capitalizeFirst(timeOfDay),
                      style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...grouped[timeOfDay]!.map((Activity activity) => _buildActivityCard(activity, isAlternative)),
              ],
            ),
          ),
        );
      }
    }

    return widgets;
  }

  Widget _buildActivityCard(Activity activity, bool isAlternative) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: isAlternative
          ? Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3)
          : Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: isAlternative
            ? Theme.of(context).colorScheme.secondary.withOpacity(0.5)
            : Theme.of(context).colorScheme.primary.withOpacity(0.5),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              _getTimeIcon(activity.timeOfDay),
              size: 20,
              color: isAlternative ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(activity.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isAlternative
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                CurrencyFormatter.formatSoles(activity.pricePerPerson),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(activity.description, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(activity.duration, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: 16),
            Icon(Icons.wb_sunny, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(_capitalizeFirst(activity.timeOfDay), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    ),
  );

  // ==================== TAB 3: ALOJAMIENTO ====================
  // ==================== TAB 3: ALOJAMIENTO ====================
  Widget _buildAccommodationTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FadeInDown(
          child: Card(
            elevation: 3,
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
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.hotel, size: 32, color: Theme.of(context).colorScheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.plan.accommodation.type,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.numberOfDays - 1} ${widget.numberOfDays - 1 == 1 ? 'noche' : 'noches'}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),

                  // Resumen de costos
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: <Widget>[
                        _buildPriceDetail('Por noche / persona', widget.plan.accommodation.pricePerNightPerPerson),
                        const Divider(height: 16),
                        _buildPriceDetail(
                          'Total por persona (${widget.numberOfDays - 1} noches)',
                          widget.plan.accommodation.totalPerPerson,
                          isHighlight: true,
                        ),
                        const Divider(height: 16),
                        _buildPriceDetail(
                          'Total ${widget.numberOfPeople} ${widget.numberOfPeople == 1 ? 'persona' : 'personas'}',
                          widget.plan.accommodation.totalNightsCost,
                          isTotal: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Filtros por tipo
        Row(
          children: <Widget>[
            Expanded(
              child: ChoiceChip(
                label: const Text('Todos'),
                selected: _selectedAccommodationType == 'todos',
                onSelected: (_) => setState(() => _selectedAccommodationType = 'todos'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Text('Hoteles'),
                selected: _selectedAccommodationType == 'hotel',
                onSelected: (_) => setState(() => _selectedAccommodationType = 'hotel'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Text('Airbnb'),
                selected: _selectedAccommodationType == 'airbnb',
                onSelected: (_) => setState(() => _selectedAccommodationType = 'airbnb'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Recomendaciones
        Text('Recomendaciones', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        ...widget.plan.accommodation.recommendations
            .where((AccommodationRecommendation rec) =>
                _selectedAccommodationType == 'todos' || rec.type.toLowerCase() == _selectedAccommodationType)
            .toList()
            .asMap()
            .entries
            .map((MapEntry<int, AccommodationRecommendation> entry) {
          final int index = entry.key;
          final AccommodationRecommendation rec = entry.value;
          return FadeInUp(
            delay: Duration(milliseconds: 100 * index),
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getAccommodationTypeColor(rec.type),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(rec.type == 'hotel' ? Icons.hotel : Icons.home, size: 14, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                _capitalizeFirst(rec.type),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        if (rec.stars != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Row(
                            children: List.generate(
                              int.tryParse(rec.stars!) ?? 0,
                              (int index) => const Icon(Icons.star, size: 14, color: Colors.amber),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              CurrencyFormatter.formatSoles(rec.pricePerNight),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            Text('/noche total', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(rec.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    // Precio por persona
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.person, size: 16, color: Colors.green.shade700),
                          const SizedBox(width: 8),
                          Text(
                            '${CurrencyFormatter.formatSoles(rec.pricePerNightPerPerson)} por persona/noche',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green.shade700),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: <Widget>[
                        Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(child: Text(rec.location, style: Theme.of(context).textTheme.bodyMedium)),
                      ],
                    ),
                    if (rec.amenities.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: rec.amenities
                            .split(',')
                            .map(
                              (String amenity) => Chip(
                                label: Text(amenity.trim(), style: const TextStyle(fontSize: 10)),
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    ),
  );

  Widget _buildPriceDetail(String label, double amount, {bool isTotal = false, bool isHighlight = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(fontWeight: isTotal || isHighlight ? FontWeight.bold : FontWeight.normal, fontSize: isTotal ? 16 : 14),
        ),
        Text(
          CurrencyFormatter.formatSoles(amount),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isTotal ? 20 : (isHighlight ? 16 : 14),
            color: isTotal
                ? Theme.of(context).colorScheme.primary
                : (isHighlight ? Theme.of(context).colorScheme.secondary : null),
          ),
        ),
      ],
    ),
  );

  // ==================== TAB 4: COMIDAS ====================
  Widget _buildMealsTab() => ListView.builder(
    padding: const EdgeInsets.all(16.0),
    itemCount: widget.plan.dailyPlans.length + 1, // +1 para el header
    itemBuilder: (BuildContext context, int index) {
      // Header card
      if (index == 0) {
        return FadeInDown(
          child: Card(
            elevation: 3,
            color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: <Widget>[
                  Icon(Icons.restaurant_menu, size: 48, color: Theme.of(context).colorScheme.secondary),
                  const SizedBox(height: 12),
                  Text('Plan de Comidas', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.numberOfDays} días • ${widget.numberOfPeople} ${widget.numberOfPeople == 1 ? 'persona' : 'personas'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 24),
                  Text('Costo estimado total de comidas', style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatSoles(widget.plan.costBreakdown.mealsTotal),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      // Cards de cada día
      final DailyPlan dailyPlan = widget.plan.dailyPlans[index - 1];
      return FadeInUp(
        delay: Duration(milliseconds: 100 * index),
        child: Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Día header
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, shape: BoxShape.circle),
                      child: Center(
                        child: Text(
                          '${dailyPlan.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Día ${dailyPlan.day} - ${DateFormatter.formatLongEs(dailyPlan.date)}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),

                // Desayuno
                _buildMealSection(
                  context: context,
                  mealType: 'Desayuno',
                  icon: Icons.free_breakfast,
                  recommendations: dailyPlan.meals.breakfast,
                ),
                const SizedBox(height: 16),

                // Almuerzo
                _buildMealSection(
                  context: context,
                  mealType: 'Almuerzo',
                  icon: Icons.lunch_dining,
                  recommendations: dailyPlan.meals.lunch,
                ),
                const SizedBox(height: 16),

                // Cena
                _buildMealSection(
                  context: context,
                  mealType: 'Cena',
                  icon: Icons.dinner_dining,
                  recommendations: dailyPlan.meals.dinner,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _buildMealSection({
    required BuildContext context,
    required String mealType,
    required IconData icon,
    required List<MealRecommendation> recommendations,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Row(
        children: <Widget>[
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 8),
          Text(
            mealType,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ...recommendations.map(
        (MealRecommendation rec) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(rec.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      CurrencyFormatter.formatSoles(rec.pricePerPerson),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Icon(Icons.restaurant, size: 12, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      rec.dishSuggestion,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Icon(Icons.location_on, size: 12, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(child: Text(rec.location, style: Theme.of(context).textTheme.bodySmall)),
                  if (rec.cuisine.isNotEmpty) ...<Widget>[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)),
                      child: Text(rec.cuisine, style: const TextStyle(fontSize: 9)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );

  // ==================== TAB 5: DESGLOSE DE COSTOS ====================
  Widget _buildCostsTab() {
    final CostBreakdown breakdown = widget.plan.costBreakdown;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Total Card
          FadeInDown(
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: <Widget>[
                    Icon(Icons.account_balance_wallet, size: 48, color: Theme.of(context).colorScheme.onPrimaryContainer),
                    const SizedBox(height: 12),
                    Text('Costo Total', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.formatSoles(breakdown.grandTotal),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Para ${widget.numberOfPeople} ${widget.numberOfPeople == 1 ? 'persona' : 'personas'} • ${widget.numberOfDays} días',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Desglose detallado
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Desglose de Costos',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 24),

                    _buildCostItem(
                      icon: Icons.local_activity,
                      label: 'Actividades',
                      amount: breakdown.activitiesTotal,
                      color: Colors.blue,
                    ),
                    _buildCostItem(
                      icon: Icons.hotel,
                      label: 'Alojamiento',
                      amount: breakdown.accommodationTotal,
                      color: Colors.purple,
                    ),
                    _buildCostItem(icon: Icons.restaurant, label: 'Comidas', amount: breakdown.mealsTotal, color: Colors.orange),
                    _buildCostItem(
                      icon: Icons.directions_bus,
                      label: 'Transporte',
                      amount: breakdown.transportTotal,
                      color: Colors.green,
                    ),
                    _buildCostItem(
                      icon: Icons.savings,
                      label: 'Contingencia (10%)',
                      amount: breakdown.contingencyTotal,
                      color: Colors.teal,
                    ),

                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Total General',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          CurrencyFormatter.formatSoles(breakdown.grandTotal),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Por persona
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Card(
              color: Colors.green.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.person, color: Colors.green.shade700, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Costo por persona', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatSoles(breakdown.grandTotal / widget.numberOfPeople),
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.green.shade700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Por día
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Card(
              color: Colors.blue.shade50,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.calendar_today, color: Colors.blue.shade700, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('Costo promedio por día', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatSoles(breakdown.grandTotal / widget.numberOfDays),
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.blue.shade700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== HELPER WIDGETS ====================

  Widget _buildInfoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: <Widget>[
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    ),
  );

  Widget _buildBudgetRow(String label, double amount, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label),
        Text(
          CurrencyFormatter.formatSoles(amount),
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    ),
  );

  Widget _buildCostItem({required IconData icon, required String label, required double amount, required Color color}) {
    final double percentage = (amount / widget.plan.costBreakdown.grandTotal * 100);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text('${percentage.toStringAsFixed(1)}% del total', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Text(
                CurrencyFormatter.formatSoles(amount),
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  // ==================== HELPER METHODS ====================

  IconData _getBudgetIcon(String category) {
    final String normalizedCategory = category.toLowerCase().replaceAll('ó', 'o');
    switch (normalizedCategory) {
      case 'economico':
        return Icons.savings;
      case 'ajustado':
        return Icons.balance;
      case 'premium':
        return Icons.diamond;
      default:
        return Icons.attach_money;
    }
  }

  String _getBudgetLabel(String category) {
    final String normalizedCategory = category.toLowerCase().replaceAll('ó', 'o');
    switch (normalizedCategory) {
      case 'economico':
        return 'Plan Económico';
      case 'ajustado':
        return 'Plan Ajustado';
      case 'premium':
        return 'Plan Premium';
      default:
        return category;
    }
  }

  Color _getBudgetColor(String category) {
    final String normalizedCategory = category.toLowerCase().replaceAll('ó', 'o');
    switch (normalizedCategory) {
      case 'economico':
        return Colors.green.shade100;
      case 'ajustado':
        return Colors.blue.shade100;
      case 'premium':
        return Colors.purple.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  IconData _getTimeIcon(String timeOfDay) {
    switch (timeOfDay.toLowerCase()) {
      case 'mañana':
        return Icons.wb_sunny;
      case 'tarde':
        return Icons.wb_twilight;
      case 'noche':
        return Icons.nightlight;
      default:
        return Icons.access_time;
    }
  }

  Color _getAccommodationTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'hotel':
        return Colors.blue.shade700;
      case 'airbnb':
        return Colors.pink.shade700;
      case 'hostel':
        return Colors.green.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}
