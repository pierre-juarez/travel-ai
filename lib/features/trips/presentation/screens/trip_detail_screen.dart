import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/activity.dart';
import 'package:travel_ai/features/ai_suggestions/domain/entities/daily_plan.dart';
import 'package:travel_ai/features/trips/domain/entities/activity_checkin.dart';
import 'package:travel_ai/features/trips/domain/entities/expense.dart';
import 'package:travel_ai/features/trips/domain/entities/trip.dart';
import 'package:travel_ai/features/trips/presentation/providers/trips_provider.dart';
import 'package:travel_ai/utils/currency_formatter.dart';
import 'package:travel_ai/utils/date_formatter.dart';

class TripDetailScreen extends ConsumerStatefulWidget {
  const TripDetailScreen({required this.tripId, super.key});

  final String tripId;

  @override
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Trip?> tripAsync = ref.watch(tripProvider(widget.tripId));
    final AsyncValue<TripExpenseSummary> summaryAsync = ref.watch(tripExpenseSummaryProvider(widget.tripId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Viaje'),
        elevation: 0,
        actions: <Widget>[
          PopupMenuButton<String>(
            onSelected: (String value) {
              if (value == 'change_status') {
                _showChangeStatusDialog(tripAsync.value);
              } else if (value == 'delete') {
                _showDeleteConfirmation(tripAsync.value);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'change_status',
                child: Row(children: <Widget>[Icon(Icons.swap_horiz), SizedBox(width: 8), Text('Cambiar Estado')]),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Eliminar Viaje', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: tripAsync.when(
        data: (Trip? trip) {
          if (trip == null) {
            return const Center(child: Text('Viaje no encontrado'));
          }

          return Column(
            children: <Widget>[
              // Header con información principal
              _buildHeader(trip, summaryAsync),

              // Tabs
              TabBar(
                controller: _tabController,
                tabs: const <Widget>[
                  Tab(icon: Icon(Icons.summarize), text: 'Resumen'),
                  Tab(icon: Icon(Icons.receipt_long), text: 'Gastos'),
                  Tab(icon: Icon(Icons.calendar_today), text: 'Itinerario'),
                ],
              ),

              // Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: <Widget>[_buildSummaryTab(trip, summaryAsync), _buildExpensesTab(trip), _buildItineraryTab(trip)],
                ),
              ),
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
              Text('Error al cargar el viaje: $error'),
            ],
          ),
        ),
      ),
      floatingActionButton: tripAsync.value != null
          ? FloatingActionButton.extended(
              onPressed: () => _showAddExpenseDialog(tripAsync.value!),
              icon: const Icon(Icons.add),
              label: const Text('Agregar Gasto'),
            )
          : null,
    );
  }

  Widget _buildHeader(Trip trip, AsyncValue<TripExpenseSummary> summaryAsync) {
    final Color statusColor = _getStatusColor(trip.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[statusColor, statusColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      trip.destination,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(trip.plan.planName, style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.9))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  trip.status.displayName,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              _buildHeaderInfo(Icons.calendar_today, DateFormatter.formatShortEs(trip.estimatedDate)),
              const SizedBox(width: 24),
              _buildHeaderInfo(Icons.people, '${trip.numberOfPeople} personas'),
              const SizedBox(width: 24),
              _buildHeaderInfo(Icons.nights_stay, '${trip.numberOfDays} días'),
            ],
          ),
          if (summaryAsync.hasValue) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Total Estimado', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                      Text(
                        CurrencyFormatter.formatSoles(summaryAsync.value!.totalEstimated),
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text('Gasto Real', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                      Text(
                        CurrencyFormatter.formatSoles(summaryAsync.value!.totalActual),
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(IconData icon, String text) => Row(
    children: <Widget>[
      Icon(icon, size: 16, color: Colors.white),
      const SizedBox(width: 4),
      Text(
        text,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      ),
    ],
  );

  Widget _buildSummaryTab(Trip trip, AsyncValue<TripExpenseSummary> summaryAsync) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Descripción del plan
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Descripción', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(trip.plan.description),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Resumen de gastos por categoría
        if (summaryAsync.hasValue) ...<Widget>[
          Text('Comparación de Gastos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...summaryAsync.value!.categorySummaries.map((ExpenseSummary summary) {
            if (summary.estimatedTotal == 0 && summary.actualTotal == 0) {
              return const SizedBox.shrink();
            }
            return _buildExpenseCategoryCard(summary);
          }),
        ],
      ],
    ),
  );

  Widget _buildExpenseCategoryCard(ExpenseSummary summary) {
    final bool isOverBudget = summary.isOverBudget;
    final Color color = isOverBudget ? Colors.red : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(_getCategoryIcon(summary.category), color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(summary.category.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                if (summary.actualTotal > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      '${isOverBudget ? '+' : ''}${summary.percentageDifference.toStringAsFixed(1)}%',
                      style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Estimado', style: Theme.of(context).textTheme.bodySmall),
                    Text(
                      CurrencyFormatter.formatSoles(summary.estimatedTotal),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text('Real', style: Theme.of(context).textTheme.bodySmall),
                    Text(
                      CurrencyFormatter.formatSoles(summary.actualTotal),
                      style: TextStyle(fontWeight: FontWeight.bold, color: summary.actualTotal > 0 ? color : null),
                    ),
                  ],
                ),
              ],
            ),
            if (summary.actualTotal > 0) ...<Widget>[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: summary.actualTotal / summary.estimatedTotal,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesTab(Trip trip) {
    final AsyncValue<List<Expense>> expensesAsync = ref.watch(tripExpensesStreamProvider(trip.id));

    return expensesAsync.when(
      data: (List<Expense> expenses) {
        final List<Expense> actualExpenses = expenses.where((Expense e) => !e.isEstimated).toList();

        if (actualExpenses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('No hay gastos registrados', style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 8),
                const Text('Agrega tus gastos reales del viaje', style: TextStyle(fontSize: 12)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: actualExpenses.length,
          itemBuilder: (BuildContext context, int index) {
            final Expense expense = actualExpenses[index];
            return _buildExpenseCard(expense);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (Object error, StackTrace stack) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    final Color categoryColor = _getCategoryColor(expense.category);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: categoryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(_getCategoryIcon(expense.category), color: categoryColor),
        ),
        title: Text(expense.description, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(expense.category.displayName),
            Text(DateFormatter.formatShortEs(expense.date), style: const TextStyle(fontSize: 12)),
            if (expense.notes != null && expense.notes!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(expense.notes!, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ],
        ),
        trailing: Text(
          CurrencyFormatter.formatSoles(expense.amount),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: categoryColor),
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildItineraryTab(Trip trip) => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: trip.plan.dailyPlans.length,
    itemBuilder: (BuildContext context, int index) {
      final DailyPlan dailyPlan = trip.plan.dailyPlans[index];
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              '${dailyPlan.day}',
              style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer),
            ),
          ),
          title: Text(DateFormatter.formatLongEs(dailyPlan.date)),
          subtitle: Text(
            '${dailyPlan.activities.length} actividades • ${CurrencyFormatter.formatSoles(dailyPlan.estimatedDailyCost)}/persona',
          ),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Actividades principales
                  Text(
                    'Actividades Planificadas',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...dailyPlan.activities.map((Activity activity) => _buildActivityItem(trip.id, dailyPlan.day, activity, false)),

                  // Comidas del día
                  if (dailyPlan.meals.breakfast.isNotEmpty ||
                      dailyPlan.meals.lunch.isNotEmpty ||
                      dailyPlan.meals.dinner.isNotEmpty) ...<Widget>[
                    const Divider(height: 32),
                    Text(
                      'Comidas Sugeridas',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    if (dailyPlan.meals.breakfast.isNotEmpty)
                      _buildMealSection('Desayuno', Icons.free_breakfast, dailyPlan.meals.breakfast),
                    if (dailyPlan.meals.lunch.isNotEmpty)
                      _buildMealSection('Almuerzo', Icons.lunch_dining, dailyPlan.meals.lunch),
                    if (dailyPlan.meals.dinner.isNotEmpty) _buildMealSection('Cena', Icons.dinner_dining, dailyPlan.meals.dinner),
                  ],

                  // Actividades alternativas
                  if (dailyPlan.alternativeActivities.isNotEmpty) ...<Widget>[
                    const Divider(height: 32),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.5)),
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
                    ...dailyPlan.alternativeActivities.map(
                      (Activity activity) => _buildActivityItem(trip.id, dailyPlan.day, activity, true),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _buildActivityItem(String tripId, int dayNumber, Activity activity, bool isAlternative) {
    // Watch check-ins para este viaje
    final AsyncValue<List<ActivityCheckIn>> checkInsAsync = ref.watch(tripCheckInsStreamProvider(tripId));

    // Buscar si esta actividad está marcada
    final bool isChecked = checkInsAsync.when(
      data: (List<ActivityCheckIn> checkIns) =>
          checkIns.any((ActivityCheckIn c) => c.dayNumber == dayNumber && c.activityName == activity.name && c.isCompleted),
      loading: () => false,
      error: (_, __) => false,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isAlternative
            ? Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.2)
            : Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAlternative
              ? Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Checkbox interactivo para marcar como completado
          InkWell(
            onTap: () async {
              await ref.read(tripActionsProvider).toggleActivityCheckIn(tripId, dayNumber, activity.name, !isChecked);
            },
            child: Icon(
              isChecked ? Icons.check_box : Icons.check_box_outline_blank,
              size: 24,
              color: isChecked
                ? Colors.green
                : (isAlternative
                  ? Theme.of(context).colorScheme.secondary
                  : Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  activity.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    decoration: isChecked ? TextDecoration.lineThrough : null,
                    color: isChecked ? Colors.grey : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    decoration: isChecked ? TextDecoration.lineThrough : null,
                    color: isChecked ? Colors.grey : null,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    _buildInfoChip(Icons.access_time, activity.duration, Colors.blue),
                    _buildInfoChip(Icons.wb_sunny, activity.timeOfDay, Colors.orange),
                    _buildInfoChip(Icons.attach_money, CurrencyFormatter.formatSoles(activity.pricePerPerson), Colors.green),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealSection(String mealType, IconData icon, List<dynamic> recommendations) {
    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(width: 8),
            Text(
              mealType,
              style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...recommendations.map((dynamic meal) {
          // El tipo es dynamic porque puede venir del JSON
          final String restaurantName = meal.restaurantName ?? meal['restaurantName'] ?? '';
          final String dishSuggestion = meal.dishSuggestion ?? meal['dishSuggestion'] ?? '';
          final double pricePerPerson = (meal.pricePerPerson ?? meal['pricePerPerson'] ?? 0).toDouble();
          final String location = meal.location ?? meal['location'] ?? '';
          final String cuisine = meal.cuisine ?? meal['cuisine'] ?? '';

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        CurrencyFormatter.formatSoles(pricePerPerson),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (dishSuggestion.isNotEmpty) ...<Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.restaurant_menu, size: 12, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          dishSuggestion,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                Row(
                  children: <Widget>[
                    Icon(Icons.location_on, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(child: Text(location, style: Theme.of(context).textTheme.bodySmall)),
                    if (cuisine.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)),
                        child: Text(cuisine, style: const TextStyle(fontSize: 9)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );

  void _showAddExpenseDialog(Trip trip) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AddExpenseDialog(trip: trip),
    );
  }

  void _showChangeStatusDialog(Trip? trip) {
    if (trip == null) return;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Cambiar Estado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: TripStatus.values
              .where((TripStatus s) => s != TripStatus.cancelled)
              .map(
                (TripStatus status) => ListTile(
                  leading: Icon(_getStatusIcon(status)),
                  title: Text(status.displayName),
                  onTap: () async {
                    Navigator.pop(context);
                    await ref.read(tripActionsProvider).updateTripStatus(trip.id, status);
                    if (mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Estado actualizado a ${status.displayName}')));
                    }
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Trip? trip) {
    if (trip == null) return;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Eliminar Viaje'),
        content: const Text('¿Estás seguro de que deseas eliminar este viaje? Esta acción no se puede deshacer.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              // Cerrar el diálogo de confirmación
              Navigator.pop(dialogContext);

              // Mostrar diálogo de carga
              showDialog<void>(
                context: context,
                barrierDismissible: false, // No permite cerrar tocando afuera
                builder: (BuildContext loadingContext) => PopScope(
                  canPop: false, // No permite cerrar con el botón de atrás
                  child: AlertDialog(
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Eliminando viaje...',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              );

              // Guardar el contexto antes del async
              final NavigatorState navigator = Navigator.of(context);
              final ScaffoldMessengerState scaffoldMessenger = ScaffoldMessenger.of(context);

              try {
                // Eliminar el viaje
                await ref.read(tripActionsProvider).deleteTrip(trip.id);

                // Cerrar el diálogo de carga
                if (mounted) {
                  navigator.pop(); // Cierra el loading dialog

                  // Volver a la pantalla anterior
                  navigator.pop(); // Cierra la pantalla de detalle

                  // Mostrar confirmación en la pantalla anterior
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Viaje eliminado correctamente'),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              } catch (e) {
                // En caso de error, cerrar el diálogo de carga
                if (mounted) {
                  navigator.pop(); // Cierra el loading dialog

                  // Mostrar error
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text('Error al eliminar el viaje: $e'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 5),
                    ),
                  );
                }
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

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

  IconData _getCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.activities:
        return Icons.local_activity;
      case ExpenseCategory.accommodation:
        return Icons.hotel;
      case ExpenseCategory.meals:
        return Icons.restaurant;
      case ExpenseCategory.transport:
        return Icons.directions_bus;
      case ExpenseCategory.other:
        return Icons.more_horiz;
    }
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.activities:
        return Colors.blue;
      case ExpenseCategory.accommodation:
        return Colors.purple;
      case ExpenseCategory.meals:
        return Colors.orange;
      case ExpenseCategory.transport:
        return Colors.green;
      case ExpenseCategory.other:
        return Colors.teal;
    }
  }
}

// Dialog para agregar gastos
class AddExpenseDialog extends ConsumerStatefulWidget {
  const AddExpenseDialog({required this.trip, super.key});

  final Trip trip;

  @override
  ConsumerState<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends ConsumerState<AddExpenseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.activities;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Agregar Gasto'),
    content: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DropdownButtonFormField<ExpenseCategory>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: ExpenseCategory.values
                  .map((ExpenseCategory cat) => DropdownMenuItem<ExpenseCategory>(value: cat, child: Text(cat.displayName)))
                  .toList(),
              onChanged: (ExpenseCategory? value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción'),
              validator: (String? value) => value?.isEmpty ?? true ? 'Requerido' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Monto', prefixText: 'S/ '),
              keyboardType: TextInputType.number,
              validator: (String? value) {
                if (value?.isEmpty ?? true) return 'Requerido';
                if (double.tryParse(value!) == null) return 'Monto inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fecha'),
              subtitle: Text(DateFormatter.formatShortEs(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: widget.trip.plan.startDate,
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                }
              },
            ),
          ],
        ),
      ),
    ),
    actions: <Widget>[
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(onPressed: _saveExpense, child: const Text('Guardar')),
    ],
  );

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    final Expense expense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      tripId: widget.trip.id,
      category: _selectedCategory,
      amount: double.parse(_amountController.text),
      description: _descriptionController.text,
      date: _selectedDate,
      isEstimated: false,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    try {
      await ref.read(tripActionsProvider).addExpense(expense);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gasto agregado correctamente')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al agregar gasto: $e'), backgroundColor: Colors.red));
      }
    }
  }
}
