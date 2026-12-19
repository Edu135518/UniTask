import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/modelos/filtro_fecha_tareas.dart';

void main() {
  final referencia = DateTime(2026, 12, 18, 14);

  group('Filtro de fecha', () {
    test('Todas permite cualquier fecha', () {
      expect(
        FiltroFechaTareas.todas.incluye(
          DateTime(2027, 1, 10),
          referencia,
        ),
        isTrue,
      );
    });

    test('Hoy permite únicamente el día actual', () {
      expect(
        FiltroFechaTareas.hoy.incluye(
          DateTime(2026, 12, 18, 20),
          referencia,
        ),
        isTrue,
      );

      expect(
        FiltroFechaTareas.hoy.incluye(
          DateTime(2026, 12, 19),
          referencia,
        ),
        isFalse,
      );
    });

    test('Esta semana comprende lunes a domingo', () {
      expect(
        FiltroFechaTareas.semana.incluye(
          DateTime(2026, 12, 14),
          referencia,
        ),
        isTrue,
      );

      expect(
        FiltroFechaTareas.semana.incluye(
          DateTime(2026, 12, 20),
          referencia,
        ),
        isTrue,
      );

      expect(
        FiltroFechaTareas.semana.incluye(
          DateTime(2026, 12, 21),
          referencia,
        ),
        isFalse,
      );
    });

    test('Este mes comprueba mes y año', () {
      expect(
        FiltroFechaTareas.mes.incluye(
          DateTime(2026, 12, 31),
          referencia,
        ),
        isTrue,
      );

      expect(
        FiltroFechaTareas.mes.incluye(
          DateTime(2027, 12, 18),
          referencia,
        ),
        isFalse,
      );
    });

    test('La semana puede atravesar dos años', () {
      expect(
        FiltroFechaTareas.semana.incluye(
          DateTime(2027, 1, 1),
          DateTime(2026, 12, 31),
        ),
        isTrue,
      );
    });
  });

  group('Filtro de estado', () {
    test('Todas permite cualquier estado', () {
      expect(
        FiltroEstadoTareas.todas.incluye(true),
        isTrue,
      );

      expect(
        FiltroEstadoTareas.todas.incluye(false),
        isTrue,
      );
    });

    test('Pendientes excluye las completadas', () {
      expect(
        FiltroEstadoTareas.pendientes.incluye(false),
        isTrue,
      );

      expect(
        FiltroEstadoTareas.pendientes.incluye(true),
        isFalse,
      );
    });

    test('Completadas excluye las pendientes', () {
      expect(
        FiltroEstadoTareas.completadas.incluye(true),
        isTrue,
      );

      expect(
        FiltroEstadoTareas.completadas.incluye(false),
        isFalse,
      );
    });
  });

  group('Filtros combinados', () {
    test('Mostrar únicamente completadas de hoy', () {
      expect(
        coincideConFiltros(
          fechaEntrega: DateTime(2026, 12, 18),
          completada: true,
          referencia: referencia,
          filtroFecha: FiltroFechaTareas.hoy,
          filtroEstado: FiltroEstadoTareas.completadas,
        ),
        isTrue,
      );

      expect(
        coincideConFiltros(
          fechaEntrega: DateTime(2026, 12, 18),
          completada: false,
          referencia: referencia,
          filtroFecha: FiltroFechaTareas.hoy,
          filtroEstado: FiltroEstadoTareas.completadas,
        ),
        isFalse,
      );

      expect(
        coincideConFiltros(
          fechaEntrega: DateTime(2026, 12, 19),
          completada: true,
          referencia: referencia,
          filtroFecha: FiltroFechaTareas.hoy,
          filtroEstado: FiltroEstadoTareas.completadas,
        ),
        isFalse,
      );
    });

    test('Mostrar únicamente pendientes del mes', () {
      expect(
        coincideConFiltros(
          fechaEntrega: DateTime(2026, 12, 25),
          completada: false,
          referencia: referencia,
          filtroFecha: FiltroFechaTareas.mes,
          filtroEstado: FiltroEstadoTareas.pendientes,
        ),
        isTrue,
      );
    });
  });
}