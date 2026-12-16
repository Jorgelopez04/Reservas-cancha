import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'config/config.dart';
import 'core/api/cliente_api.dart';
import 'demo/api_demo.dart';
import 'demo/barra_demo.dart';
import 'estado/providers.dart';
import 'estado/tema_preferido.dart';

/// Modo demo: la app completa con datos de muestra, sin Supabase ni API.
/// Para revisar el diseño y mostrar el proyecto (también se publica en
/// GitHub Pages):
///
///     flutter run -d chrome -t lib/main_demo.dart
///
/// Una barra arriba deja cambiar de rol. Con `?rol=coordinador` o `?rol=admin`
/// en la dirección arranca con ese rol, y con `?entrar`, sin sesión, en la
/// pantalla de entrar.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO');
  final modoTema = await cargarModoTema();
  final parametros = Uri.base.queryParameters;
  final rol = parametros['rol'];
  runApp(
    DemoReservas(
      modoTema: modoTema,
      rolInicial: rolesDemo.containsKey(rol) ? rol! : 'cliente',
      sinSesion: parametros.containsKey('entrar'),
    ),
  );
}

/// La app con la API falsa del rol elegido. Cambiar de rol arma todo de
/// nuevo (estado, rutas y datos), como si entrara otra persona.
class DemoReservas extends StatefulWidget {
  const DemoReservas({
    super.key,
    required this.modoTema,
    required this.rolInicial,
    required this.sinSesion,
  });

  final ThemeMode modoTema;
  final String rolInicial;
  final bool sinSesion;

  @override
  State<DemoReservas> createState() => _DemoReservasState();
}

class _DemoReservasState extends State<DemoReservas> {
  late String _rol = widget.rolInicial;
  late bool _sinSesion = widget.sinSesion;
  late ApiDemo _api = ApiDemo(rol: _rol);

  void _cambiarRol(String rol) => setState(() {
    _rol = rol;
    _sinSesion = false;
    _api = ApiDemo(rol: rol);
  });

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_rol),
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
          (ref) => Stream.value(_sinSesion ? null : sesionDemo()),
        ),
        clienteApiProvider.overrideWithValue(
          ClienteApi(
            urlBase: 'https://demo.invalid/api',
            token: () => 'demo',
            dio: _api.dio,
            dioSubidas: _api.dio,
          ),
        ),
        modoTemaInicialProvider.overrideWithValue(widget.modoTema),
      ],
      child: AppReservas(
        envoltura: (context, pantalla) => BarraDemo(
          rol: _rol,
          alCambiarRol: _cambiarRol,
          child: pantalla ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
