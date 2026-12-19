import 'dart:async';

import 'package:flutter/material.dart';

import '../modelos/tarea.dart';
import '../modelos/evento_academico.dart';

class TarjetaEstadoActividad extends StatefulWidget {
  final Tarea? tarea;

  final EventoAcademico? evento;

  final Widget child;

  final double radio;

  final EdgeInsetsGeometry margen;

  final Color? colorCategoria;

  final Color? fondoCategoria;

  // Tarjeta para tareas.
  const TarjetaEstadoActividad.tarea({
    super.key,
    required Tarea this.tarea,
    required this.child,
    this.radio = 18,
    this.margen = const EdgeInsets.only(bottom: 14),
  })  : evento = null,
        colorCategoria = null,
        fondoCategoria = null;

  // Tarjeta para eventos.
  const TarjetaEstadoActividad.evento({
    super.key,
    required EventoAcademico this.evento,
    required Color this.colorCategoria,
    required Color this.fondoCategoria,
    required this.child,
    this.radio = 14,
    this.margen = const EdgeInsets.only(bottom: 12),
  })  : tarea = null;

  @override
  State<TarjetaEstadoActividad> createState() =>
      _TarjetaEstadoActividadState();
}

class _TarjetaEstadoActividadState
    extends State<TarjetaEstadoActividad>
    with WidgetsBindingObserver {

  Timer? _temporizador;

  // Colores para actividades completadas.
  static const Color _fondoVerde =
  Color(0xFFE5F7ED);

  static const Color _bordeVerde =
  Color(0xFF9AD5B6);

  static const Color _textoVerde =
  Color(0xFF166534);

  // Colores para tareas atrasadas.
  static const Color _fondoRojo =
  Color(0xFFFFF0F0);

  static const Color _bordeRojo =
  Color(0xFFEFADAD);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _programarActualizacion();
  }

  @override
  void didUpdateWidget(
      covariant TarjetaEstadoActividad oldWidget,
      ) {
    super.didUpdateWidget(oldWidget);

    _programarActualizacion();
  }

  // Fecha en la que vence o finaliza la actividad.
  DateTime get _limite {
    final tarea = widget.tarea;

    if (tarea != null) {
      return tarea.limiteEntrega;
    }

    final evento = widget.evento!;

    // El evento abarca todo su último día.
    return DateTime(
      evento.fechaFin.year,
      evento.fechaFin.month,
      evento.fechaFin.day + 1,
    );
  }

  // Actualizar el color al llegar el vencimiento.
  void _programarActualizacion() {
    _temporizador?.cancel();

    if (widget.tarea?.completada == true) {
      return;
    }

    final ahora = DateTime.now();

    final restante = _limite.difference(ahora);

    if (restante <= Duration.zero) {
      return;
    }

    _temporizador = Timer(restante, () {
      if (!mounted) return;

      setState(() {});

      _programarActualizacion();
    });
  }

  // Actualizar al regresar a la aplicación.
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

  @override
  void dispose() {
    _temporizador?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  // Etiqueta para eventos finalizados.
  Widget _etiquetaFinalizado() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16,
      ),

      child: Align(
        alignment: Alignment.centerLeft,

        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),

          decoration: BoxDecoration(
            color: const Color(0xFFCDEEDD),

            borderRadius: BorderRadius.circular(20),
          ),

          child: const Text(
            'Finalizado',

            style: TextStyle(
              fontSize: 12,

              fontWeight: FontWeight.w600,

              color: _textoVerde,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color fondo = Colors.white;

    Color borde = Colors.transparent;

    bool eventoFinalizado = false;

    final tarea = widget.tarea;

    // Colores para tareas.
    if (tarea != null) {
      switch (tarea.estado) {
        case EstadoTarea.pendiente:
          fondo = Colors.white;
          borde = Colors.transparent;
          break;

        case EstadoTarea.completada:
          fondo = _fondoVerde;
          borde = _bordeVerde;
          break;

        case EstadoTarea.atrasada:
          fondo = _fondoRojo;
          borde = _bordeRojo;
          break;
      }
    }

    // Colores para eventos.
    else {
      eventoFinalizado =
      !DateTime.now().isBefore(_limite);

      if (eventoFinalizado) {
        fondo = _fondoVerde;
        borde = _bordeVerde;
      } else {
        fondo = Color.lerp(
          Colors.white,
          widget.fondoCategoria!,
          0.55,
        )!;

        borde = widget.colorCategoria!.withValues(
          alpha: 0.30,
        );
      }
    }

    return Card(
      color: fondo,

      surfaceTintColor: Colors.transparent,

      elevation: 0,

      margin: widget.margen,

      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(widget.radio),

        side: BorderSide(
          color: borde,
          width: 1,
        ),
      ),

      child: eventoFinalizado
          ? Column(
        crossAxisAlignment:
        CrossAxisAlignment.stretch,

        children: [
          widget.child,

          _etiquetaFinalizado(),
        ],
      )
          : widget.child,
    );
  }
}