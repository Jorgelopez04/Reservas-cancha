import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/config.dart';
import 'core/api/cliente_api.dart';
import 'demo/api_demo.dart';
import 'estado/providers.dart';
import 'estado/tema_preferido.dart';

/// Modo demo: la app completa con datos de muestra, sin Supabase ni API.
/// Para revisar el diseño y mostrar el proyecto:
///
///     flutter run -d chrome -t lib/main_demo.dart
///
/// Con `?entrar` en la dirección arranca sin sesión, en la pantalla de entrar.
/// Con `?rol=coordinador` o `?rol=admin` entra con ese rol.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO');
  final modoTema = await cargarModoTema();
  final sinSesion = Uri.base.queryParameters.containsKey('entrar');
  final api = ApiDemo(rol: Uri.base.queryParameters['rol'] ?? 'cliente');
  runApp(
    ProviderScope(
      overrides: [
        configProvider.overrideWithValue(
          const Config(
            supabaseUrl: 'https://demo.invalid',
            supabasePublishableKey: 'sb_publishable_demo',
            apiUrl: 'https://demo.invalid/api',
          ),
        ),
        supabaseProvider.overrideWithValue(
          SupabaseClient(
            'https://demo.invalid',
            'sb_publishable_demo',
            authOptions: const AuthClientOptions(autoRefreshToken: false),
          ),
        ),
        sesionProvider.overrideWith(
          (ref) => Stream.value(sinSesion ? null : sesionDemo()),
        ),
        clienteApiProvider.overrideWithValue(
          ClienteApi(
            urlBase: 'https://demo.invalid/api',
            token: () => 'demo',
            dio: api.dio,
            dioSubidas: api.dio,
          ),
        ),
        modoTemaInicialProvider.overrideWithValue(modoTema),
      ],
      child: const AppReservas(),
    ),
  );
}
