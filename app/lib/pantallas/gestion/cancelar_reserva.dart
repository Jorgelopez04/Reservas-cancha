import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/gestion.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/gestion.dart';
import '../../estado/providers.dart';
import 'comunes.dart';

/// Motivos frecuentes: un toque los escribe en el campo.
const motivosFrecuentes = [
  'Lluvia fuerte en la sede',
  'Mantenimiento de la cancha',
  'Evento de la sede',
];

/// El admin cancela una reserva que aún no empieza. Siempre se devuelve
/// todo lo pagado y el cliente ve el motivo en la app y en su correo.
void abrirCancelarReserva(BuildContext context, ReservaAgenda reserva) {
  final cliente = reserva.cliente.nombre.isEmpty
      ? 'el cliente'
      : reserva.cliente.nombre;
  abrirHoja<void>(
    context,
    titulo: 'Cancelar la reserva',
    detalle:
        '${reserva.recurso.nombre} · ${reserva.hora} · $cliente. '
        '${reserva.estado == EstadoReserva.confirmada ? 'Se le devuelve todo lo que pagó.' : 'Aún no ha pagado: el turno queda libre.'}',
    contenido: (_) => _Formulario(reserva: reserva),
  );
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({required this.reserva});

  final ReservaAgenda reserva;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  final _formulario = GlobalKey<FormState>();
  final _motivo = TextEditingController();
  bool _cancelando = false;

  @override
  void dispose() {
    _motivo.dispose();
    super.dispose();
  }

  Future<void> _cancelar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _cancelando = true);
    try {
      await ref
          .read(agendaRepositorioProvider)
          .cancelar(widget.reserva.id, motivo: _motivo.text.trim());
      ref
        ..invalidate(agendaProvider)
        ..invalidate(reembolsosProvider)
        ..invalidate(disponibilidadProvider);
      if (!mounted) return;
      Navigator.pop(context);
      mostrarAviso(
        context,
        widget.reserva.estado == EstadoReserva.confirmada
            ? 'Reserva cancelada: el reembolso quedó en cola.'
            : 'Reserva cancelada: el turno quedó libre.',
      );
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() => _cancelando = false);
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Espacio.s,
            runSpacing: Espacio.s,
            children: [
              for (final m in motivosFrecuentes)
                ActionChip(
                  label: Text(m),
                  onPressed: () => setState(() => _motivo.text = m),
                ),
            ],
          ),
          const SizedBox(height: Espacio.m),
          TextFormField(
            controller: _motivo,
            maxLength: 300,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Motivo',
              hintText: 'El cliente lo ve en la app y en su correo',
            ),
            validator: (v) => (v ?? '').trim().length < 3
                ? 'Escribe el motivo (mínimo 3 letras)'
                : null,
          ),
          const SizedBox(height: Espacio.s),
          Text(
            'No se puede deshacer.',
            style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
          ),
          const SizedBox(height: Espacio.l),
          BotonPildora(
            texto: 'Cancelar la reserva',
            icono: Icons.event_busy_outlined,
            cargando: _cancelando,
            alTocar: _cancelar,
          ),
        ],
      ),
    );
  }
}
