import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/formato.dart';
import '../datos/modelos/gestion.dart';
import '../datos/modelos/modelos.dart';
import '../datos/repositorios/gestion_repositorio.dart';
import 'providers.dart';

// Estado de las pantallas de coordinación y administración.

final agendaRepositorioProvider = Provider(
  (ref) => AgendaRepositorio(ref.watch(clienteApiProvider)),
);
final danosRepositorioProvider = Provider(
  (ref) => DanosRepositorio(ref.watch(clienteApiProvider)),
);
final cobrosRepositorioProvider = Provider(
  (ref) => CobrosRepositorio(ref.watch(clienteApiProvider)),
);
final sedeRepositorioProvider = Provider(
  (ref) => SedeRepositorio(ref.watch(clienteApiProvider)),
);

/// Lo que puede hacer el usuario de la sesión, según los permisos que
/// devuelve la API. Mientras carga no puede nada.
final permisosProvider = Provider<Set<String>>(
  (ref) => {...?ref.watch(perfilProvider).value?.permisos},
);

// ---------------------------------------------------------------
// Agenda
// ---------------------------------------------------------------

class DiaAgenda extends Notifier<DateTime> {
  @override
  DateTime build() => hoySede();

  void elegir(DateTime dia) => state = dia;
}

final diaAgendaProvider = NotifierProvider<DiaAgenda, DateTime>(DiaAgenda.new);

final agendaProvider = FutureProvider.autoDispose.family<Agenda, String>(
  (ref, fecha) => ref.watch(agendaRepositorioProvider).delDia(fecha),
);

// ---------------------------------------------------------------
// Daños y cobros
// ---------------------------------------------------------------

/// Los reportes que ve el usuario: el coordinador, los suyos; el admin,
/// todos (o los de un estado).
final reportesProvider = FutureProvider.autoDispose
    .family<List<ReporteDano>, EstadoReporteDano?>(
      (ref, estado) =>
          ref.watch(danosRepositorioProvider).listar(estado: estado),
    );

final reporteProvider = FutureProvider.autoDispose.family<ReporteDano, String>(
  (ref, id) => ref.watch(danosRepositorioProvider).obtener(id),
);

final deudasAdminProvider = FutureProvider.autoDispose<List<DeudaAdmin>>(
  (ref) => ref.watch(cobrosRepositorioProvider).deudas(),
);

final reembolsosProvider = FutureProvider.autoDispose<List<Reembolso>>(
  (ref) => ref.watch(cobrosRepositorioProvider).reembolsos(),
);

// ---------------------------------------------------------------
// Sede
// ---------------------------------------------------------------

final canchasAdminProvider = FutureProvider.autoDispose<List<Cancha>>(
  (ref) => ref.watch(sedeRepositorioProvider).canchas(),
);

final alquileresAdminProvider = FutureProvider.autoDispose<List<Alquiler>>(
  (ref) => ref.watch(sedeRepositorioProvider).alquileres(),
);

final festivosProvider = FutureProvider.autoDispose.family<List<Festivo>, int>(
  (ref, anio) => ref.watch(sedeRepositorioProvider).festivos(anio),
);

final usuariosProvider = FutureProvider.autoDispose
    .family<List<Usuario>, String>(
      (ref, buscar) => ref
          .watch(sedeRepositorioProvider)
          .usuarios(buscar: buscar.trim().length < 2 ? null : buscar.trim()),
    );

/// Después de cambiar la sede, los datos que dependen de ella se piden de
/// nuevo (la disponibilidad, los precios, las canchas ofrecidas).
void refrescarCatalogo(WidgetRef ref) {
  ref
    ..invalidate(sedeProvider)
    ..invalidate(tarifasProvider)
    ..invalidate(alquileresProvider)
    ..invalidate(deportesConCanchasProvider)
    ..invalidate(disponibilidadProvider)
    ..invalidate(canchasAdminProvider)
    ..invalidate(alquileresAdminProvider);
}

/// El rol del usuario, para la navegación. Cliente si aún no se sabe.
final rolProvider = Provider<Rol>(
  (ref) => ref.watch(perfilProvider).value?.rol ?? Rol.cliente,
);
