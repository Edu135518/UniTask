import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../modelos/tarea.dart';

import '../servicios/servicio_notificaciones.dart';

import 'repositorio_tareas.dart';
import 'base_datos_unitask.dart';

class BaseDatosTareas implements RepositorioTareas {
  BaseDatosTareas._();

  static final BaseDatosTareas instancia =
  BaseDatosTareas._();

  static const String _tablaTareas = 'tareas';

  final _notificaciones =
      ServicioNotificaciones.instancia;

  Future<void> _cola = Future<void>.value();

  Future<Database> get _database {
    return BaseDatosUniTask.instancia.database;
  }

  // Evita que varias modificaciones interfieran
  // entre sí al programar recordatorios.
  Future<T> _enCola<T>(
      Future<T> Function() accion,
      ) {
    final trabajo = _cola.then((_) => accion());

    _cola = trabajo.then<void>(
          (_) {},
      onError: (Object error, StackTrace traza) {},
    );

    return trabajo;
  }

  // Protege el almacenamiento si Android rechaza
  // una notificación.
  Future<void> _operacionNotificacion(
      Future<void> Function() accion,
      ) async {
    try {
      await accion();
    } catch (error) {
      debugPrint(
        'UniTask: error de recordatorio: $error',
      );
    }
  }

  Future<void> _programarRecordatorio(
      Tarea tarea,
      ) async {
    final id = tarea.id;

    if (id == null) return;

    await _operacionNotificacion(() async {
      await _notificaciones.programarTarea(
        id: id,
        titulo: tarea.titulo,
        fechaEntrega: tarea.fechaEntrega,
        horaMinutos: tarea.horaMinutos,
        completada: tarea.completada,
        recordatorio: tarea.recordatorio,
      );
    });
  }

  // Registra una tarea y programa su recordatorio.
  @override
  Future<int> crear(Tarea tarea) {
    return _enCola(() async {
      final db = await _database;

      final datos = tarea.toMap()..remove('id');

      final id = await db.insert(
        _tablaTareas,
        datos,
      );

      await _programarRecordatorio(
        tarea.copyWith(id: id),
      );

      return id;
    });
  }

  // Consulta las tareas registradas.
  @override
  Future<List<Tarea>> listar() async {
    final db = await _database;

    final registros = await db.query(
      _tablaTareas,
      orderBy:
      'completada ASC, fecha_entrega ASC, id DESC',
    );

    return registros.map(Tarea.fromMap).toList();
  }

  // Actualiza la tarea y su recordatorio.
  @override
  Future<int> actualizar(Tarea tarea) {
    return _enCola(() async {
      final id = tarea.id;

      if (id == null) {
        throw ArgumentError(
          'La tarea necesita un identificador.',
        );
      }

      final db = await _database;

      final datos = tarea.toMap()..remove('id');

      final filas = await db.update(
        _tablaTareas,
        datos,

        where: 'id = ?',
        whereArgs: [id],
      );

      if (filas == 1) {
        await _programarRecordatorio(tarea);
      }

      return filas;
    });
  }

  // Elimina la tarea y cancela su aviso.
  @override
  Future<int> eliminar(int id) {
    return _enCola(() async {
      final db = await _database;

      final filas = await db.delete(
        _tablaTareas,

        where: 'id = ?',
        whereArgs: [id],
      );

      if (filas == 1) {
        await _operacionNotificacion(() async {
          await _notificaciones.cancelarTarea(id);
        });
      }

      return filas;
    });
  }

  // Recupera los recordatorios de tareas almacenadas.
  Future<void> sincronizarRecordatorios() {
    return _enCola(() async {
      final tareas = await listar();

      final ids = tareas
          .map((tarea) => tarea.id)
          .whereType<int>()
          .toSet();

      final pendientes =
      await _notificaciones.obtenerPendientes();

      final idsPendientes =
      pendientes.map((aviso) => aviso.id).toSet();

      // Elimina avisos huérfanos de tareas.
      for (final aviso in pendientes) {
        if (aviso.id.isEven &&
            !ids.contains(aviso.id ~/ 2)) {
          await _operacionNotificacion(() async {
            await _notificaciones.cancelarTarea(
              aviso.id ~/ 2,
            );
          });
        }
      }

      // Recupera o cancela avisos según el estado actual.
      for (final tarea in tareas) {
        final id = tarea.id;

        if (id == null) continue;

        final aviso = tarea.fechaRecordatorio;

        if (aviso != null &&
            aviso.isAfter(DateTime.now())) {

          await _programarRecordatorio(tarea);

        } else if (tarea.completada ||
            idsPendientes.contains(
              ServicioNotificaciones.idTarea(id),
            )) {

          await _operacionNotificacion(() async {
            await _notificaciones.cancelarTarea(id);
          });
        }
      }
    });
  }
}