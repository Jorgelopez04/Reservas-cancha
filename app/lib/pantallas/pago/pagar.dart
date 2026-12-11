import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../componentes/boton_mantener.dart';
import '../../componentes/piezas.dart';
import '../../core/api/cliente_api.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/providers.dart';

/// Clave donde se guarda el pago en curso mientras el cliente está en Wompi.
const clavePagoPendiente = 'pago_pendiente';

/// Paga una reserva o una deuda. Devuelve el pago al terminar, o null si el
/// cliente lo abandonó o la app salió hacia Wompi (la vuelta la atiende
/// `/pago/resultado`).
Future<Pago?> pagar(
  BuildContext context,
  WidgetRef ref, {
  String? reservaId,
  String? deudaId,
}) async {
  final repositorio = ref.read(pagosRepositorioProvider);
  // La misma clave si el usuario reintenta por un fallo de red: un solo cobro.
  final clave = ClienteApi.nuevaClave();
  try {
    final inicio = await repositorio.iniciar(
      reservaId: reservaId,
      deudaId: deudaId,
      clave: clave,
    );
    if (!context.mounted) return null;
    final Pago? pago;
    if (inicio.pasarela == 'simulada') {
      pago = await _checkoutDePrueba(context, ref, inicio);
    } else {
      pago = await _irAWompi(context, ref, inicio);
    }
    if (pago != null) {
      ref
        ..invalidate(misReservasProvider)
        ..invalidate(misDeudasProvider);
    }
    return pago;
  } on ErrorApi catch (error) {
    if (context.mounted) mostrarAviso(context, error.mensaje, error: true);
    return null;
  }
}

Future<Pago?> _irAWompi(
  BuildContext context,
  WidgetRef ref,
  PagoIniciado inicio,
) async {
  final preferencias = await SharedPreferences.getInstance();
  await preferencias.setString(clavePagoPendiente, inicio.pagoId);
  final abierto = await launchUrl(
    Uri.parse(inicio.urlCheckout),
    // En la web, el checkout reemplaza la pestaña y vuelve a /pago/resultado.
    webOnlyWindowName: kIsWeb ? '_self' : null,
    mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
  );
  if (!abierto) {
    if (context.mounted) {
      mostrarAviso(context, 'No se pudo abrir el pago.', error: true);
    }
    return null;
  }
  if (kIsWeb || !context.mounted) return null;
  // En el teléfono, al volver de Wompi se consulta el resultado.
  final verificar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿Terminaste de pagar?'),
      content: const Text('Consultamos el resultado con la pasarela.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Después'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Ver resultado'),
        ),
      ],
    ),
  );
  if (verificar != true) return null;
  return ref.read(pagosRepositorioProvider).verificar(inicio.pagoId);
}

/// Checkout de la pasarela simulada (solo desarrollo): aprueba o rechaza
/// sin cobrar nada.
Future<Pago?> _checkoutDePrueba(
  BuildContext context,
  WidgetRef ref,
  PagoIniciado inicio,
) {
  return showModalBottomSheet<Pago>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle(
      duration: Movimiento.o(context, const Duration(milliseconds: 380)),
      curve: Movimiento.cajon,
      reverseDuration: Movimiento.o(context, const Duration(milliseconds: 220)),
    ),
    builder: (context) => _HojaCheckout(inicio: inicio),
  );
}

class _HojaCheckout extends ConsumerStatefulWidget {
  const _HojaCheckout({required this.inicio});

  final PagoIniciado inicio;

  @override
  ConsumerState<_HojaCheckout> createState() => _HojaCheckoutState();
}

class _HojaCheckoutState extends ConsumerState<_HojaCheckout> {
  bool _cargando = false;

  Future<void> _resolver(bool aprobar) async {
    setState(() => _cargando = true);
    try {
      final pago = await ref
          .read(pagosRepositorioProvider)
          .simular(widget.inicio.pagoId, aprobar: aprobar);
      if (mounted) Navigator.pop(context, pago);
    } on ErrorApi catch (error) {
      if (mounted) {
        setState(() => _cargando = false);
        mostrarAviso(context, error.mensaje, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        decoration: BoxDecoration(
          color: p.superficie,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.superficieAlta,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.science_outlined, color: p.ambar, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Checkout de prueba: no cobra nada',
                  style: context.textos.titleSmall!.copyWith(color: p.ambar),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              pesos(widget.inicio.monto),
              style: context.textos.displaySmall!.copyWith(
                fontFeatures: cifras,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Referencia ${widget.inicio.referencia.substring(0, 10)}…',
              style: context.textos.bodySmall!.copyWith(color: p.tintaSuave),
            ),
            const SizedBox(height: 24),
            BotonMantener(
              texto: 'Aprobar pago',
              icono: Icons.lock_rounded,
              cargando: _cargando,
              alConfirmar: () => _resolver(true),
            ),
            const SizedBox(height: 10),
            BotonPildora(
              texto: 'Simular rechazo',
              secundario: true,
              alTocar: _cargando ? null : () => _resolver(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mensaje según cómo terminó el pago.
void avisarResultado(BuildContext context, Pago pago) {
  switch (pago) {
    case Pago(estado: EstadoPago.aprobado, requiereReembolso: true):
      mostrarAviso(
        context,
        'El pago llegó tarde y el turno ya no estaba disponible: te lo devolvemos completo.',
        icono: Icons.undo_rounded,
      );
    case Pago(estado: EstadoPago.aprobado, deuda: DeudaDelPago()):
      mostrarAviso(context, 'Deuda pagada. Ya puedes volver a reservar.');
    case Pago(estado: EstadoPago.aprobado):
      mostrarAviso(context, '¡Listo! Tu reserva está confirmada.');
    case Pago(estado: EstadoPago.pendiente):
      mostrarAviso(
        context,
        'El pago sigue en proceso. Te avisaremos por correo.',
        icono: Icons.hourglass_top_rounded,
      );
    case Pago():
      mostrarAviso(
        context,
        'El pago no se aprobó. Puedes intentarlo otra vez.',
        error: true,
      );
  }
}
