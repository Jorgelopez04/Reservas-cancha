import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../componentes/balon.dart';
import '../../componentes/campo.dart';
import '../../componentes/deportes.dart';
import '../../componentes/piezas.dart';
import '../../componentes/presionable.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../estado/providers.dart';
import '../marco.dart';

/// Entrar o crear cuenta, sobre una cancha que cambia de deporte.
class PantallaEntrar extends ConsumerStatefulWidget {
  const PantallaEntrar({super.key});

  @override
  ConsumerState<PantallaEntrar> createState() => _PantallaEntrarState();
}

class _PantallaEntrarState extends ConsumerState<PantallaEntrar> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _crear = false;
  bool _cargando = false;
  bool _verClave = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _cargando = true);
    final auth = ref.read(supabaseProvider).auth;
    try {
      if (_crear) {
        final respuesta = await auth.signUp(
          email: _correo.text.trim(),
          password: _clave.text,
          data: {'nombre': _nombre.text.trim()},
        );
        if (respuesta.session == null && mounted) {
          mostrarAviso(
            context,
            'Te enviamos un correo para confirmar la cuenta. Ábrelo y vuelve a entrar.',
            icono: Icons.mark_email_read_outlined,
          );
          setState(() => _crear = false);
        }
      } else {
        await auth.signInWithPassword(
          email: _correo.text.trim(),
          password: _clave.text,
        );
      }
    } on AuthException catch (error) {
      if (mounted) mostrarAviso(context, mensajeDeAuth(error), error: true);
    } catch (_) {
      if (mounted) {
        mostrarAviso(
          context,
          'No hay conexión. Revisa tu internet.',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _recuperar() async {
    final correo = _correo.text.trim();
    if (!correo.contains('@')) {
      mostrarAviso(
        context,
        'Escribe tu correo y vuelve a tocar "Olvidé mi contraseña".',
      );
      return;
    }
    try {
      await ref.read(supabaseProvider).auth.resetPasswordForEmail(correo);
      if (mounted) {
        mostrarAviso(
          context,
          'Si existe una cuenta con ese correo, te llegará un enlace para cambiar la contraseña.',
          icono: Icons.mark_email_read_outlined,
        );
      }
    } on AuthException catch (error) {
      if (mounted) mostrarAviso(context, mensajeDeAuth(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formulario = _Formulario(
      formulario: _formulario,
      crear: _crear,
      cargando: _cargando,
      verClave: _verClave,
      nombre: _nombre,
      correo: _correo,
      clave: _clave,
      alCambiarModo: (crear) => setState(() => _crear = crear),
      alVerClave: () => setState(() => _verClave = !_verClave),
      alEnviar: _enviar,
      alRecuperar: _recuperar,
    );
    return Scaffold(body: _Escenario(formulario: formulario));
  }
}

/// Mensajes de Supabase Auth en español.
String mensajeDeAuth(AuthException error) {
  final m = error.message.toLowerCase();
  if (m.contains('invalid login')) return 'Correo o contraseña incorrectos.';
  if (m.contains('not confirmed')) {
    return 'Confirma tu correo antes de entrar: revisa tu bandeja.';
  }
  if (m.contains('already registered')) {
    return 'Ya existe una cuenta con ese correo. Entra con tu contraseña.';
  }
  if (m.contains('password should be')) {
    return 'La contraseña debe tener al menos 6 caracteres.';
  }
  if (m.contains('rate limit') || error.statusCode == '429') {
    return 'Demasiados intentos. Espera un momento.';
  }
  return 'No pudimos completar la operación. Intenta de nuevo.';
}

/// La pantalla entera es una cancha: cambia de deporte cada pocos segundos
/// (grama, polvo de ladrillo, parqué, arena), las líneas se trazan solas y un
/// balón cruza rebotando. El formulario va encima, en un panel sólido.
class _Escenario extends StatefulWidget {
  const _Escenario({required this.formulario});

  final Widget formulario;

  @override
  State<_Escenario> createState() => _EscenarioState();
}

class _EscenarioState extends State<_Escenario> {
  static const _ciclo = [
    Deporte.futbol5,
    Deporte.tenis,
    Deporte.baloncesto,
    Deporte.voleibol,
  ];
  static const _pausa = Duration(milliseconds: 4200);

  int _indice = 0;
  Timer? _reloj;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _programar();
  }

  void _programar() {
    _reloj?.cancel();
    if (Movimiento.reducido(context)) return;
    _reloj = Timer.periodic(_pausa, (_) {
      if (mounted) setState(() => _indice = (_indice + 1) % _ciclo.length);
    });
  }

  void _elegir(int i) {
    setState(() => _indice = i);
    _programar();
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deporte = _ciclo[_indice];
    final s = deporte.superficie(Theme.of(context).brightness);
    final medidas = MediaQuery.sizeOf(context);
    final ancho = medidas.width >= 980;
    final margen = Espacio.margen(medidas.width);

    final portada = _Portada(
      ciclo: _ciclo,
      indice: _indice,
      superficie: s,
      grande: ancho,
      alElegir: _elegir,
    );
    final panel = _Panel(child: widget.formulario);

    return CampoDeporte(
      deporte: deporte,
      lineas: EdgeInsets.symmetric(
        horizontal: margen,
        vertical: ancho ? 96 : 72,
      ),
      grosor: 2,
      child: Stack(
        children: [
          // El balón pasa por detrás del contenido, a ras del piso.
          Positioned.fill(
            child: BalonRebotando(
              balon: deporte.balon,
              trayectoria: Trayectoria.cruzar,
              radio: ancho ? 26 : 18,
              disparo: _indice,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(margen, 12, margen - 8, 0),
                  child: Row(
                    children: [
                      Marca(color: s.tinta, compacta: false),
                      const Spacer(),
                      BotonTema(color: s.tinta),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, caja) => SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: margen,
                        vertical: 24,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: caja.maxHeight - 48,
                        ),
                        child: Center(
                          child: ancho
                              ? ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 1040,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(child: portada),
                                      const SizedBox(width: 64),
                                      SizedBox(width: 420, child: panel),
                                    ],
                                  ),
                                )
                              : ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 440,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      portada,
                                      const SizedBox(height: 28),
                                      panel,
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// El título grande y los cuatro deportes: el que se ve está resaltado y
/// cualquiera se puede tocar.
class _Portada extends StatelessWidget {
  const _Portada({
    required this.ciclo,
    required this.indice,
    required this.superficie,
    required this.grande,
    required this.alElegir,
  });

  final List<Deporte> ciclo;
  final int indice;
  final Superficie superficie;
  final bool grande;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final s = superficie;
    final duracion = Movimiento.o(context, const Duration(milliseconds: 420));
    final titulo = (grande
        ? context.textos.displayLarge
        : context.textos.displayMedium)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedDefaultTextStyle(
          duration: duracion,
          curve: Movimiento.entradaSalida,
          style: titulo.copyWith(color: s.tinta),
          child: const Text('Tu cancha,\na un toque.'),
        ),
        SizedBox(height: grande ? 28 : 18),
        AnimatedDefaultTextStyle(
          duration: duracion,
          style: context.textos.bodyLarge!.copyWith(color: s.tintaSuave),
          child: const Text(
            'Fútbol, tenis, baloncesto y voleibol. Elige el turno, paga y juega.',
          ),
        ),
        SizedBox(height: grande ? 28 : 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, d) in ciclo.indexed)
              Presionable(
                alTocar: () => alElegir(i),
                etiqueta: d.trazado.nombre,
                child: AnimatedContainer(
                  duration: duracion,
                  curve: Movimiento.entradaSalida,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: i == indice ? s.tinta : s.escalon,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: AnimatedDefaultTextStyle(
                    duration: duracion,
                    style: context.textos.labelLarge!.copyWith(
                      color: i == indice ? s.campo : s.tinta,
                      fontWeight: FontWeight.w700,
                    ),
                    child: Text(d.trazado.nombre),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// El formulario, en un panel sólido sobre la cancha.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
      decoration: BoxDecoration(
        color: p.superficie,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Formulario extends StatelessWidget {
  const _Formulario({
    required this.formulario,
    required this.crear,
    required this.cargando,
    required this.verClave,
    required this.nombre,
    required this.correo,
    required this.clave,
    required this.alCambiarModo,
    required this.alVerClave,
    required this.alEnviar,
    required this.alRecuperar,
  });

  final GlobalKey<FormState> formulario;
  final bool crear;
  final bool cargando;
  final bool verClave;
  final TextEditingController nombre;
  final TextEditingController correo;
  final TextEditingController clave;
  final ValueChanged<bool> alCambiarModo;
  final VoidCallback alVerClave;
  final VoidCallback alEnviar;
  final VoidCallback alRecuperar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Form(
      key: formulario,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Interruptor(crear: crear, alCambiar: alCambiarModo),
            const SizedBox(height: 22),
            // El campo de nombre aparece y desaparece sin saltos.
            AnimatedSize(
              duration: Movimiento.o(context, Movimiento.medio),
              curve: Movimiento.salida,
              child: crear
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        controller: nombre,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => (v ?? '').trim().length < 2
                            ? 'Escribe tu nombre'
                            : null,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            TextFormField(
              controller: correo,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Correo',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) =>
                  RegExp(
                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                  ).hasMatch(v?.trim() ?? '')
                  ? null
                  : 'Escribe un correo válido',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: clave,
              obscureText: !verClave,
              autofillHints: [
                crear ? AutofillHints.newPassword : AutofillHints.password,
              ],
              onFieldSubmitted: (_) => alEnviar(),
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: verClave ? 'Ocultar' : 'Mostrar',
                  onPressed: alVerClave,
                  icon: Icon(
                    verClave
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (v) =>
                  (v ?? '').length < 6 ? 'Mínimo 6 caracteres' : null,
            ),
            const SizedBox(height: 22),
            BotonPildora(
              texto: crear ? 'Crear cuenta' : 'Entrar',
              icono: Icons.arrow_forward_rounded,
              cargando: cargando,
              alTocar: alEnviar,
            ),
            const SizedBox(height: 10),
            if (!crear)
              Center(
                child: Presionable(
                  alTocar: alRecuperar,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Olvidé mi contraseña',
                      style: context.textos.bodyMedium!.copyWith(
                        color: p.tintaSuave,
                        decoration: TextDecoration.underline,
                        decorationColor: p.tintaSuave,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Selector de dos opciones con un fondo que se desliza a la elegida.
class _Interruptor extends StatelessWidget {
  const _Interruptor({required this.crear, required this.alCambiar});

  final bool crear;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    Widget opcion(String texto, bool valor) => Expanded(
      child: Semantics(
        selected: crear == valor,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => alCambiar(valor),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: Movimiento.corto,
              style: context.textos.titleSmall!.copyWith(
                fontWeight: FontWeight.w700,
                color: crear == valor ? p.fondo : p.tintaSuave,
              ),
              child: Text(texto),
            ),
          ),
        ),
      ),
    );
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.superficieAlta,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: Movimiento.o(context, Movimiento.medio),
            curve: Movimiento.entradaSalida,
            alignment: crear ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: p.tinta,
                  borderRadius: BorderRadius.circular(21),
                ),
              ),
            ),
          ),
          Row(
            children: [opcion('Entrar', false), opcion('Crear cuenta', true)],
          ),
        ],
      ),
    );
  }
}
