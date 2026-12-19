import 'dart:async';

import 'package:flutter/material.dart';

import '../modelos/tarea.dart';
import '../tema/tema_unitask.dart';

class EtiquetaEstadoTarea extends StatefulWidget {
  final Tarea tarea;

  const EtiquetaEstadoTarea({
    super.key,
    required this.tarea,
  });

  @override
  State<EtiquetaEstadoTarea> createState() =>
      _EtiquetaEstadoTareaState();
}

class _EtiquetaEstadoTareaState
    extends State<EtiquetaEstadoTarea>
    with WidgetsBindingObserver {

  Timer? _temporizador;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _programarActualizacion();
  }

  @override
  void didUpdateWidget(
      covariant EtiquetaEstadoTarea oldWidget,
      ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tarea != widget.tarea) {
      _programarActualizacion();
    }
  }

  // Actualiza el estado al volver a la aplicación.
  @override
  void didChangeAppLifecycleState(
      AppLifecycleState state,
      ) {
    if (state == AppLifecycleState.resumed) {
      if (!mounted) return;

      setState(() {});

      _programarActualizacion();
    } else if (
    state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _temporizador?.cancel();
    }
  }

  // Actualiza la etiqueta al llegar el vencimiento.
  void _programarActualizacion() {
    _temporizador?.cancel();

    final ahora = DateTime.now();

    final tarea = widget.tarea;

    if (tarea.estadoEn(ahora) !=
        EstadoTarea.pendiente) {
      return;
    }

    final restante =
    tarea.limiteEntrega.difference(ahora);

    _temporizador = Timer(restante, () {
      if (!mounted) return;

      setState(() {});

      _programarActualizacion();
    });
  }

  @override
  void dispose() {
    _temporizador?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estado = widget.tarea.estado;

    final String texto;
    final Color fondo;
    final Color color;

    switch (estado) {
      case EstadoTarea.pendiente:
        texto = 'Pendiente';
        fondo = Colors.orange.shade50;
        color = Colors.orange.shade900;
        break;

      case EstadoTarea.atrasada:
        texto = 'Atrasada';
        fondo = Colors.red.shade50;
        color = Colors.red.shade900;
        break;

      case EstadoTarea.completada:
        texto = 'Completada';
        fondo = TemaUniTask.menta;
        color = TemaUniTask.verdeOscuro;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),

      decoration: BoxDecoration(
        color: fondo,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        texto,

        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}