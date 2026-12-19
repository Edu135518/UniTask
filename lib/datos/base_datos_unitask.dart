import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class BaseDatosUniTask {
  BaseDatosUniTask._();

  static final BaseDatosUniTask instancia =
  BaseDatosUniTask._();

  Future<Database>? _apertura;

  Future<Database> get database =>
      _apertura ??= _abrirBaseDatos();

  Future<Database> _abrirBaseDatos() async {
    try {
      final directorio = await getDatabasesPath();

      final ruta = path.join(
        directorio,
        'unitask.db',
      );

      return await openDatabase(
        ruta,

        version: 5,

        onCreate: (db, version) async {
          await _crearTablaTareas(db);
          await _crearTablaEventos(db);
          await _migrarVersion3(db);
          await _migrarVersion4(db);
          await _migrarVersion5(db);
        },

        onUpgrade: (
            db,
            versionAnterior,
            versionNueva,
            ) async {
          if (versionAnterior < 2) {
            await _crearTablaEventos(db);
          }

          if (versionAnterior < 3) {
            await _migrarVersion3(db);
          }

          if (versionAnterior < 4) {
            await _migrarVersion4(db);
          }

          if (versionAnterior < 5) {
            await _migrarVersion5(db);
          }
        },
      );
    } catch (_) {
      _apertura = null;
      rethrow;
    }
  }

  // Tabla original de tareas.
  Future<void> _crearTablaTareas(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tareas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        titulo TEXT NOT NULL
          CHECK(length(trim(titulo)) > 0),

        descripcion TEXT NOT NULL DEFAULT '',

        fecha_entrega TEXT NOT NULL,

        completada INTEGER NOT NULL DEFAULT 0
          CHECK(completada IN (0, 1))
      )
    ''');
  }

  // Tabla original de eventos.
  Future<void> _crearTablaEventos(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS eventos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        titulo TEXT NOT NULL
          CHECK(length(trim(titulo)) > 0),

        descripcion TEXT NOT NULL DEFAULT '',

        fecha_inicio TEXT NOT NULL,

        fecha_fin TEXT NOT NULL,

        CHECK(fecha_fin >= fecha_inicio)
      )
    ''');
  }

  // Migración de categorías y horas.
  Future<void> _migrarVersion3(Database db) async {
    await db.execute('''
      ALTER TABLE tareas
      ADD COLUMN hora_minutos INTEGER
      CHECK(
        hora_minutos IS NULL
        OR hora_minutos BETWEEN 0 AND 1439
      )
    ''');

    await db.execute('''
      ALTER TABLE eventos
      ADD COLUMN hora_minutos INTEGER
      CHECK(
        hora_minutos IS NULL
        OR hora_minutos BETWEEN 0 AND 1439
      )
    ''');

    await db.execute('''
      ALTER TABLE eventos
      ADD COLUMN tipo TEXT NOT NULL DEFAULT 'evento'
      CHECK(tipo IN ('evento', 'feriado', 'otro'))
    ''');
  }

  // Migración para incorporar Festividad.
  Future<void> _migrarVersion4(Database db) async {
    final secuencias = await db.query(
      'sqlite_sequence',
      columns: ['seq'],
      where: 'name = ?',
      whereArgs: ['eventos'],
    );

    final secuenciaAnterior = secuencias.isEmpty
        ? 0
        : secuencias.first['seq'] as int;

    await db.execute('''
      CREATE TABLE eventos_v4 (
        id INTEGER PRIMARY KEY AUTOINCREMENT,

        titulo TEXT NOT NULL
          CHECK(length(trim(titulo)) > 0),

        descripcion TEXT NOT NULL DEFAULT '',

        fecha_inicio TEXT NOT NULL,

        fecha_fin TEXT NOT NULL,

        hora_minutos INTEGER
          CHECK(
            hora_minutos IS NULL
            OR hora_minutos BETWEEN 0 AND 1439
          ),

        tipo TEXT NOT NULL DEFAULT 'evento'
          CHECK(
            tipo IN (
              'evento',
              'feriado',
              'festividad',
              'otro'
            )
          ),

        CHECK(fecha_fin >= fecha_inicio)
      )
    ''');

    await db.execute('''
      INSERT INTO eventos_v4 (
        id,
        titulo,
        descripcion,
        fecha_inicio,
        fecha_fin,
        hora_minutos,
        tipo
      )
      SELECT
        id,
        titulo,
        descripcion,
        fecha_inicio,
        fecha_fin,
        hora_minutos,
        tipo
      FROM eventos
    ''');

    await db.execute('DROP TABLE eventos');

    await db.execute('''
      ALTER TABLE eventos_v4
      RENAME TO eventos
    ''');

    if (secuenciaAnterior > 0) {
      final filas = await db.rawUpdate(
        '''
        UPDATE sqlite_sequence
        SET seq = MAX(seq, ?)
        WHERE name = ?
        ''',
        [secuenciaAnterior, 'eventos'],
      );

      if (filas == 0) {
        await db.insert(
          'sqlite_sequence',
          {
            'name': 'eventos',
            'seq': secuenciaAnterior,
          },
        );
      }
    }
  }

  // Migración para recordatorios personalizados.
  Future<void> _migrarVersion5(Database db) async {
    for (final tabla in ['tareas', 'eventos']) {
      await db.execute('''
        ALTER TABLE $tabla
        ADD COLUMN modo_recordatorio TEXT
        NOT NULL DEFAULT 'automatico'
        CHECK(
          modo_recordatorio IN (
            'automatico',
            'personalizado',
            'desactivado'
          )
        )
      ''');

      await db.execute('''
        ALTER TABLE $tabla
        ADD COLUMN minutos_antes INTEGER
        NOT NULL DEFAULT 60
        CHECK(
          minutos_antes IN (
            5, 15, 30, 60, 120, 1440, 2880
          )
        )
      ''');
    }
  }
}