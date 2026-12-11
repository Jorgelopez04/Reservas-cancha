import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/providers.dart';
import 'pagar.dart';

/// A donde vuelve Wompi en la web. Consulta el pago que quedó guardado al
/// salir y lleva al cliente a su boleto o a su cuenta.
class PantallaResultadoPago extends ConsumerStatefulWidget {
  const PantallaResultadoPago({super.key});

  @override
  ConsumerState<PantallaResultadoPago> createState() =>
      _PantallaResultadoPagoState();
}

class _PantallaResultadoPagoState extends ConsumerState<PantallaResultadoPago> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _verificar();
  }

  Future<void> _verificar() async {
    final preferencias = await SharedPreferences.getInstance();
    final pagoId = preferencias.getString(clavePagoPendiente);
    if (pagoId == null) {
      if (mounted) context.go('/inicio');
      return;
    }
    // Espera la sesión restaurada antes de llamar a la API.
    await ref.read(sesionProvider.future);
    try {
      var pago = await ref.read(pagosRepositorioProvider).verificar(pagoId);
      // Wompi a veces tarda unos segundos en aprobar.
      for (var i = 0; i < 3 && pago.estado == EstadoPago.pendiente; i++) {
        await Future<void>.delayed(const Duration(seconds: 2));
        pago = await ref.read(pagosRepositorioProvider).verificar(pagoId);
      }
      await preferencias.remove(clavePagoPendiente);
      ref
        ..invalidate(misReservasProvider)
        ..invalidate(misDeudasProvider);
      if (!mounted) return;
      avisarResultado(context, pago);
      final reserva = pago.reserva;
      context.go(reserva != null ? '/reservas/${reserva.id}' : '/cuenta');
    } on ErrorApi catch (error) {
      if (mounted) setState(() => _error = error.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _error == null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: context.paleta.acento),
                  const SizedBox(height: 20),
                  const Text('Consultando tu pago…'),
                ],
              )
            : Mensaje(
                titulo: 'No pudimos consultar el pago',
                detalle: _error,
                accion: 'Ir a mis boletos',
                alAccion: () => context.go('/reservas'),
                icono: Icons.wifi_off_rounded,
              ),
      ),
    );
  }
}
