import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/app/unitask_app.dart';
import 'package:unitask/servicios/servicio_perfil.dart';
import 'package:unitask/servicios/servicio_autenticacion.dart';
import 'package:unitask/modelos/tarea.dart';
import 'package:unitask/datos/repositorio_tareas.dart';

// Simulación del almacenamiento del perfil.
class ServicioPerfilMemoria implements ServicioPerfil {
  String? nombre;

  ServicioPerfilMemoria({this.nombre});

  @override
  Future<String?> leerNombre() async {
    return nombre;
  }

  @override
  Future<void> guardarNombre(String nombre) async {
    this.nombre = nombre;
  }
}

// Simulación de la autenticación del dispositivo.
class ServicioAutenticacionMemoria
    implements ServicioAutenticacion {
  bool autorizado;
  int intentos = 0;

  ServicioAutenticacionMemoria({
    this.autorizado = true,
  });

  @override
  Future<bool> verificarIdentidad() async {
    intentos++;
    return autorizado;
  }
}

// Simulación de la base de datos de tareas.
class RepositorioTareasMemoria implements RepositorioTareas {
  final List<Tarea> _tareas = [];
  int _siguienteId = 1;

  @override
  Future<int> crear(Tarea tarea) async {
    final id = _siguienteId++;

    _tareas.add(tarea.copyWith(id: id));

    return id;
  }

  @override
  Future<List<Tarea>> listar() async {
    return List<Tarea>.of(_tareas);
  }

  @override
  Future<int> actualizar(Tarea tarea) async {
    final indice = _tareas.indexWhere(
          (elemento) => elemento.id == tarea.id,
    );

    if (indice == -1) return 0;

    _tareas[indice] = tarea;

    return 1;
  }

  @override
  Future<int> eliminar(int id) async {
    final cantidadAnterior = _tareas.length;

    _tareas.removeWhere((tarea) => tarea.id == id);

    return cantidadAnterior - _tareas.length;
  }
}

void main() {
  // Inicia UniTask con servicios simulados.
  Future<void> abrirApp(
      WidgetTester tester,
      ServicioPerfilMemoria perfil,
      ServicioAutenticacionMemoria autenticacion,
      ) async {
    tester.binding.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );

    await tester.pumpWidget(
      UniTaskApp(
        servicioPerfil: perfil,
        servicioAutenticacion: autenticacion,
        repositorioTareas: RepositorioTareasMemoria(),
      ),
    );

    await tester.pumpAndSettle();
  }

  // Prueba 1: Pantalla de registro.
  testWidgets(
    'Muestra el registro sin perfil',
        (tester) async {
      await abrirApp(
        tester,
        ServicioPerfilMemoria(),
        ServicioAutenticacionMemoria(),
      );

      expect(
        find.text('Crea tu perfil'),
        findsOneWidget,
      );
    },
  );

  // Prueba 2: Validación del nombre.
  testWidgets(
    'Impide registrar un nombre vacío',
        (tester) async {
      final perfil = ServicioPerfilMemoria();
      final autenticacion =
      ServicioAutenticacionMemoria();

      await abrirApp(
        tester,
        perfil,
        autenticacion,
      );

      await tester.ensureVisible(
        find.text('Continuar'),
      );

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(perfil.nombre, isNull);
      expect(autenticacion.intentos, 0);
    },
  );

  // Prueba 3: Registro correcto del perfil.
  testWidgets(
    'Verifica y guarda un perfil nuevo',
        (tester) async {
      final perfil = ServicioPerfilMemoria();
      final autenticacion =
      ServicioAutenticacionMemoria();

      await abrirApp(
        tester,
        perfil,
        autenticacion,
      );

      await tester.enterText(
        find.byType(TextFormField),
        'Usuario de prueba',
      );

      await tester.ensureVisible(
        find.text('Continuar'),
      );

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(perfil.nombre, 'Usuario de prueba');
      expect(autenticacion.intentos, 1);

      expect(
        find.text('Hola, Usuario de prueba'),
        findsOneWidget,
      );
    },
  );

  // Prueba 4: Protección de un perfil existente.
  testWidgets(
    'Protege un perfil existente',
        (tester) async {
      await abrirApp(
        tester,
        ServicioPerfilMemoria(
          nombre: 'Usuario de prueba',
        ),
        ServicioAutenticacionMemoria(),
      );

      expect(
        find.text('Verifica tu identidad'),
        findsOneWidget,
      );

      expect(
        find.text('Hola, Usuario de prueba'),
        findsNothing,
      );
    },
  );

  // Prueba 5: Autenticación válida.
  testWidgets(
    'Permite acceder con autenticación válida',
        (tester) async {
      await abrirApp(
        tester,
        ServicioPerfilMemoria(
          nombre: 'Usuario de prueba',
        ),
        ServicioAutenticacionMemoria(),
      );

      await tester.tap(
        find.text('Desbloquear UniTask'),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Hola, Usuario de prueba'),
        findsOneWidget,
      );
    },
  );

  // Prueba 6: Autenticación incorrecta.
  testWidgets(
    'Rechaza una autenticación incorrecta',
        (tester) async {
      await abrirApp(
        tester,
        ServicioPerfilMemoria(
          nombre: 'Usuario de prueba',
        ),
        ServicioAutenticacionMemoria(
          autorizado: false,
        ),
      );

      await tester.tap(
        find.text('Desbloquear UniTask'),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('No se completó la verificación.'),
        findsOneWidget,
      );

      expect(
        find.text('Hola, Usuario de prueba'),
        findsNothing,
      );
    },
  );

  // Prueba 7: Bloqueo automático.
  testWidgets(
    'Bloquea UniTask al salir de la aplicación',
        (tester) async {
      await abrirApp(
        tester,
        ServicioPerfilMemoria(
          nombre: 'Usuario de prueba',
        ),
        ServicioAutenticacionMemoria(),
      );

      await tester.tap(
        find.text('Desbloquear UniTask'),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Hola, Usuario de prueba'),
        findsOneWidget,
      );

      tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.paused,
      );

      tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Verifica tu identidad'),
        findsOneWidget,
      );

      expect(
        find.text('Hola, Usuario de prueba'),
        findsNothing,
      );
    },
  );
}