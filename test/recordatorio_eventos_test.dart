import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/modelos/evento_academico.dart';
import 'package:unitask/modelos/configuracion_recordatorio.dart';
import 'package:unitask/modelos/tipo_evento.dart';

void main() {
  group('Recordatorios de eventos', () {

    test('Evento sin hora avisa el día anterior a las 7 AM', () {
      final evento = EventoAcademico(
        titulo: 'Feriado',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 10),
      );

      expect(
        evento.fechaRecordatorio,

        DateTime(2027, 1, 9, 7),
      );
    });

    test('Evento con hora avisa una hora antes', () {
      final evento = EventoAcademico(
        titulo: 'Examen',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 10),

        horaMinutos: 600,
      );

      expect(
        evento.fechaRecordatorio,

        DateTime(2027, 1, 10, 9),
      );
    });

    test('Evento de varios días utiliza su fecha inicial', () {
      final evento = EventoAcademico(
        titulo: 'Semana de exámenes',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 15),

        horaMinutos: 600,
      );

      expect(
        evento.fechaRecordatorio,

        DateTime(2027, 1, 10, 9),
      );
    });

    test('Recordatorio personalizado', () {
      final evento = EventoAcademico(
        titulo: 'Exposición',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 10),

        horaMinutos: 600,

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.personalizado,

          minutosAntes: 15,
        ),
      );

      expect(
        evento.fechaRecordatorio,

        DateTime(2027, 1, 10, 9, 45),
      );
    });

    test('Recordatorio desactivado devuelve null', () {
      final evento = EventoAcademico(
        titulo: 'Festividad',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 11),

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.desactivado,
        ),
      );

      expect(
        evento.fechaRecordatorio,

        isNull,
      );
    });

    test('Editar conserva configuración del recordatorio', () {
      final evento = EventoAcademico(
        titulo: 'Examen',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 10),

        horaMinutos: 600,

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.personalizado,

          minutosAntes: 30,
        ),
      );

      final modificado = evento.copyWith(
        titulo: 'Examen actualizado',
      );

      expect(
        modificado.recordatorio.modo,

        ModoRecordatorio.personalizado,
      );

      expect(
        modificado.recordatorio.minutosAntes,

        30,
      );

      expect(
        modificado.fechaRecordatorio,

        DateTime(2027, 1, 10, 9, 30),
      );
    });

    test('Conserva el recordatorio al convertir a SQLite', () {
      final evento = EventoAcademico(
        id: 1,

        titulo: 'Aniversario',

        fechaInicio: DateTime(2027, 1, 10),

        fechaFin: DateTime(2027, 1, 11),

        tipo: TipoEvento.festividad,

        recordatorio: const ConfiguracionRecordatorio(
          modo: ModoRecordatorio.personalizado,

          minutosAntes: 1440,
        ),
      );

      final recuperado =
      EventoAcademico.fromMap(evento.toMap());

      expect(
        recuperado.tipo,

        TipoEvento.festividad,
      );

      expect(
        recuperado.recordatorio.modo,

        ModoRecordatorio.personalizado,
      );

      expect(
        recuperado.recordatorio.minutosAntes,

        1440,
      );

      expect(
        recuperado.fechaRecordatorio,

        DateTime(2027, 1, 9, 7),
      );
    });

    test('Eventos anteriores conservan configuración automática', () {
      final evento = EventoAcademico.fromMap({
        'id': 1,

        'titulo': 'Evento anterior',

        'descripcion': '',

        'fecha_inicio': '2027-01-10',

        'fecha_fin': '2027-01-10',

        'tipo': 'evento',

        'hora_minutos': null,
      });

      expect(
        evento.recordatorio.modo,

        ModoRecordatorio.automatico,
      );

      expect(
        evento.fechaRecordatorio,

        DateTime(2027, 1, 9, 7),
      );
    });
  });
}