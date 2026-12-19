import 'package:flutter_test/flutter_test.dart';

import 'package:unitask/modelos/evento_academico.dart';

void main() {
  group('Modelo EventoAcademico', () {
    test('Crea correctamente un evento', () {
      final evento = EventoAcademico(
        titulo: 'Exámenes finales',

        descripcion: 'Evaluaciones universitarias',

        fechaInicio: DateTime(2030, 12, 20),

        fechaFin: DateTime(2030, 12, 23),
      );

      expect(evento.titulo, 'Exámenes finales');

      expect(
        evento.fechaInicio,
        DateTime(2030, 12, 20),
      );

      expect(
        evento.fechaFin,
        DateTime(2030, 12, 23),
      );
    });

    test('Rechaza un título vacío', () {
      expect(
            () => EventoAcademico(
          titulo: '   ',

          fechaInicio: DateTime(2030, 12, 20),

          fechaFin: DateTime(2030, 12, 23),
        ),

        throwsArgumentError,
      );
    });

    test('Rechaza un rango de fechas incorrecto', () {
      expect(
            () => EventoAcademico(
          titulo: 'Evento de prueba',

          fechaInicio: DateTime(2030, 12, 23),

          fechaFin: DateTime(2030, 12, 20),
        ),

        throwsArgumentError,
      );
    });

    test('Detecta todos los días de un evento', () {
      final evento = EventoAcademico(
        titulo: 'Semana académica',

        fechaInicio: DateTime(2030, 12, 20),

        fechaFin: DateTime(2030, 12, 23),
      );

      expect(
        evento.ocurreEn(DateTime(2030, 12, 20)),
        isTrue,
      );

      expect(
        evento.ocurreEn(DateTime(2030, 12, 21)),
        isTrue,
      );

      expect(
        evento.ocurreEn(DateTime(2030, 12, 23)),
        isTrue,
      );

      expect(
        evento.ocurreEn(DateTime(2030, 12, 24)),
        isFalse,
      );
    });

    test('Permite eventos de un solo día', () {
      final evento = EventoAcademico(
        titulo: 'Exposición',

        fechaInicio: DateTime(2030, 12, 20),

        fechaFin: DateTime(2030, 12, 20),
      );

      expect(
        evento.ocurreEn(DateTime(2030, 12, 20)),
        isTrue,
      );

      expect(
        evento.ocurreEn(DateTime(2030, 12, 21)),
        isFalse,
      );
    });

    test('Detecta eventos que abarcan dos meses', () {
      final evento = EventoAcademico(
        titulo: 'Periodo académico',

        fechaInicio: DateTime(2030, 12, 30),

        fechaFin: DateTime(2031, 1, 3),
      );

      expect(
        evento.coincideConMes(
          DateTime(2030, 12),
        ),
        isTrue,
      );

      expect(
        evento.coincideConMes(
          DateTime(2031, 1),
        ),
        isTrue,
      );

      expect(
        evento.coincideConMes(
          DateTime(2031, 2),
        ),
        isFalse,
      );
    });

    test('Convierte y recupera los datos del evento', () {
      final original = EventoAcademico(
        id: 1,

        titulo: 'Evento de prueba',

        descripcion: 'Descripción',

        fechaInicio: DateTime(2030, 12, 20),

        fechaFin: DateTime(2030, 12, 23),
      );

      final recuperado =
      EventoAcademico.fromMap(original.toMap());

      expect(recuperado.id, original.id);

      expect(recuperado.titulo, original.titulo);

      expect(
        recuperado.descripcion,
        original.descripcion,
      );

      expect(
        recuperado.fechaInicio,
        original.fechaInicio,
      );

      expect(
        recuperado.fechaFin,
        original.fechaFin,
      );
    });

    test('Edita un evento conservando su identificador', () {
      final original = EventoAcademico(
        id: 10,

        titulo: 'Evento original',

        fechaInicio: DateTime(2030, 12, 20),

        fechaFin: DateTime(2030, 12, 23),
      );

      final modificado = original.copyWith(
        titulo: 'Evento editado',
      );

      expect(modificado.id, 10);

      expect(modificado.titulo, 'Evento editado');

      expect(original.titulo, 'Evento original');

      expect(
        modificado.fechaInicio,
        original.fechaInicio,
      );
    });
  });
}