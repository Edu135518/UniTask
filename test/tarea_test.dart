import 'package:flutter_test/flutter_test.dart';
import 'package:unitask/modelos/tarea.dart';

void main() {
  group('Modelo Tarea', () {
    test('Crea una tarea pendiente correctamente', () {
      final tarea = Tarea(
        titulo: 'Actividad de programación',
        descripcion: 'Resolver los ejercicios',
        fechaEntrega: DateTime(2026, 12, 20),
      );

      expect(tarea.titulo, 'Actividad de programación');
      expect(tarea.completada, isFalse);
      expect(tarea.id, isNull);
    });

    test('Rechaza un título vacío', () {
      expect(
            () => Tarea(
          titulo: '   ',
          fechaEntrega: DateTime(2026, 12, 20),
        ),
        throwsArgumentError,
      );
    });

    test('Convierte una tarea en datos para SQLite', () {
      final tarea = Tarea(
        titulo: 'Actividad académica',
        fechaEntrega: DateTime(2026, 12, 20),
      );

      final datos = tarea.toMap();

      expect(datos['titulo'], 'Actividad académica');
      expect(datos['fecha_entrega'], '2026-12-20');
      expect(datos['completada'], 0);
      expect(datos.containsKey('id'), isFalse);
    });

    test('Recupera una tarea desde SQLite', () {
      final tarea = Tarea.fromMap({
        'id': 1,
        'titulo': 'Estudiar para el examen',
        'descripcion': 'Repasar apuntes',
        'fecha_entrega': '2026-12-20',
        'completada': 1,
      });

      expect(tarea.id, 1);
      expect(tarea.completada, isTrue);
      expect(tarea.fechaEntrega, DateTime(2026, 12, 20));
    });

    test('Marca una tarea como completada', () {
      final original = Tarea(
        titulo: 'Realizar informe',
        fechaEntrega: DateTime(2026, 12, 20),
      );

      final modificada = original.copyWith(
        completada: true,
      );

      expect(original.completada, isFalse);
      expect(modificada.completada, isTrue);
      expect(modificada.titulo, original.titulo);
    });
  });
}