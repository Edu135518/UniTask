import 'package:flutter/foundation.dart';

import '../modelos/evento_academico.dart';
import '../servicios/servicio_notificaciones.dart';

import 'base_datos_unitask.dart';
import 'repositorio_eventos.dart';

class BaseDatosEventos implements RepositorioEventos {
  BaseDatosEventos._();

  static final BaseDatosEventos instancia =
  BaseDatosEventos._();

  static const String _tabla = 'eventos';

  // Evita que varias operaciones de escritura
  // se ejecuten simultáneamente.

  Future<void> _cola = Future<void>.value();

  Future<T> _enCola<T>(
      Future<T> Function() operacion,
      ) {
    final trabajo = _cola.then(
          (_) => operacion(),
    );

    _cola = trabajo.then<void>(
          (_) {},

      onError: (
          Object error,
          StackTrace traza,
          ) {},
    );

    return trabajo;
  }

  // Ejecuta operaciones de notificaciones
  // sin perder el evento si ocurre un error.

  Future<void> _operacionNotificacion(
      Future<void> Function() operacion,
      ) async {
    try {
      await operacion();
    } catch (error) {
      debugPrint(
        'UniTask: error en recordatorio de evento: $error',
      );
    }
  }

  // Programa o actualiza el recordatorio.

  Future<void> _programarRecordatorio(
      EventoAcademico evento,
      ) async {
    final id = evento.id;

    if (id == null) return;

    await _operacionNotificacion(() async {
      await ServicioNotificaciones.instancia
          .programarEvento(
        id: id,

        titulo: evento.titulo,

        fechaInicio: evento.fechaInicio,

        horaMinutos: evento.horaMinutos,

        recordatorio: evento.recordatorio,
      );
    });
  }

  // Registrar un evento.

  @override
  Future<int> crear(EventoAcademico evento) {
    return _enCola(() async {
      final db =
      await BaseDatosUniTask.instancia.database;

      final datos = evento.toMap()
        ..remove('id');

      final id = await db.insert(
        _tabla,
        datos,
      );

      // Programa el recordatorio utilizando
      // el identificador asignado por SQLite.

      await _programarRecordatorio(
        evento.copyWith(id: id),
      );

      return id;
    });
  }

  // Recuperar los eventos registrados.

  @override
  Future<List<EventoAcademico>> listar() async {
    final db =
    await BaseDatosUniTask.instancia.database;

    final resultados = await db.query(
      _tabla,

      orderBy:
      'fecha_inicio ASC, fecha_fin ASC, id DESC',
    );

    return resultados
        .map(EventoAcademico.fromMap)
        .toList();
  }

  // Actualizar un evento.

  @override
  Future<int> actualizar(
      EventoAcademico evento,
      ) {
    return _enCola(() async {
      final id = evento.id;

      if (id == null) {
        throw ArgumentError(
          'El evento no tiene identificador.',
        );
      }

      final db =
      await BaseDatosUniTask.instancia.database;

      final datos = evento.toMap()
        ..remove('id');

      final filas = await db.update(
        _tabla,

        datos,

        where: 'id = ?',

        whereArgs: [id],
      );

      // Si el registro se actualizó,
      // reprograma su recordatorio.

      if (filas == 1) {
        await _programarRecordatorio(evento);
      }

      return filas;
    });
  }

  // Eliminar un evento.

  @override
  Future<int> eliminar(int id) {
    return _enCola(() async {
      final db =
      await BaseDatosUniTask.instancia.database;

      final filas = await db.delete(
        _tabla,

        where: 'id = ?',

        whereArgs: [id],
      );

      // Cancela el recordatorio asociado.

      if (filas == 1) {
        await _operacionNotificacion(() async {
          await ServicioNotificaciones.instancia
              .cancelarEvento(id);
        });
      }

      return filas;
    });
  }

  // Sincroniza los recordatorios al iniciar UniTask.

  Future<void> sincronizarRecordatorios() {
    return _enCola(() async {
      final servicio =
          ServicioNotificaciones.instancia;

      final eventos = await listar();

      final identificadores = <int>{
        for (final evento in eventos)
          if (evento.id != null)
            ServicioNotificaciones.idEvento(
              evento.id!,
            ),
      };

      final pendientes = <int>{};

      // Identifica recordatorios existentes
      // y elimina los que ya no tienen evento.

      await _operacionNotificacion(() async {
        final avisos =
        await servicio.obtenerPendientes();

        for (final aviso in avisos) {
          pendientes.add(aviso.id);

          // Los identificadores pares corresponden
          // a tareas y los impares a eventos.
          // Se excluye el identificador de pruebas.

          if (aviso.id.isOdd &&
              aviso.id != 2147483647 &&
              !identificadores.contains(aviso.id)) {

            final idEvento = (aviso.id - 1) ~/ 2;

            await servicio.cancelarEvento(
              idEvento,
            );
          }
        }
      });

      // Recupera los recordatorios futuros.

      for (final evento in eventos) {
        final id = evento.id;

        if (id == null) continue;

        final fechaAviso =
            evento.fechaRecordatorio;

        final idNotificacion =
        ServicioNotificaciones.idEvento(id);

        if (fechaAviso != null &&
            fechaAviso.isAfter(DateTime.now())) {

          await _programarRecordatorio(evento);
        } else if (
        pendientes.contains(idNotificacion)) {

          await _operacionNotificacion(() async {
            await servicio.cancelarEvento(id);
          });
        }
      }
    });
  }
}