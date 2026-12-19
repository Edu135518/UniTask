import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/modelos/tarea.dart';
import 'package:unitask/modelos/configuracion_recordatorio.dart';

void main() {
  group('Recordatorios de UniTask', () {

    test('Aviso automático sin hora a las 7 AM', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2027, 1, 10),
      );

      expect(
        tarea.fechaRecordatorio,
        DateTime(2027, 1, 9, 7, 0),
      );
    });

    test('Aviso automático una hora antes', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2027, 1, 10),
        horaMinutos: 600,
      );

      expect(
        tarea.fechaRecordatorio,
        DateTime(2027, 1, 10, 9, 0),
      );
    });

    test('Aviso personalizado 15 minutos antes', () {
      final tarea = Tarea(
        titulo: 'Exposición',
        fechaEntrega: DateTime(2027, 1, 10),
        horaMinutos: 600,

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.personalizado,
          minutosAntes: 15,
        ),
      );

      expect(
        tarea.fechaRecordatorio,
        DateTime(2027, 1, 10, 9, 45),
      );
    });

    test('Una tarea completada no genera aviso', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2027, 1, 10),
        completada: true,
      );

      expect(tarea.fechaRecordatorio, isNull);
    });

    test('Una tarea con recordatorio desactivado', () {
      final tarea = Tarea(
        titulo: 'Informe',
        fechaEntrega: DateTime(2027, 1, 10),

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.desactivado,
        ),
      );

      expect(tarea.fechaRecordatorio, isNull);
    });

    test('Conservar configuración del recordatorio', () {
      final original = Tarea(
        id: 1,
        titulo: 'Informe',
        fechaEntrega: DateTime(2027, 1, 10),

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.personalizado,
          minutosAntes: 1440,
        ),
      );

      final recuperada = Tarea.fromMap(
        original.toMap(),
      );

      expect(
        recuperada.recordatorio.modo,
        ModoRecordatorio.personalizado,
      );

      expect(
        recuperada.recordatorio.minutosAntes,
        1440,
      );
    });

  });
}