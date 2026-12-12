import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../datos/modelos/modelos.dart';
import '../estado/providers.dart';
import '../pantallas/gestion/pantalla_agenda.dart';
import '../pantallas/gestion/pantalla_cobros.dart';
import '../pantallas/gestion/pantalla_danos.dart';
import '../pantallas/gestion/pantalla_sede.dart';
import '../pantallas/gestion/sede_canchas.dart';
import '../pantallas/gestion/sede_festivos.dart';
import '../pantallas/gestion/sede_precios.dart';
import '../pantallas/gestion/sede_usuarios.dart';
import '../pantallas/asistente/pantalla_asistente.dart';
import '../pantallas/cuenta/pantalla_cuenta.dart';
import '../pantallas/entrar/pantalla_entrar.dart';
import '../pantallas/inicio/pantalla_inicio.dart';
import '../pantallas/marco.dart';
import '../pantallas/pago/pantalla_resultado_pago.dart';
import '../pantallas/reservar/pantalla_reservar.dart';
import '../pantallas/reservas/pantalla_detalle_reserva.dart';
import '../pantallas/reservas/pantalla_reservas.dart';

/// Avisa al router cuando cambia la sesión o el perfil (el rol), para
/// volver a decidir a dónde va.
class _AvisoDeSesion extends ChangeNotifier {
  _AvisoDeSesion(Ref ref) {
    ref
      ..listen(sesionProvider, (_, _) => notifyListeners())
      ..listen(perfilProvider, (_, _) => notifyListeners());
  }
}

/// A dónde va cada rol si abre una ruta que no es suya.
String? _redireccionPorRol(Rol rol, String ruta) {
  final destinos = destinosDe(rol);
  final suya = destinos.any(
    (d) => ruta == d.rama.ruta || ruta.startsWith('${d.rama.ruta}/'),
  );
  return suya ? null : destinos.first.rama.ruta;
}

final routerProvider = Provider<GoRouter>((ref) {
  final aviso = _AvisoDeSesion(ref);
  ref.onDispose(aviso.dispose);

  return GoRouter(
    initialLocation: '/inicio',
    refreshListenable: aviso,
    redirect: (context, estado) {
      final sesion = ref.read(sesionProvider);
      if (sesion.isLoading) return null;
      final conSesion = sesion.value != null;
      final enEntrar = estado.matchedLocation == '/entrar';
      if (!conSesion && !enEntrar) return '/entrar';
      // El rol decide las pantallas; mientras el perfil carga, no se mueve.
      final perfil = conSesion ? ref.read(perfilProvider).value : null;
      final inicio = perfil == null
          ? '/inicio'
          : destinosDe(perfil.rol).first.rama.ruta;
      if (conSesion && enEntrar) return inicio;
      if (perfil != null && !estado.matchedLocation.startsWith('/pago')) {
        return _redireccionPorRol(perfil.rol, estado.matchedLocation);
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/entrar',
        pageBuilder: (context, estado) =>
            const NoTransitionPage(child: PantallaEntrar()),
      ),
      // Wompi vuelve aquí al terminar el pago (PAGOS_URL_RETORNO).
      GoRoute(
        path: '/pago/resultado',
        builder: (context, estado) => const PantallaResultadoPago(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, estado, navegacion) => Marco(navegacion: navegacion),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inicio',
                builder: (context, estado) => const PantallaInicio(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservar',
                builder: (context, estado) => const PantallaReservar(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reservas',
                builder: (context, estado) => const PantallaReservas(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, estado) => PantallaDetalleReserva(
                      id: estado.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cuenta',
                builder: (context, estado) => const PantallaCuenta(),
              ),
            ],
          ),
          // Coordinación y administración (el orden sigue a [Rama]).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/agenda',
                builder: (context, estado) => const PantallaAgenda(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/danos',
                builder: (context, estado) => const PantallaDanos(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, estado) =>
                        PantallaDetalleDano(id: estado.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/gestion',
                builder: (context, estado) => const PantallaSede(),
                routes: [
                  GoRoute(
                    path: 'canchas',
                    builder: (context, estado) => const PantallaCanchas(),
                  ),
                  GoRoute(
                    path: 'precios',
                    builder: (context, estado) => const PantallaPrecios(),
                  ),
                  GoRoute(
                    path: 'festivos',
                    builder: (context, estado) => const PantallaFestivos(),
                  ),
                  GoRoute(
                    path: 'usuarios',
                    builder: (context, estado) => const PantallaUsuarios(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cobros',
                builder: (context, estado) => const PantallaCobros(),
                routes: [
                  GoRoute(
                    path: 'danos/:id',
                    builder: (context, estado) =>
                        PantallaDetalleDano(id: estado.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          // Cliente: el asistente de IA.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/asistente',
                builder: (context, estado) => const PantallaAsistente(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
