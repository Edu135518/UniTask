

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as datos_tz;
import 'package:timezone/timezone.dart' as tz;

import '../modelos/configuracion_recordatorio.dart';

class ServicioNotificaciones {
  ServicioNotificaciones._();

  static final ServicioNotificaciones instancia =
  ServicioNotificaciones._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  Future<void>? _inicio;

  bool _inicializado = false;

  static const int _idPrueba = 2147483647;

  // Iconos personalizados de las notificaciones.
  static const String _iconoPequeno =
      'ic_stat_unitask';

  static const String _iconoGrande =
      'unitask_notification_logo';

  bool get _esAndroid =>
      !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android;

  // Apariencia y configuración de las notificaciones.
  static const NotificationDetails _detalles =
  NotificationDetails(
    android: AndroidNotificationDetails(
      'unitask_recordatorios',
      'Recordatorios de UniTask',

      channelDescription:
      'Recordatorios de tareas y eventos académicos.',

      // Icono pequeño para la barra de estado.
      icon: _iconoPequeno,

      // Mascota de UniTask como icono grande.
      largeIcon: DrawableResourceAndroidBitmap(
        _iconoGrande,
      ),

      // Color representativo de UniTask.
      color: Color(0xFF009688),

      importance: Importance.high,
      priority: Priority.high,

      playSound: true,
      enableVibration: true,

      visibility: NotificationVisibility.private,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin get _android {
    final android =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) {
      throw UnsupportedError(
        'Las notificaciones requieren Android.',
      );
    }

    return android;
  }

  // Inicialización segura del servicio.
  Future<void> inicializar() async {
    if (_inicializado) return;

    final inicio = _inicio ??= _inicializar();

    try {
      await inicio;
    } finally {
      if (identical(_inicio, inicio)) {
        _inicio = null;
      }
    }
  }

  Future<void> _inicializar() async {
    if (!_esAndroid) {
      throw UnsupportedError(
        'Esta versión está preparada para Android.',
      );
    }

    datos_tz.initializeTimeZones();

    final zona =
    await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(
      tz.getLocation(zona.identifier),
    );

    final resultado = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(
          _iconoPequeno,
        ),
      ),
    );

    if (resultado == false) {
      throw StateError(
        'No se pudieron inicializar las notificaciones.',
      );
    }

    _inicializado = true;
  }

  // Comprueba los permisos de notificaciones.
  Future<bool> notificacionesHabilitadas() async {
    await inicializar();

    return await _android.areNotificationsEnabled() ??
        false;
  }

  // Solicita permisos al usuario.
  Future<bool> solicitarPermisos() async {
    await inicializar();

    if (!await notificacionesHabilitadas()) {
      await _android.requestNotificationsPermission();
    }

    if (!await notificacionesHabilitadas()) {
      return false;
    }

    final permiteExactas =
        await _android.canScheduleExactNotifications() ??
            false;

    if (!permiteExactas) {
      await _android.requestExactAlarmsPermission();
    }

    return true;
  }

  // Identificadores independientes.
  static int idTarea(int id) => id * 2;

  static int idEvento(int id) => id * 2 + 1;

  // Calcula el recordatorio automático.
  static DateTime calcularFechaAviso(
      DateTime fechaActividad,
      int? horaMinutos,
      ) {
    return const ConfiguracionRecordatorio()
        .calcularFechaAviso(
      fechaActividad,
      horaMinutos,
    )!;
  }

  // Programa una notificación.
  Future<bool> _programar({
    required int id,
    required String titulo,
    required String mensaje,
    required tz.TZDateTime fecha,
  }) async {
    await inicializar();

    if (!await notificacionesHabilitadas()) {
      throw StateError(
        'El usuario no ha autorizado las notificaciones.',
      );
    }

    final exacta =
        await _android.canScheduleExactNotifications() ??
            false;

    Future<void> programarConModo(
        AndroidScheduleMode modo,
        ) {
      return _plugin.zonedSchedule(
        id: id,
        title: titulo,
        body: mensaje,
        scheduledDate: fecha,

        notificationDetails: _detalles,

        androidScheduleMode: modo,
      );
    }

    if (exacta) {
      try {
        await programarConModo(
          AndroidScheduleMode.exactAllowWhileIdle,
        );

        debugPrint(
          'UniTask: aviso exacto $id programado para $fecha',
        );

        return true;
      } on PlatformException catch (error) {
        if (error.code != 'exact_alarms_not_permitted') {
          rethrow;
        }
      }
    }

    // Android puede retrasar este aviso.
    await programarConModo(
      AndroidScheduleMode.inexactAllowWhileIdle,
    );

    debugPrint(
      'UniTask: aviso aproximado $id programado para $fecha',
    );

    return false;
  }

  // Programa un aviso según la fecha calculada.
  Future<void> _programarActividad({
    required int id,
    required String titulo,
    required String mensaje,
    required DateTime? fechaAviso,
  }) async {
    await inicializar();

    // Cancela la programación anterior.
    await _plugin.cancel(id: id);

    if (fechaAviso == null) {
      debugPrint(
        'UniTask: recordatorio $id cancelado',
      );

      return;
    }

    final fecha = tz.TZDateTime.from(
      fechaAviso,
      tz.local,
    );

    if (!fecha.isAfter(tz.TZDateTime.now(tz.local))) {
      debugPrint(
        'UniTask: recordatorio $id vencido',
      );

      return;
    }

    await _programar(
      id: id,
      titulo: titulo,
      mensaje: mensaje,
      fecha: fecha,
    );
  }

  // Programa el aviso de una tarea.
  Future<void> programarTarea({
    required int id,
    required String titulo,
    required DateTime fechaEntrega,

    int? horaMinutos,

    bool completada = false,

    ConfiguracionRecordatorio recordatorio =
    const ConfiguracionRecordatorio(),
  }) async {
    final aviso = completada
        ? null
        : recordatorio.calcularFechaAviso(
      fechaEntrega,
      horaMinutos,
    );

    await _programarActividad(
      id: idTarea(id),
      titulo: 'Tarea pendiente',
      mensaje: 'Recuerda entregar: $titulo',
      fechaAviso: aviso,
    );
  }

  // Prepara un único aviso por evento.
  Future<void> programarEvento({
    required int id,
    required String titulo,
    required DateTime fechaInicio,

    int? horaMinutos,

    ConfiguracionRecordatorio recordatorio =
    const ConfiguracionRecordatorio(),
  }) async {
    await _programarActividad(
      id: idEvento(id),
      titulo: 'Recordatorio de agenda',
      mensaje: 'Próximo evento: $titulo',

      fechaAviso: recordatorio.calcularFechaAviso(
        fechaInicio,
        horaMinutos,
      ),
    );
  }

  // Cancela una tarea.
  Future<void> cancelarTarea(int id) async {
    await inicializar();

    await _plugin.cancel(
      id: idTarea(id),
    );

    debugPrint(
      'UniTask: recordatorio de tarea $id cancelado',
    );
  }

  // Cancela un evento.
  Future<void> cancelarEvento(int id) async {
    await inicializar();

    await _plugin.cancel(
      id: idEvento(id),
    );
  }

  // Consulta los recordatorios pendientes.
  Future<List<PendingNotificationRequest>>
  obtenerPendientes() async {
    await inicializar();

    return _plugin.pendingNotificationRequests();
  }

  // Prueba independiente de 30 segundos.
  Future<bool> programarPrueba() async {
    await inicializar();

    await _plugin.cancel(id: _idPrueba);

    return _programar(
      id: _idPrueba,

      titulo: 'UniTask',

      mensaje:
      '¡Los recordatorios funcionan correctamente!',

      fecha: tz.TZDateTime.now(tz.local).add(
        const Duration(seconds: 30),
      ),
    );
  }
}