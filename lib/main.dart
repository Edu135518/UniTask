import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/unitask_app.dart';
import 'datos/base_datos_tareas.dart';
import 'datos/base_datos_eventos.dart';
import 'servicios/servicio_notificaciones.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const UniTaskApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_prepararRecordatorios());
  });
}

Future<void> _prepararRecordatorios() async {
  try {
    // Inicializar el servicio de notificaciones.
    final servicio = ServicioNotificaciones.instancia;

    await servicio.inicializar();

    final preferencias = SharedPreferencesAsync();

    const clave = 'permisos_recordatorios_solicitados';

    final solicitado =
        await preferencias.getBool(clave) ?? false;

    // Solicitar permisos una sola vez.
    if (!solicitado) {
      await preferencias.setBool(clave, true);

      final autorizado =
      await servicio.solicitarPermisos();

      debugPrint(
        autorizado
            ? 'UniTask: notificaciones autorizadas.'
            : 'UniTask: notificaciones no autorizadas.',
      );
    }

    // Sincronizar los recordatorios de tareas.
    await BaseDatosTareas.instancia
        .sincronizarRecordatorios();

    // Sincronizar los recordatorios de eventos académicos.
    await BaseDatosEventos.instancia
        .sincronizarRecordatorios();

  } catch (error) {
    debugPrint(
      'UniTask: no se pudieron preparar '
          'los recordatorios: $error',
    );
  }
}