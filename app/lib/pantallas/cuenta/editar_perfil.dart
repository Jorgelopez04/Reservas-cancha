import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../componentes/piezas.dart';
import '../../core/api/error_api.dart';
import '../../core/formato.dart';
import '../../core/tema/movimiento.dart';
import '../../core/tema/tema.dart';
import '../../datos/modelos/modelos.dart';
import '../../estado/providers.dart';

/// Edad mínima para tener cuenta; la API valida lo mismo.
const edadMinima = 12;

/// "20 de abril de 1995" a partir de "1995-04-20".
String fechaDeNacimiento(String iso) =>
    DateFormat("d 'de' MMMM 'de' y", 'es_CO').format(desdeFechaIso(iso));

/// "300 123 4567" a partir de "3001234567".
String celularLegible(String digitos) => digitos.length == 10
    ? '${digitos.substring(0, 3)} ${digitos.substring(3, 6)} ${digitos.substring(6)}'
    : digitos;

/// Abre el formulario para editar nombre, celular y fecha de nacimiento.
Future<void> abrirEditarPerfil(BuildContext context, Perfil perfil) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: AnimationStyle(
      duration: Movimiento.o(context, const Duration(milliseconds: 380)),
      curve: Movimiento.cajon,
      reverseDuration: Movimiento.o(context, const Duration(milliseconds: 220)),
    ),
    builder: (_) => _EditarPerfil(perfil: perfil),
  );
}

class _EditarPerfil extends ConsumerStatefulWidget {
  const _EditarPerfil({required this.perfil});

  final Perfil perfil;

  @override
  ConsumerState<_EditarPerfil> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends ConsumerState<_EditarPerfil> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.perfil.nombre);
  late final _celular = TextEditingController(
    text: widget.perfil.telefono ?? '',
  );
  late String? _nacimiento = widget.perfil.fechaNacimiento;
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _celular.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final ultima = DateTime(hoy.year - edadMinima, hoy.month, hoy.day);
    final actual = _nacimiento == null ? null : desdeFechaIso(_nacimiento!);
    final elegida = await showDatePicker(
      context: context,
      locale: const Locale('es', 'CO'),
      initialDatePickerMode: DatePickerMode.year,
      initialDate: actual ?? DateTime(hoy.year - 25, 1, 1),
      firstDate: DateTime(hoy.year - 100),
      lastDate: ultima,
      helpText: 'Fecha de nacimiento',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (elegida != null) setState(() => _nacimiento = fechaIso(elegida));
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _guardando = true);
    final celular = _celular.text.trim();
    try {
      await ref
          .read(catalogoProvider)
          .actualizarPerfil(
            nombre: _nombre.text.trim(),
            telefono: celular.isEmpty ? null : celular,
            fechaNacimiento: _nacimiento,
          );
      ref.invalidate(perfilProvider);
      if (!mounted) return;
      Navigator.pop(context);
      mostrarAviso(context, 'Guardamos tus datos.');
    } on ErrorApi catch (error) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarAviso(context, error.mensaje, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            12,
            12,
            12,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
            decoration: BoxDecoration(
              color: p.superficie,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: Espacio.l),
                  Text('Tus datos', style: context.textos.headlineSmall),
                  const SizedBox(height: Espacio.xs),
                  Text(
                    'Con tu celular te avisamos de tus reservas si algo cambia.',
                    style: context.textos.bodyMedium!.copyWith(
                      color: p.tintaSuave,
                    ),
                  ),
                  const SizedBox(height: Espacio.xl),
                  TextFormField(
                    controller: _nombre,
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
                  const SizedBox(height: Espacio.m),
                  TextFormField(
                    controller: _celular,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [
                      AutofillHints.telephoneNumberNational,
                    ],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Celular',
                      hintText: '300 123 4567',
                      prefixIcon: Icon(Icons.phone_iphone_rounded),
                      prefixText: '+57 ',
                    ),
                    validator: (v) {
                      final celular = (v ?? '').trim();
                      if (celular.isEmpty) return null;
                      return RegExp(r'^3\d{9}$').hasMatch(celular)
                          ? null
                          : 'Son 10 dígitos y empieza por 3';
                    },
                  ),
                  const SizedBox(height: Espacio.m),
                  _CampoFecha(
                    valor: _nacimiento,
                    alTocar: _elegirFecha,
                    alBorrar: () => setState(() => _nacimiento = null),
                  ),
                  const SizedBox(height: Espacio.xl),
                  BotonPildora(
                    texto: 'Guardar',
                    icono: Icons.check_rounded,
                    cargando: _guardando,
                    alTocar: _guardar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La fecha de nacimiento se elige en el calendario, no se escribe.
class _CampoFecha extends StatelessWidget {
  const _CampoFecha({
    required this.valor,
    required this.alTocar,
    required this.alBorrar,
  });

  final String? valor;
  final VoidCallback alTocar;
  final VoidCallback alBorrar;

  @override
  Widget build(BuildContext context) {
    final p = context.paleta;
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        isEmpty: valor == null,
        decoration: InputDecoration(
          labelText: 'Fecha de nacimiento',
          prefixIcon: const Icon(Icons.cake_outlined),
          suffixIcon: valor == null
              ? Icon(Icons.calendar_month_rounded, color: p.tintaSuave)
              : IconButton(
                  tooltip: 'Quitar la fecha',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: alBorrar,
                ),
        ),
        child: Text(
          valor == null ? '' : fechaDeNacimiento(valor!),
          style: context.textos.bodyLarge,
        ),
      ),
    );
  }
}
