import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/pantallas/pantalla_configuracion.dart';

void main() {
  Future<void> prepararPantalla(
      WidgetTester tester, {
        required Future<void> Function(String) cambiarNombre,
      }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PantallaConfiguracion(
          nombre: 'Eduardito',
          onCambiarNombre: cambiarNombre,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets(
    'Mostrar información del perfil',
        (tester) async {
      await prepararPantalla(
        tester,
        cambiarNombre: (_) async {},
      );

      expect(
        find.text('Configuración'),
        findsOneWidget,
      );

      expect(
        find.text('Eduardito'),
        findsOneWidget,
      );

      expect(
        find.text('Acerca de UniTask'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Editar correctamente el nombre',
        (tester) async {
      String? nombreGuardado;

      await prepararPantalla(
        tester,

        cambiarNombre: (nombre) async {
          nombreGuardado = nombre;
        },
      );

      await tester.tap(
        find.byIcon(Icons.edit_outlined),
      );

      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        'Jordan',
      );

      await tester.tap(
        find.text('Guardar cambios'),
      );

      await tester.pumpAndSettle();

      expect(nombreGuardado, 'Jordan');

      expect(
        find.text('Jordan'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'No permitir un nombre vacío',
        (tester) async {
      bool guardado = false;

      await prepararPantalla(
        tester,

        cambiarNombre: (_) async {
          guardado = true;
        },
      );

      await tester.tap(
        find.byIcon(Icons.edit_outlined),
      );

      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        '   ',
      );

      await tester.tap(
        find.text('Guardar cambios'),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Escribe tu nombre.'),
        findsOneWidget,
      );

      expect(guardado, isFalse);
    },
  );

  testWidgets(
    'Cancelar la edición del nombre',
        (tester) async {
      bool guardado = false;

      await prepararPantalla(
        tester,

        cambiarNombre: (_) async {
          guardado = true;
        },
      );

      await tester.tap(
        find.byIcon(Icons.edit_outlined),
      );

      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        'Otro nombre',
      );

      await tester.tap(
        find.text('Cancelar'),
      );

      await tester.pumpAndSettle();

      expect(guardado, isFalse);

      expect(
        find.text('Eduardito'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Mostrar información de UniTask',
        (tester) async {
      await prepararPantalla(
        tester,
        cambiarNombre: (_) async {},
      );

      await tester.tap(
        find.text('Acerca de UniTask'),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Prototipo académico'),
        findsOneWidget,
      );

      expect(
        find.text('Versión 0.1.0'),
        findsOneWidget,
      );

      expect(
        find.text('Jordan Eduardo R.R'),
        findsOneWidget,
      );

      expect(
        find.text('A'),
        findsOneWidget,
      );

      expect(
        find.text('Entendido'),
        findsOneWidget,
      );
    },
  );
}