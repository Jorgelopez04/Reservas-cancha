import 'package:flutter/material.dart';
import 'package:reservas/core/tema/tema.dart';
import 'package:reservas/datos/modelos/modelos.dart';

/// Una cancha de prueba con los estados dados, desde las 06:00.
CanchaDisponible cancha(String id, List<EstadoTurno> estados) {
  final base = DateTime.utc(2027, 3, 13, 11);
  return CanchaDisponible(
    id: id,
    nombre: 'Cancha $id',
    horas: [
      for (final (i, e) in estados.indexed)
        Turno(
          hora: '${(6 + i).toString().padLeft(2, '0')}:00',
          inicio: base.add(Duration(hours: i)),
          fin: base.add(Duration(hours: i + 1)),
          estado: e,
        ),
    ],
  );
}

const l = EstadoTurno.libre;
const o = EstadoTurno.ocupado;
const p = EstadoTurno.pasado;

/// Envuelve un widget con el tema de la app, sin fuentes descargadas.
Widget conTema(Widget hijo) => MaterialApp(
  theme: ThemeData(
    brightness: Brightness.dark,
    extensions: const [Paleta.oscura],
  ),
  home: Scaffold(body: Center(child: hijo)),
);
