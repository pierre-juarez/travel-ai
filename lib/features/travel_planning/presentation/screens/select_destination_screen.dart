import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SelectDestinationScreen extends StatefulWidget {
  const SelectDestinationScreen({super.key});

  @override
  State<SelectDestinationScreen> createState() => _SelectDestinationScreenState();
}

class _SelectDestinationScreenState extends State<SelectDestinationScreen> {
  bool _isInPeru = true;
  String? _selectedDestination;
  final TextEditingController _customDestinationController = TextEditingController();

  @override
  void dispose() {
    _customDestinationController.dispose();
    super.dispose();
  }

  void _surpriseMe() {}

  void _next() {
    const String destination = 'Trux';
    context.push('/travel-details', extra: <String, String>{'destination': destination});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Seleccionar Destino')),
    body: SafeArea(
      child: Padding(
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
                    Text('Ubicación del destino', style: Theme.of(context).textTheme.titleMedium),
                    RadioListTile<bool>(
                      title: const Text('Dentro de Perú'),
                      value: true,
                      groupValue: _isInPeru,
                      onChanged: (bool? value) {
                        setState(() {
                          _isInPeru = value!;
                          _selectedDestination = null;
                        });
                      },
                    ),
                    RadioListTile<bool>(
                      title: const Text('Fuera de Perú'),
                      value: false,
                      groupValue: _isInPeru,
                      onChanged: (bool? value) {
                        setState(() {
                          _isInPeru = value!;
                          _selectedDestination = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isInPeru) ...<Widget>[
              ElevatedButton.icon(
                onPressed: _surpriseMe,
                icon: const Icon(Icons.shuffle),
                label: const Text('Sorpréndeme'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Destinos en Perú', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      const Wrap(spacing: 8, runSpacing: 8, children: <Widget>[]),
                    ],
                  ),
                ),
              ),
            ] else ...<Widget>[
              TextField(
                controller: _customDestinationController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del destino',
                  hintText: 'Ej: París, Tokyo, Nueva York',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const Spacer(),
            ElevatedButton(
              onPressed: _next,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
              child: const Text('Siguiente'),
            ),
          ],
        ),
      ),
    ),
  );
}
