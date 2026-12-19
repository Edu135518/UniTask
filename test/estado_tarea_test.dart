import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/modelos/tarea.dart';

void main() {
  group('Estados de las tareas', () {

    test('Tarea pendiente antes del vencimiento', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2026, 12, 18),
        horaMinutos: 600,
      );

      expect(
        tarea.estadoEn(DateTime(2026, 12, 18, 9, 59)),
        EstadoTarea.pendiente,
      );
    });

    test('Tarea atrasada después de la hora', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2026, 12, 18),
        horaMinutos: 600,
      );

      expect(
        tarea.estadoEn(DateTime(2026, 12, 18, 10, 1)),
        EstadoTarea.atrasada,
      );
    });

    test('Tarea sin hora pendiente durante todo el día', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2026, 12, 18),
      );

      expect(
        tarea.estadoEn(DateTime(2026, 12, 18, 23, 59)),
        EstadoTarea.pendiente,
      );
    });

    test('Tarea sin hora atrasada al día siguiente', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2026, 12, 18),
      );

      expect(
        tarea.estadoEn(DateTime(2026, 12, 19)),
        EstadoTarea.atrasada,
      );
    });

    test('Una tarea completada conserva su estado', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2026, 12, 18),
        horaMinutos: 600,
        completada: true,
      );

      expect(
        tarea.estadoEn(DateTime(2026, 12, 20)),
        EstadoTarea.completada,
      );
    });

  });
}