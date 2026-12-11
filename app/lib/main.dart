import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/config.dart';
import 'estado/providers.dart';
import 'estado/tema_preferido.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = Config.desdeEntorno();
  await initializeDateFormatting('es_CO');
  final modoTema = await cargarModoTema();
  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
  );
  runApp(
    ProviderScope(
      overrides: [
        configProvider.overrideWithValue(config),
        modoTemaInicialProvider.overrideWithValue(modoTema),
      ],
      child: const AppReservas(),
    ),
  );
}
