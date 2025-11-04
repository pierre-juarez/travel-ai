import 'dart:math';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:roulette/roulette.dart' as roulette;

class SelectDestinationScreen extends StatefulWidget {
  const SelectDestinationScreen({super.key});

  @override
  State<SelectDestinationScreen> createState() => _SelectDestinationScreenState();
}

class _SelectDestinationScreenState extends State<SelectDestinationScreen> with SingleTickerProviderStateMixin {
  bool _isInPeru = true;
  String? _selectedDestination;
  final TextEditingController _customDestinationController = TextEditingController();

  // Destinos populares de Perú
  final List<Map<String, dynamic>> _popularDestinations = <Map<String, dynamic>>[
    <String, dynamic>{'name': 'Cusco', 'icon': '🏔️'},
    <String, dynamic>{'name': 'Arequipa', 'icon': '🌋'},
    <String, dynamic>{'name': 'Iquitos', 'icon': '🌴'},
    <String, dynamic>{'name': 'Máncora', 'icon': '🏖️'},
    <String, dynamic>{'name': 'Tarapoto', 'icon': '🦜'},
    <String, dynamic>{'name': 'Huaraz', 'icon': '⛰️'},
    <String, dynamic>{'name': 'Puno', 'icon': '🛶'},
    <String, dynamic>{'name': 'Trujillo', 'icon': '🏛️'},
  ];

  // Todos los destinos de Perú (populares + adicionales)
  final List<Map<String, dynamic>> _allPeruDestinations = <Map<String, dynamic>>[
    // Populares
    <String, dynamic>{'name': 'Cusco', 'icon': '🏔️', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Arequipa', 'icon': '🌋', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Iquitos', 'icon': '🌴', 'region': 'Selva'},
    <String, dynamic>{'name': 'Máncora', 'icon': '🏖️', 'region': 'Costa'},
    <String, dynamic>{'name': 'Tarapoto', 'icon': '🦜', 'region': 'Selva'},
    <String, dynamic>{'name': 'Huaraz', 'icon': '⛰️', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Puno', 'icon': '🛶', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Trujillo', 'icon': '🏛️', 'region': 'Costa'},
    // Adicionales
    <String, dynamic>{'name': 'Piura', 'icon': '☀️', 'region': 'Costa'},
    <String, dynamic>{'name': 'Ayacucho', 'icon': '⛪', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Cajamarca', 'icon': '🐄', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Chiclayo', 'icon': '🍲', 'region': 'Costa'},
    <String, dynamic>{'name': 'Paracas', 'icon': '🦭', 'region': 'Costa'},
    <String, dynamic>{'name': 'Nazca', 'icon': '✈️', 'region': 'Costa'},
    <String, dynamic>{'name': 'Huancayo', 'icon': '🎭', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Tumbes', 'icon': '🐢', 'region': 'Costa'},
    <String, dynamic>{'name': 'Chachapoyas', 'icon': '💧', 'region': 'Selva'},
    <String, dynamic>{'name': 'Huánuco', 'icon': '🌿', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Ica', 'icon': '🍷', 'region': 'Costa'},
    <String, dynamic>{'name': 'Lambayeque', 'icon': '👑', 'region': 'Costa'},
    <String, dynamic>{'name': 'Oxapampa', 'icon': '☕', 'region': 'Selva'},
    <String, dynamic>{'name': 'Moquegua', 'icon': '🍇', 'region': 'Sierra'},
    <String, dynamic>{'name': 'Tacna', 'icon': '🏜️', 'region': 'Costa'},
    <String, dynamic>{'name': 'Pucallpa', 'icon': '🌊', 'region': 'Selva'},
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _customDestinationController.dispose();
    super.dispose();
  }

  Future<void> _surpriseMe() async {
    // Mostrar diálogo de sorteo
    final Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => _RouletteDialog(destinations: _allPeruDestinations),
    );

    if (result != null && mounted) {
      setState(() {
        _selectedDestination = result['name'] as String;
      });

      // Mostrar resultado con animación
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: <Widget>[
                Text(result['icon'] as String, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('¡${result['name']}!', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Región: ${result['region']} • ¡Gran elección! 🎉', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green.shade700,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showInternationalComingSoon() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        icon: Icon(Icons.construction, size: 48, color: Theme.of(context).colorScheme.primary),
        title: const Text('Próximamente'),
        content: const Text(
          '¡Estamos trabajando en destinos internacionales!\n\n'
          'Por ahora, puedes explorar los increíbles destinos que Perú tiene para ofrecerte. 🇵🇪',
          textAlign: TextAlign.center,
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _isInPeru = true;
              });
            },
            child: const Text('Ver destinos en Perú'),
          ),
        ],
      ),
    );
  }

  void _next() {
    if (!_isInPeru) {
      _showInternationalComingSoon();
      return;
    }

    final String? destination = _selectedDestination;

    if (destination == null || destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Por favor selecciona un destino'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.pushNamed('travel-details', extra: destination);
  }

  @override
  Widget build(BuildContext context) {
    final bool canContinue = _isInPeru && _selectedDestination != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Seleccionar Destino'), elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Encabezado
              FadeInDown(
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.travel_explore, size: 40, color: Theme.of(context).colorScheme.onPrimaryContainer),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '¿A dónde viajarás?',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Selecciona tu próximo destino',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onPrimaryContainer),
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

              // Selector de ubicación
              FadeInUp(
                delay: const Duration(milliseconds: 100),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Ubicación del destino',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: <Widget>[
                              RadioListTile<bool>(
                                title: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[Text('🇵🇪'), SizedBox(width: 8), Text('Dentro de Perú')],
                                ),
                                value: true,
                                groupValue: _isInPeru,
                                onChanged: (bool? value) {
                                  setState(() {
                                    _isInPeru = value!;
                                    _selectedDestination = null;
                                  });
                                },
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              RadioListTile<bool>(
                                title: Wrap(
                                  spacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    const Text('🌎'),
                                    const Text('Fuera de Perú'),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.orange.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Próximamente',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.orange.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                value: false,
                                groupValue: _isInPeru,
                                onChanged: (bool? value) {
                                  _showInternationalComingSoon();
                                },
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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

              // Contenido de Perú
              if (_isInPeru) ...<Widget>[
                // Botón Sorpréndeme
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          Theme.of(context).colorScheme.secondary,
                          Theme.of(context).colorScheme.secondary.withOpacity(0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _surpriseMe,
                      icon: const Icon(Icons.casino, size: 28),
                      label: const Text('🎲 Sorpréndeme', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.transparent,
                        foregroundColor: Theme.of(context).colorScheme.onSecondary,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Destinos populares
                FadeInUp(
                  delay: const Duration(milliseconds: 300),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(Icons.star, color: Colors.amber.shade700, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Destinos populares',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _popularDestinations.map((Map<String, dynamic> dest) {
                              final bool isSelected = _selectedDestination == dest['name'];
                              return ElasticIn(
                                delay: Duration(milliseconds: 50 * _popularDestinations.indexOf(dest)),
                                child: FilterChip(
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(dest['icon'] as String, style: const TextStyle(fontSize: 18)),
                                      const SizedBox(width: 6),
                                      Text(dest['name'] as String),
                                    ],
                                  ),
                                  selected: isSelected,
                                  onSelected: (bool selected) {
                                    setState(() {
                                      _selectedDestination = selected ? dest['name'] as String : null;
                                    });
                                  },
                                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                                  checkmarkColor: Theme.of(context).colorScheme.primary,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Todos los destinos
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Card(
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        leading: const Icon(Icons.place),
                        title: Text(
                          'Todos los destinos de Perú',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('${_allPeruDestinations.length} destinos disponibles'),
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // Costa
                                _buildRegionSection(
                                  context,
                                  'Costa 🏖️',
                                  _allPeruDestinations.where((Map<String, dynamic> d) => d['region'] == 'Costa').toList(),
                                ),
                                const SizedBox(height: 16),
                                // Sierra
                                _buildRegionSection(
                                  context,
                                  'Sierra ⛰️',
                                  _allPeruDestinations.where((Map<String, dynamic> d) => d['region'] == 'Sierra').toList(),
                                ),
                                const SizedBox(height: 16),
                                // Selva
                                _buildRegionSection(
                                  context,
                                  'Selva 🌴',
                                  _allPeruDestinations.where((Map<String, dynamic> d) => d['region'] == 'Selva').toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Destino selecionado
                if (_selectedDestination != null)
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Container(
                      margin: const EdgeInsets.only(top: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: <Color>[
                            Color(0xFF8E24AA), // violeta intenso
                            Color(0xFF5E35B1), // púrpura oscuro con más presencia
                            Color(0xFF3949AB), // toque azul
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Theme.of(context).colorScheme.primary.withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: <Widget>[
                          // Icono grande de fondo (emoji destino)
                          Positioned(
                            right: 12,
                            bottom: 8,
                            child: Opacity(
                              opacity: 0.15,
                              child: Text(
                                _allPeruDestinations.firstWhere(
                                      (Map<String, dynamic> d) => d['name'] == _selectedDestination,
                                      orElse: () => <String, dynamic>{'icon': '❓'},
                                    )['icon']
                                    as String,
                                style: const TextStyle(fontSize: 72),
                              ),
                            ),
                          ),

                          // Contenido principal
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            child: Row(
                              children: <Widget>[
                                // Pequeño pin de ubicación animado
                                TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.easeOutBack,
                                  tween: Tween(begin: 0, end: 1),
                                  builder: (BuildContext context, double value, Widget? child) => Transform.scale(
                                    scale: value,
                                    child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 40),
                                  ),
                                ),
                                const SizedBox(width: 16),

                                // Info del destino
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        _selectedDestination!,
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: <Widget>[
                                          const Icon(Icons.landscape_rounded, size: 16, color: Colors.white70),
                                          const SizedBox(width: 6),
                                          Text(
                                            _allPeruDestinations
                                                .firstWhere(
                                                  (Map<String, dynamic> d) => d['name'] == _selectedDestination,
                                                  orElse: () => <String, dynamic>{'region': 'Desconocida'},
                                                )['region']
                                                .toString(),
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Check animado
                                TweenAnimationBuilder<double>(
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeOutBack,
                                  tween: Tween(begin: 0, end: 1),
                                  builder: (BuildContext context, double value, Widget? child) => Transform.scale(
                                    scale: value,
                                    child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 32),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],

              const SizedBox(height: 24),

              // Botón Siguiente
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: FilledButton.icon(
                  onPressed: canContinue ? _next : null,
                  icon: Icon(canContinue ? Icons.arrow_forward : Icons.lock),
                  label: Text(canContinue ? 'Siguiente' : 'Selecciona un destino'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    backgroundColor: canContinue ? null : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRegionSection(BuildContext context, String title, List<Map<String, dynamic>> destinations) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: destinations.map((Map<String, dynamic> dest) {
          final bool isSelected = _selectedDestination == dest['name'];
          return FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(dest['icon'] as String, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 4),
                Text(dest['name'] as String, style: const TextStyle(fontSize: 13)),
              ],
            ),
            selected: isSelected,
            onSelected: (bool selected) {
              setState(() {
                _selectedDestination = selected ? dest['name'] as String : null;
              });
            },
            selectedColor: Theme.of(context).colorScheme.primaryContainer,
            checkmarkColor: Theme.of(context).colorScheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          );
        }).toList(),
      ),
    ],
  );
}

// Diálogo de ruleta
class _RouletteDialog extends StatefulWidget {
  const _RouletteDialog({required this.destinations});

  final List<Map<String, dynamic>> destinations;

  @override
  State<_RouletteDialog> createState() => _RouletteDialogState();
}

class _RouletteDialogState extends State<_RouletteDialog> with SingleTickerProviderStateMixin {
  late final roulette.RouletteController _controller;
  late final roulette.RouletteGroup _group;
  Map<String, dynamic>? _selectedDestination;
  bool _isSpinning = false;

  @override
  void initState() {
    super.initState();

    // Crear el grupo de la ruleta (uniforme)
    _group = roulette.RouletteGroup.uniform(
      widget.destinations.length,
      colorBuilder: (int index) {
        final region = widget.destinations[index]['region'];
        switch (region) {
          case 'Costa':
            return Colors.blueAccent.shade200;
          case 'Sierra':
            return Colors.green.shade400;
          case 'Selva':
            return Colors.orange.shade400;
          default:
            return Colors.grey.shade400;
        }
      },
      textBuilder: (int index) {
        final Map<String, dynamic> dest = widget.destinations[index];
        return '${dest['icon']} ${dest['name']}';
      },
      textStyleBuilder: (_) => const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
    );

    _controller = roulette.RouletteController();
  }

  Future<void> _spinRoulette() async {
    if (_isSpinning) return; // Evita múltiples giros
    setState(() => _isSpinning = true);

    final Random random = Random();
    final int index = random.nextInt(widget.destinations.length);
    final double offset = random.nextDouble();

    await _controller.rollTo(index, offset: offset, duration: const Duration(seconds: 5));

    if (!mounted) return;

    final Map<String, dynamic> winner = widget.destinations[index];
    setState(() => _selectedDestination = winner);

    // Espera 2 segundos para mostrar el resultado y luego cerrar
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) Navigator.of(context).pop(winner);
  }

  @override
  Widget build(BuildContext context) => Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            '🎯 Ruleta de destinos',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 12),
          Center(
            child: SizedBox(
              height: 300,
              child: roulette.Roulette(
                controller: _controller,
                group: _group,
                style: roulette.RouletteStyle(
                  dividerColor: Colors.white,
                  dividerThickness: 2,
                  centerStickSizePercent: 0.08,
                  centerStickerColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Resultado actual
          if (_selectedDestination != null)
            FadeInUp(
              child: Column(
                children: <Widget>[
                  Text(_selectedDestination!['icon'] as String, style: const TextStyle(fontSize: 40)),
                  const SizedBox(height: 4),
                  Text(
                    _selectedDestination!['name'] as String,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  Text(_selectedDestination!['region'] as String, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 12),
                  const Text('🎉 ¡Destino seleccionado!', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: _isSpinning ? null : _spinRoulette,
              icon: const Icon(Icons.casino),
              label: Text(_isSpinning ? 'Girando...' : 'Girar ruleta'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
        ],
      ),
    ),
  );
}
