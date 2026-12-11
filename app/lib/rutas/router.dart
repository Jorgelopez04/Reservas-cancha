import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../estado/providers.dart';
import '../pantallas/cuenta/pantalla_cuenta.dart';
import '../pantallas/entrar/pantalla_entrar.dart';
import '../pantallas/inicio/pantalla_inicio.dart';
import '../pantallas/marco.dart';
import '../pantallas/pago/pantalla_resultado_pago.dart';
import '../pantallas/reservar/pantalla_reservar.dart';
import '../pantallas/reservas/pantalla_detalle_reserva.dart';
import '../pantallas/reservas/pantalla_reservas.dart';

/// Avisa al router cuando cambia la sesión, para volver a decidir a dónde va.
class _AvisoDeSesion extends ChangeNotifier {
  _AvisoDeSesion(Ref ref) {
    ref.listen(sesionProvider, (_, _) => notifyListeners());
  }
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
      if (conSesion && enEntrar) return '/inicio';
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
        ],
      ),
    ],
  );
});
