import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../componentes/deportes.dart';
import '../config/config.dart';
import '../core/api/cliente_api.dart';
import '../core/formato.dart';
import '../datos/modelos/modelos.dart';
import '../datos/repositorios/repositorios.dart';
import 'seleccion.dart';

// ---------------------------------------------------------------
// Infraestructura (se reemplaza en main.dart y en las pruebas)
// ---------------------------------------------------------------

final configProvider = Provider<Config>(
  (ref) => throw UnimplementedError('Se define en main.dart'),
);

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// La sesión actual; cambia al entrar, salir o renovar el token.
final sesionProvider = StreamProvider<Session?>((ref) async* {
  final auth = ref.watch(supabaseProvider).auth;
  yield auth.currentSession;
  yield* auth.onAuthStateChange.map((cambio) => cambio.session);
});

final clienteApiProvider = Provider<ClienteApi>((ref) {
  final auth = ref.watch(supabaseProvider).auth;
  return ClienteApi(
    urlBase: ref.watch(configProvider).apiUrl,
    token: () => auth.currentSession?.accessToken,
  );
});

final catalogoProvider = Provider(
  (ref) => CatalogoRepositorio(ref.watch(clienteApiProvider)),
);
final reservasRepositorioProvider = Provider(
  (ref) => ReservasRepositorio(ref.watch(clienteApiProvider)),
);
final pagosRepositorioProvider = Provider(
  (ref) => PagosRepositorio(ref.watch(clienteApiProvider)),
);
final deudasRepositorioProvider = Provider(
  (ref) => DeudasRepositorio(ref.watch(clienteApiProvider)),
);

// ---------------------------------------------------------------
// Datos
// ---------------------------------------------------------------

/// El usuario de la sesión. Se vuelve a pedir al cambiar de cuenta.
final perfilProvider = FutureProvider<Perfil>((ref) async {
  final sesion = await ref.watch(sesionProvider.future);
  if (sesion == null) throw StateError('Sin sesión');
  return ref.watch(catalogoProvider).yo();
});

final sedeProvider = FutureProvider<Sede>(
  (ref) => ref.watch(catalogoProvider).sede(),
);

final tarifasProvider = FutureProvider<List<Tarifa>>(
  (ref) => ref.watch(catalogoProvider).tarifas(),
);

/// Deportes con canchas en la sede: los demás no se ofrecen.
final deportesConCanchasProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(catalogoProvider).deportesConCanchas(),
);

/// Los deportes que se ofrecen: los que tienen canchas activas. Mientras
/// carga, si falla o si la sede aún no tiene ninguna cancha, se ofrecen
/// todos (la grilla dirá entonces que no hay canchas).
final deportesOfrecidosProvider = Provider<List<Deporte>>((ref) {
  final conCanchas = ref.watch(deportesConCanchasProvider).value;
  final ofrecidos = [
    for (final d in Deporte.values)
      if (conCanchas?.contains(d.codigo) ?? true) d,
  ];
  return ofrecidos.isEmpty ? Deporte.values : ofrecidos;
});

/// Las disciplinas ofrecidas, cada una con sus modalidades: Fútbol agrupa
/// Fútbol 5, 7 y 11.
final disciplinasProvider = Provider<Map<Trazado, List<Deporte>>>((ref) {
  final disciplinas = <Trazado, List<Deporte>>{};
  for (final d in ref.watch(deportesOfrecidosProvider)) {
    (disciplinas[d.trazado] ??= []).add(d);
  }
  return disciplinas;
});

final alquileresProvider = FutureProvider<List<Alquiler>>(
  (ref) => ref.watch(catalogoProvider).alquileres(),
);

typedef ConsultaDisponibilidad = ({String fecha, String tipo});

final disponibilidadProvider = FutureProvider.autoDispose
    .family<Disponibilidad, ConsultaDisponibilidad>(
      (ref, consulta) => ref
          .watch(catalogoProvider)
          .disponibilidad(fecha: consulta.fecha, tipo: consulta.tipo),
    );

final misReservasProvider = FutureProvider<List<Reserva>>(
  (ref) => ref.watch(reservasRepositorioProvider).mias(),
);

final misDeudasProvider = FutureProvider<List<Deuda>>(
  (ref) => ref.watch(deudasRepositorioProvider).mias(),
);

/// La próxima reserva vigente (la que abre la pantalla de inicio).
final proximaReservaProvider = Provider<AsyncValue<Reserva?>>((ref) {
  return ref.watch(misReservasProvider).whenData((lista) {
    final ahora = DateTime.now();
    final vigentes =
        lista.where((r) => r.vigente && r.fin.isAfter(ahora)).toList()
          ..sort((a, b) => a.inicio.compareTo(b.inicio));
    return vigentes.firstOrNull;
  });
});

/// Deudas sin pagar.
final deudasAbiertasProvider = Provider<List<Deuda>>((ref) {
  final deudas = ref.watch(misDeudasProvider).value ?? const [];
  return deudas.where((d) => d.estado != EstadoDeuda.pagada).toList();
});

// ---------------------------------------------------------------
// Estado de la pantalla de reservar
// ---------------------------------------------------------------

class DiaElegido extends Notifier<DateTime> {
  @override
  DateTime build() => hoySede();

  void elegir(DateTime dia) => state = dia;
}

final diaElegidoProvider = NotifierProvider<DiaElegido, DateTime>(
  DiaElegido.new,
);

class DeporteElegido extends Notifier<String> {
  @override
  String build() => 'futbol_5';

  void elegir(String codigo) => state = codigo;

  /// Elige una disciplina: si el deporte actual ya es una de sus
  /// modalidades se queda, si no se pasa a la primera.
  void elegirDisciplina(List<Deporte> modalidades) {
    if (modalidades.isEmpty) return;
    if (!modalidades.any((d) => d.codigo == state)) {
      state = modalidades.first.codigo;
    }
  }
}

final deporteElegidoProvider = NotifierProvider<DeporteElegido, String>(
  DeporteElegido.new,
);

/// Los turnos marcados en la grilla. Se borran al cambiar de día o deporte.
class SeleccionTurnos extends Notifier<Seleccion?> {
  @override
  Seleccion? build() {
    ref.watch(diaElegidoProvider);
    ref.watch(deporteElegidoProvider);
    return null;
  }

  void tocar(CanchaDisponible cancha, int indice) =>
      state = Seleccion.tocar(state, cancha, indice);

  void arrastrar(CanchaDisponible cancha, int inicio, int fin) =>
      state = Seleccion.arrastrar(cancha, inicio, fin) ?? state;

  void limpiar() => state = null;
}

final seleccionProvider = NotifierProvider<SeleccionTurnos, Seleccion?>(
  SeleccionTurnos.new,
);

/// Implementos elegidos: código → cantidad.
class AlquileresElegidos extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() {
    ref.watch(seleccionProvider.select((s) => s == null));
    return const {};
  }

  void cambiar(String codigo, int cantidad) =>
      state = {...state, codigo: cantidad.clamp(0, 20)};
}

final alquileresElegidosProvider =
    NotifierProvider<AlquileresElegidos, Map<String, int>>(
      AlquileresElegidos.new,
    );
