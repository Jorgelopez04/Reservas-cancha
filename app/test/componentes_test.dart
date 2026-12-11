import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reservas/componentes/boton_mantener.dart';
import 'package:reservas/componentes/precio_rodante.dart';
import 'package:reservas/componentes/presionable.dart';
import 'package:reservas/core/formato.dart';

import 'apoyo.dart';

void main() {
  testWidgets('el precio rodante muestra el valor nuevo y no deja restos', (
    tester,
  ) async {
    await tester.pumpWidget(conTema(const PrecioRodante(valor: 130000)));
    expect(find.bySemanticsLabel(pesos(130000)), findsOneWidget);

    await tester.pumpWidget(conTema(const PrecioRodante(valor: 1260000)));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(pesos(1260000)), findsOneWidget);
    final texto = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .join();
    expect(texto, pesos(1260000));
  });

  testWidgets('presionable responde al toque y se hunde al presionar', (
    tester,
  ) async {
    var toques = 0;
    await tester.pumpWidget(
      conTema(
        Presionable(
          alTocar: () => toques++,
          child: const SizedBox(width: 100, height: 40, child: Text('Hola')),
        ),
      ),
    );
    final gesto = await tester.startGesture(
      tester.getCenter(find.text('Hola')),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
      0.97,
    );
    await gesto.up();
    await tester.pumpAndSettle();
    expect(toques, 1);
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  testWidgets('presionable sin acción no responde', (tester) async {
    await tester.pumpWidget(
      conTema(const Presionable(child: Text('Inactivo'))),
    );
    await tester.tap(find.text('Inactivo'));
    await tester.pump();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  group('botón de mantener', () {
    Widget boton(VoidCallback alConfirmar) => conTema(
      SizedBox(
        width: 300,
        child: BotonMantener(texto: 'Reservar', alConfirmar: alConfirmar),
      ),
    );

    testWidgets('un toque corto no confirma', (tester) async {
      var confirmado = 0;
      await tester.pumpWidget(boton(() => confirmado++));
      final gesto = await tester.startGesture(
        tester.getCenter(find.byType(BotonMantener)),
      );
      // El primer cuadro arranca el reloj de la animación.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await gesto.up();
      await tester.pumpAndSettle();
      expect(confirmado, 0);
    });

    testWidgets('mantener hasta el final confirma una vez', (tester) async {
      var confirmado = 0;
      await tester.pumpWidget(boton(() => confirmado++));
      final gesto = await tester.startGesture(
        tester.getCenter(find.byType(BotonMantener)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));
      await gesto.up();
      await tester.pumpAndSettle();
      expect(confirmado, 1);
    });
  });
}
