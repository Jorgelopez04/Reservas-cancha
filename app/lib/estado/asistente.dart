import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/error_api.dart';
import '../datos/modelos/asistente.dart';
import '../datos/repositorios/repositorios.dart';
import 'providers.dart';

final asistenteRepositorioProvider = Provider(
  (ref) => AsistenteRepositorio(ref.watch(clienteApiProvider)),
);

/// Una línea del chat: lo que escribió el cliente o lo que respondió el
/// asistente, con sus propuestas.
class LineaChat {
  const LineaChat.cliente(this.texto) : deCliente = true, propuestas = const [];

  const LineaChat.asistente(this.texto, this.propuestas) : deCliente = false;

  final bool deCliente;
  final String texto;
  final List<Propuesta> propuestas;
}

class EstadoChat {
  const EstadoChat({
    this.lineas = const [],
    this.conversacionId,
    this.esperando = false,
    this.apartadas = const {},
  });

  final List<LineaChat> lineas;
  final String? conversacionId;

  /// El asistente está respondiendo.
  final bool esperando;

  /// Propuestas de reserva ya apartadas: id de la propuesta → id de la
  /// reserva.
  final Map<String, String> apartadas;

  EstadoChat copiar({
    List<LineaChat>? lineas,
    String? conversacionId,
    bool? esperando,
    Map<String, String>? apartadas,
  }) => EstadoChat(
    lineas: lineas ?? this.lineas,
    conversacionId: conversacionId ?? this.conversacionId,
    esperando: esperando ?? this.esperando,
    apartadas: apartadas ?? this.apartadas,
  );
}

/// La conversación con el asistente. Vive mientras la app está abierta (se
/// conserva al cambiar de pestaña); "Nueva conversación" la reinicia.
class ChatAsistente extends Notifier<EstadoChat> {
  @override
  EstadoChat build() {
    // Otra sesión, otra conversación.
    ref.watch(sesionProvider.select((s) => s.value?.user.id));
    return const EstadoChat();
  }

  /// Envía un mensaje. Si falla, lo quita del chat y lanza el error para
  /// que la pantalla lo muestre y devuelva el texto al campo.
  Future<void> enviar(String texto) async {
    final limpio = texto.trim();
    if (limpio.isEmpty || state.esperando) return;
    final antes = state;
    state = state.copiar(
      lineas: [...state.lineas, LineaChat.cliente(limpio)],
      esperando: true,
    );
    try {
      final r = await ref
          .read(asistenteRepositorioProvider)
          .enviar(limpio, conversacionId: antes.conversacionId);
      state = state.copiar(
        conversacionId: r.conversacionId,
        esperando: false,
        lineas: [
          ...state.lineas,
          LineaChat.asistente(r.respuesta, r.propuestas),
        ],
      );
    } on Object catch (error) {
      state = antes;
      throw ErrorApi.desde(error);
    }
  }

  void marcarApartada(String propuestaId, String reservaId) => state = state
      .copiar(apartadas: {...state.apartadas, propuestaId: reservaId});

  void reiniciar() => state = const EstadoChat();
}

final chatAsistenteProvider = NotifierProvider<ChatAsistente, EstadoChat>(
  ChatAsistente.new,
);
