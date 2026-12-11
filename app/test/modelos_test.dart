import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reservas/datos/modelos/modelos.dart';
import 'package:reservas/datos/repositorios/repositorios.dart';

/// Respuestas reales de la API, guardadas de una corrida de las pruebas e2e.
final Map<String, dynamic> api =
    jsonDecode(File('test/fixtures/api.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> objeto(String clave) => api[clave] as Map<String, dynamic>;

List<Map<String, dynamic>> lista(String clave) =>
    (api[clave] as List).cast<Map<String, dynamic>>();

void main() {
  test('perfil', () {
    final perfil = Perfil.fromJson(objeto('yo'));
    expect(perfil.rol, Rol.cliente);
    expect(perfil.rol.esCliente, isTrue);
    expect(perfil.permisos, contains('reservas:crear'));
  });

  test('sede, tarifas y alquileres', () {
    expect(Sede.fromJson(objeto('sede')).horaApertura, '06:00');
    final tarifas = lista('tarifas').map(Tarifa.fromJson).toList();
    expect(tarifas.map((t) => t.codigo), contains('futbol_5'));
    final alquileres = lista('alquileres').map(Alquiler.fromJson).toList();
    expect(alquileres.map((a) => a.codigo), containsAll(['balon', 'petos']));
  });

  test('disponibilidad', () {
    final d = Disponibilidad.fromJson(objeto('disponibilidad'));
    expect(d.tipoDia, TipoDia.finDeSemanaFestivo);
    expect(d.precioHora, 130000);
    expect(d.canchas.first.horas.first.hora, '06:00');
    expect(d.canchas.first.horas.first.inicio.isUtc, isTrue);
    expect(
      d.canchas.expand((c) => c.horas).map((t) => t.estado).toSet(),
      everyElement(isIn(EstadoTurno.values)),
    );
  });

  test('reserva creada y la lista de mis reservas', () {
    final r = Reserva.fromJson(objeto('reservaCreada'));
    expect(r.estado, EstadoReserva.pendientePago);
    expect(r.porPagar, isTrue);
    expect(r.pagoVenceEn, isNotNull);
    expect(r.precioTotal, r.precioRecurso + r.precioAlquileres);
    expect(lista('reservasMias').map(Reserva.fromJson), isNotEmpty);
  });

  test('cancelar trae la devolución', () {
    final r = Reserva.fromJson(objeto('cancelar'));
    expect(r.estado, EstadoReserva.cancelada);
    expect(r.vigente, isFalse);
    expect(r.devolucion, isNotNull);
  });

  test('pagos: iniciar, verificar y simular', () {
    final inicio = PagoIniciado.fromJson(objeto('pagoIniciado'));
    expect(inicio.pasarela, 'simulada');
    expect(Pago.fromJson(objeto('verificar')).estado, EstadoPago.pendiente);
    final aprobado = Pago.fromJson(objeto('simular'));
    expect(aprobado.estado, EstadoPago.aprobado);
    expect(aprobado.reserva!.estado, EstadoReserva.confirmada);
    expect(PagoIniciado.fromJson(objeto('pagoDeuda')).monto, 80000);
  });

  test('deudas', () {
    final deuda = Deuda.fromJson(lista('deudasMias').first);
    expect(deuda.estado, EstadoDeuda.pendiente);
    expect(deuda.total, deuda.monto + deuda.multa);
    expect(deuda.reporte.descripcion, isNotEmpty);
  });

  group('reglas de la reserva', () {
    final r = Reserva.fromJson(
      objeto('reservaCreada'),
    ).copyWith(estado: EstadoReserva.confirmada);

    test('se cancela solo si no ha empezado', () {
      expect(
        r.cancelable(r.inicio.subtract(const Duration(minutes: 1))),
        isTrue,
      );
      expect(r.cancelable(r.inicio), isFalse);
    });

    test('devuelve todo con 5 horas o más de anticipación', () {
      expect(
        r.devuelveTodo(r.inicio.subtract(const Duration(hours: 5))),
        isTrue,
      );
      expect(
        r.devuelveTodo(
          r.inicio.subtract(const Duration(hours: 4, minutes: 59)),
        ),
        isFalse,
      );
    });
  });

  test('el pedido de reserva omite los implementos en cero', () {
    const pedido = PedidoReserva(
      recursoId: 'r1',
      fecha: '2027-03-13',
      hora: '08:00',
      horas: 2,
      alquileres: {'balon': 1, 'petos': 0},
    );
    expect(pedido.toJson()['alquileres'], [
      {'codigo': 'balon', 'cantidad': 1},
    ]);
    const solo = PedidoReserva(
      recursoId: 'r1',
      fecha: '2027-03-13',
      hora: '08:00',
      horas: 1,
    );
    expect(solo.toJson().containsKey('alquileres'), isFalse);
  });
}
