import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:travel_ai/config/env/env_config.dart';
import 'package:travel_ai/config/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializar configuraciones de entorno
  await EnvConfig().initEnvironment();
  // Inicializar Firebase
  await Firebase.initializeApp();
  // Inicializar formato de fechas en español
  await initializeDateFormatting('es_ES');
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(routerConfig: router);
  }
}
