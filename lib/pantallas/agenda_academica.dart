import 'package:flutter/material.dart';

import '../datos/repositorio_tareas.dart';
import '../datos/repositorio_eventos.dart';
import '../datos/base_datos_eventos.dart';

import '../modelos/tarea.dart';
import '../modelos/evento_academico.dart';
import '../modelos/tipo_evento.dart';

import '../tema/tema_unitask.dart';

import 'nuevo_evento.dart';
import 'campo_hora.dart';
import 'etiqueta_estado_tarea.dart';
import 'tarjeta_estado_actividad.dart';

class AgendaAcademica extends StatefulWidget {
  final RepositorioTareas repositorioTareas;

  final RepositorioEventos? repositorioEventos;

  final bool activa;

  const AgendaAcademica({
    super.key,
    required this.repositorioTareas,
    this.repositorioEventos,
    required this.activa,
  });

  @override
  State<AgendaAcademica> createState() =>
      _AgendaAcademicaState();
}

class _AgendaAcademicaState
    extends State<AgendaAcademica> {

  late DateTime _mesVisible;
  late DateTime _diaSeleccionado;

  List<Tarea> _tareas = [];
  List<EventoAcademico> _eventos = [];

  bool _cargando = false;
  bool _operando = false;

  String? _error;

  int _solicitud = 0;

  // Colores de las categorías.
  static const Color _azulEvento =
  Color(0xFF1976D2);

  static const Color _fondoEvento =
  Color(0xFFE3F2FD);

  static const Color _colorFeriado =
  Color(0xFFE65100);

  static const Color _fondoFeriado =
  Color(0xFFFFF3E0);

  static const Color _colorFestividad =
  Color(0xFFC2185B);

  static const Color _fondoFestividad =
  Color(0xFFFCE4EC);

  static const Color _colorOtro =
  Color(0xFF607D8B);

  static const Color _fondoOtro =
  Color(0xFFECEFF1);

  RepositorioEventos get _repositorioEventos =>
      widget.repositorioEventos ??
          BaseDatosEventos.instancia;

  static const List<String> _meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const List<String> _diasSemana = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  // Color correspondiente a cada categoría.
  Color _colorTipo(TipoEvento tipo) {
    switch (tipo) {
      case TipoEvento.evento:
        return _azulEvento;

      case TipoEvento.feriado:
        return _colorFeriado;

      case TipoEvento.festividad:
        return _colorFestividad;

      case TipoEvento.otro:
        return _colorOtro;
    }
  }

  // Fondo correspondiente a cada categoría.
  Color _fondoTipo(TipoEvento tipo) {
    switch (tipo) {
      case TipoEvento.evento:
        return _fondoEvento;

      case TipoEvento.feriado:
        return _fondoFeriado;

      case TipoEvento.festividad:
        return _fondoFestividad;

      case TipoEvento.otro:
        return _fondoOtro;
    }
  }

  // Icono correspondiente a cada categoría.
  IconData _iconoTipo(TipoEvento tipo) {
    switch (tipo) {
      case TipoEvento.evento:
        return Icons.event_outlined;

      case TipoEvento.feriado:
        return Icons.calendar_month_outlined;

      case TipoEvento.festividad:
        return Icons.celebration_outlined;

      case TipoEvento.otro:
        return Icons.calendar_today_outlined;
    }
  }

  @override
  void initState() {
    super.initState();

    final hoy = DateTime.now();

    _mesVisible = DateTime(
      hoy.year,
      hoy.month,
    );

    _diaSeleccionado = DateUtils.dateOnly(hoy);

    if (widget.activa) {
      _cargarDatos();
    }
  }

  @override
  void didUpdateWidget(
      covariant AgendaAcademica oldWidget,
      ) {
    super.didUpdateWidget(oldWidget);

    if (widget.activa &&
        (!oldWidget.activa ||
            oldWidget.repositorioTareas !=
                widget.repositorioTareas ||
            oldWidget.repositorioEventos !=
                widget.repositorioEventos)) {
      _cargarDatos();
    }
  }

  // Recuperar tareas y eventos almacenados.
  Future<void> _cargarDatos() async {
    final solicitudActual = ++_solicitud;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final tareas =
      await widget.repositorioTareas.listar();

      final eventos =
      await _repositorioEventos.listar();

      if (!mounted ||
          solicitudActual != _solicitud) {
        return;
      }

      setState(() {
        _tareas = tareas;
        _eventos = eventos;
        _cargando = false;
      });

    } catch (_) {
      if (!mounted ||
          solicitudActual != _solicitud) {
        return;
      }

      setState(() {
        _error = 'No se pudo cargar la agenda.';
        _cargando = false;
      });
    }
  }

  // Tareas correspondientes a un día.
  List<Tarea> _tareasDelDia(DateTime fecha) {
    return _tareas.where((tarea) {
      return DateUtils.isSameDay(
        tarea.fechaEntrega,
        fecha,
      );
    }).toList();
  }

  // Eventos correspondientes a un día.
  List<EventoAcademico> _eventosDelDia(
      DateTime fecha,
      ) {
    return _eventos.where((evento) {
      return evento.ocurreEn(fecha);
    }).toList();
  }

  // Tareas del mes visible.
  List<Tarea> get _tareasDelMes {
    return _tareas.where((tarea) {
      return tarea.fechaEntrega.year ==
          _mesVisible.year &&
          tarea.fechaEntrega.month ==
              _mesVisible.month;
    }).toList();
  }

  // Eventos del mes visible.
  List<EventoAcademico> get _eventosDelMes {
    return _eventos.where((evento) {
      return evento.coincideConMes(_mesVisible);
    }).toList();
  }

  // Navegación entre meses.
  void _cambiarMes(int desplazamiento) {
    final nuevoMes = DateTime(
      _mesVisible.year,
      _mesVisible.month + desplazamiento,
    );

    if (nuevoMes.year < 2000 ||
        nuevoMes.year > 2100) {
      return;
    }

    setState(() {
      _mesVisible = nuevoMes;
      _diaSeleccionado = nuevoMes;
    });
  }

  // Formato de fecha larga.
  String _formatearFecha(DateTime fecha) {
    final mes =
    _meses[fecha.month - 1].toLowerCase();

    return '${fecha.day} de $mes de ${fecha.year}';
  }

  // Formato de fecha corta.
  String _fechaCorta(DateTime fecha) {
    final dia = fecha.day
        .toString()
        .padLeft(2, '0');

    final mes = fecha.month
        .toString()
        .padLeft(2, '0');

    return '$dia/$mes/${fecha.year}';
  }

  // Formato del rango de fechas.
  String _formatearRango(EventoAcademico evento) {
    if (DateUtils.isSameDay(
      evento.fechaInicio,
      evento.fechaFin,
    )) {
      return _fechaCorta(evento.fechaInicio);
    }

    return '${_fechaCorta(evento.fechaInicio)}'
        ' - '
        '${_fechaCorta(evento.fechaFin)}';
  }

  // Registrar o editar eventos.
  Future<void> _abrirEvento({
    EventoAcademico? evento,
  }) async {
    if (_operando) return;

    setState(() {
      _operando = true;
    });

    EventoAcademico? eventoGuardado;

    try {
      final resultado =
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) => NuevoEventoScreen(
            fechaInicial: _diaSeleccionado,

            eventoInicial: evento,

            onGuardar: (nuevoEvento) async {
              if (evento == null) {
                await _repositorioEventos.crear(
                  nuevoEvento,
                );

              } else {
                final filas =
                await _repositorioEventos.actualizar(
                  nuevoEvento,
                );

                if (filas != 1) {
                  throw StateError(
                    'No se encontró el evento.',
                  );
                }
              }

              eventoGuardado = nuevoEvento;
            },
          ),
        ),
      );

      if (!mounted) return;

      final guardado = eventoGuardado;

      if (resultado == true && guardado != null) {
        final cambioFecha = evento == null ||
            !DateUtils.isSameDay(
              evento.fechaInicio,
              guardado.fechaInicio,
            ) ||
            !DateUtils.isSameDay(
              evento.fechaFin,
              guardado.fechaFin,
            );

        if (cambioFecha) {
          setState(() {
            _diaSeleccionado = guardado.fechaInicio;

            _mesVisible = DateTime(
              guardado.fechaInicio.year,
              guardado.fechaInicio.month,
            );
          });
        }

        await _cargarDatos();
      }

    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir el formulario.',
          ),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _operando = false;
        });
      }
    }
  }

  // Eliminar un evento con confirmación.
  Future<void> _eliminarEvento(
      EventoAcademico evento,
      ) async {
    final id = evento.id;

    if (_operando || id == null) return;

    setState(() {
      _operando = true;
    });

    try {
      final confirmado = await showDialog<bool>(
        context: context,

        builder: (context) => AlertDialog(
          title: const Text('Eliminar evento'),

          content: Text(
            '¿Estás seguro de que deseas eliminar '
                '"${evento.titulo}"? '
                'Esta acción no se puede deshacer.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },

              child: const Text('Cancelar'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,

                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.of(context).pop(true);
              },

              child: const Text('Eliminar'),
            ),
          ],
        ),
      );

      if (!mounted || confirmado != true) return;

      final filas =
      await _repositorioEventos.eliminar(id);

      if (filas != 1) {
        throw StateError(
          'No se encontró el evento.',
        );
      }

      if (!mounted) return;

      await _cargarDatos();

    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo eliminar el evento.',
          ),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _operando = false;
        });
      }
    }
  }

  // Indicador circular del calendario.
  Widget _indicador(Color color) {
    return Container(
      width: 6,
      height: 6,

      decoration: BoxDecoration(
        color: color,

        shape: BoxShape.circle,
      ),
    );
  }

  // Color del indicador en el día seleccionado.
  Color _colorIndicadorSeleccionado(TipoEvento tipo) {
    switch (tipo) {
      case TipoEvento.evento:
        return Colors.lightBlueAccent;

      case TipoEvento.feriado:
        return Colors.amberAccent;

      case TipoEvento.festividad:
        return Colors.pinkAccent.shade100;

      case TipoEvento.otro:
        return Colors.blueGrey.shade200;
    }
  }

  // Construir cada día del calendario.
  Widget _construirDia(DateTime fecha) {
    final seleccionada = DateUtils.isSameDay(
      fecha,
      _diaSeleccionado,
    );

    final esHoy = DateUtils.isSameDay(
      fecha,
      DateTime.now(),
    );

    final cantidadTareas =
        _tareasDelDia(fecha).length;

    final eventos = _eventosDelDia(fecha);

    final tipos = TipoEvento.values.where((tipo) {
      return eventos.any(
            (evento) => evento.tipo == tipo,
      );
    }).toList();

    final colores = <Color>[
      if (cantidadTareas > 0)
        seleccionada
            ? Colors.white
            : TemaUniTask.verdeAgua,

      for (final tipo in tipos)
        seleccionada
            ? _colorIndicadorSeleccionado(tipo)
            : _colorTipo(tipo),
    ];

    return Semantics(
      button: true,

      selected: seleccionada,

      label:
      '${_formatearFecha(fecha)}, '
          '$cantidadTareas tareas, '
          '${eventos.length} eventos',

      child: Material(
        color: seleccionada
            ? TemaUniTask.verdeAgua
            : Colors.transparent,

        borderRadius: BorderRadius.circular(12),

        child: InkWell(
          borderRadius: BorderRadius.circular(12),

          onTap: () {
            setState(() {
              _diaSeleccionado = fecha;
            });
          },

          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),

              border: esHoy && !seleccionada
                  ? Border.all(
                color: TemaUniTask.verdeAgua,

                width: 1.3,
              )
                  : null,
            ),

            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [
                Text(
                  '${fecha.day}',

                  style: TextStyle(
                    color: seleccionada
                        ? Colors.white
                        : TemaUniTask.verdeOscuro,

                    fontWeight: seleccionada
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),

                const SizedBox(height: 4),

                SizedBox(
                  height: 6,

                  child: FittedBox(
                    fit: BoxFit.scaleDown,

                    child: Row(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        for (
                        int i = 0;
                        i < colores.length;
                        i++
                        ) ...[
                          if (i > 0)
                            const SizedBox(width: 3),

                          _indicador(colores[i]),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Elemento de la leyenda.
  Widget _elementoLeyenda(
      String texto,
      Color color,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,

      children: [
        _indicador(color),

        const SizedBox(width: 6),

        Text(
          texto,

          style: const TextStyle(
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // Construir el calendario mensual.
  Widget _construirCalendario() {
    final primerDia = DateTime(
      _mesVisible.year,
      _mesVisible.month,
      1,
    );

    final diasDelMes = DateTime(
      _mesVisible.year,
      _mesVisible.month + 1,
      0,
    ).day;

    final desplazamiento =
        primerDia.weekday - 1;

    final totalCeldas =
        ((diasDelMes + desplazamiento + 6) ~/ 7) * 7;

    final puedeRetroceder =
        _mesVisible.year > 2000 ||
            _mesVisible.month > 1;

    final puedeAvanzar =
        _mesVisible.year < 2100 ||
            _mesVisible.month < 12;

    return Card(
      color: Colors.white,

      elevation: 0,

      margin: EdgeInsets.zero,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),

      child: Padding(
        padding: const EdgeInsets.all(12),

        child: Column(
          children: [
            // Navegación entre meses.
            Row(
              children: [
                IconButton(
                  tooltip: 'Mes anterior',

                  onPressed: puedeRetroceder
                      ? () => _cambiarMes(-1)
                      : null,

                  icon: const Icon(
                    Icons.chevron_left,

                    color: TemaUniTask.verdeAgua,
                  ),
                ),

                Expanded(
                  child: Text(
                    '${_meses[_mesVisible.month - 1]} '
                        '${_mesVisible.year}',

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 17,

                      fontWeight: FontWeight.bold,

                      color: TemaUniTask.verdeOscuro,
                    ),
                  ),
                ),

                IconButton(
                  tooltip: 'Mes siguiente',

                  onPressed: puedeAvanzar
                      ? () => _cambiarMes(1)
                      : null,

                  icon: const Icon(
                    Icons.chevron_right,

                    color: TemaUniTask.verdeAgua,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Días de la semana.
            Row(
              children: _diasSemana.map((dia) {
                return Expanded(
                  child: Text(
                    dia,

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      fontSize: 12,

                      color: Colors.grey.shade700,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 12),

            // Cuadrícula del calendario.
            GridView.builder(
              shrinkWrap: true,

              physics:
              const NeverScrollableScrollPhysics(),

              itemCount: totalCeldas,

              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,

                mainAxisExtent: 46,

                crossAxisSpacing: 3,

                mainAxisSpacing: 3,
              ),

              itemBuilder: (context, indice) {
                final dia =
                    indice - desplazamiento + 1;

                if (dia < 1 || dia > diasDelMes) {
                  return const SizedBox.shrink();
                }

                return _construirDia(
                  DateTime(
                    _mesVisible.year,
                    _mesVisible.month,
                    dia,
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Leyenda de categorías.
            Wrap(
              alignment: WrapAlignment.center,

              spacing: 14,

              runSpacing: 8,

              children: [
                _elementoLeyenda(
                  'Tareas',
                  TemaUniTask.verdeAgua,
                ),

                for (final tipo in TipoEvento.values)
                  _elementoLeyenda(
                    tipo.etiqueta,
                    _colorTipo(tipo),
                  ),
              ],
            ),

            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  // Tarjeta de resumen mensual.
  Widget _tarjetaResumen({
    required int cantidad,
    required String titulo,
    required IconData icono,
    required Color fondo,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: fondo,

        borderRadius: BorderRadius.circular(14),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            icono,

            color: color,

            size: 26,
          ),

          const SizedBox(height: 8),

          Text(
            '$cantidad',

            style: TextStyle(
              color: color,

              fontSize: 28,

              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            titulo,

            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // Resumen de tareas y eventos del mes.
  Widget _construirResumenMensual() {
    return Row(
      children: [
        Expanded(
          child: _tarjetaResumen(
            cantidad: _tareasDelMes.length,

            titulo: 'Tareas del mes',

            icono: Icons.assignment_outlined,

            fondo: TemaUniTask.menta,

            color: TemaUniTask.verdeOscuro,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _tarjetaResumen(
            cantidad: _eventosDelMes.length,

            titulo: 'Eventos del mes',

            icono: Icons.event_outlined,

            fondo: _fondoEvento,

            color: _azulEvento,
          ),
        ),
      ],
    );
  }

  // Etiqueta para las categorías.
  Widget _etiqueta({
    required String texto,
    required Color fondo,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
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

  // Fila reutilizable para mostrar la hora.
  Widget _filaHora({
    required String texto,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(
          Icons.access_time_outlined,

          size: 18,

          color: color,
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            texto,

            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  // Tarjeta de tarea con fondo según su estado.
  Widget _construirTarea(Tarea tarea) {
    final minutos = tarea.horaMinutos;

    return TarjetaEstadoActividad.tarea(
      tarea: tarea,

      margen: const EdgeInsets.only(bottom: 12),

      radio: 14,

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Título de la tarea.
            Row(
              children: [
                const Icon(
                  Icons.assignment_outlined,

                  color: TemaUniTask.verdeAgua,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    tarea.titulo,

                    style: TextStyle(
                      fontWeight: FontWeight.bold,

                      color: TemaUniTask.verdeOscuro,

                      decoration: tarea.completada
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
              ],
            ),

            // Descripción.
            if (tarea.descripcion.isNotEmpty) ...[
              const SizedBox(height: 10),

              Text(tarea.descripcion),
            ],

            // Hora de entrega.
            if (minutos != null) ...[
              const SizedBox(height: 12),

              _filaHora(
                texto: 'Entrega: ${CampoHora.formatear(
                  context,
                  minutos,
                )}',

                color: TemaUniTask.verdeAgua,
              ),
            ],

            const SizedBox(height: 12),

            // Estado de la tarea.
            EtiquetaEstadoTarea(
              tarea: tarea,
            ),
          ],
        ),
      ),
    );
  }

  // Tarjeta de evento con fondo según su categoría.
  Widget _construirEvento(
      EventoAcademico evento,
      ) {
    final color = _colorTipo(evento.tipo);

    final minutos = evento.horaMinutos;

    return TarjetaEstadoActividad.evento(
      evento: evento,

      colorCategoria: color,

      fondoCategoria: _fondoTipo(evento.tipo),

      margen: const EdgeInsets.only(bottom: 12),

      radio: 14,

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Título y opciones del evento.
            Row(
              children: [
                Icon(
                  _iconoTipo(evento.tipo),

                  color: color,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    evento.titulo,

                    style: TextStyle(
                      color: color,

                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                PopupMenuButton<String>(
                  enabled: !_operando,

                  tooltip: 'Opciones del evento',

                  onSelected: (opcion) {
                    if (opcion == 'editar') {
                      _abrirEvento(evento: evento);
                    }

                    if (opcion == 'eliminar') {
                      _eliminarEvento(evento);
                    }
                  },

                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'editar',

                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),

                          SizedBox(width: 10),

                          Text('Editar'),
                        ],
                      ),
                    ),

                    PopupMenuItem(
                      value: 'eliminar',

                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,

                            color: Colors.red,
                          ),

                          SizedBox(width: 10),

                          Text(
                            'Eliminar',

                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Descripción del evento.
            if (evento.descripcion.isNotEmpty) ...[
              const SizedBox(height: 6),

              Text(evento.descripcion),
            ],

            const SizedBox(height: 12),

            // Fecha o rango del evento.
            Row(
              children: [
                Icon(
                  Icons.date_range_outlined,

                  size: 18,

                  color: color,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    _formatearRango(evento),

                    style: const TextStyle(
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Hora del evento.
            _filaHora(
              texto: minutos == null
                  ? 'Todo el día'
                  : CampoHora.formatear(
                context,
                minutos,
              ),

              color: color,
            ),

            const SizedBox(height: 12),

            // Categoría del evento.
            _etiqueta(
              texto: evento.tipo.etiqueta,

              fondo: _fondoTipo(evento.tipo),

              color: color,
            ),
          ],
        ),
      ),
    );
  }

  // Estado vacío del día seleccionado.
  Widget _construirEstadoVacio() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(14),
      ),

      child: const Column(
        children: [
          Icon(
            Icons.event_available_outlined,

            color: TemaUniTask.verdeAgua,

            size: 42,
          ),

          SizedBox(height: 12),

          Text(
            'No hay actividades para este día.',

            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.error_outline,

                size: 45,

                color: TemaUniTask.verdeAgua,
              ),

              const SizedBox(height: 16),

              Text(
                _error!,

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              FilledButton(
                onPressed: _cargarDatos,

                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final tareasSeleccionadas =
    _tareasDelDia(_diaSeleccionado);

    final eventosSeleccionados =
    _eventosDelDia(_diaSeleccionado);

    return ListView(
      padding: const EdgeInsets.all(16),

      children: [
        const Text(
          'Agenda académica',

          style: TextStyle(
            fontSize: 24,

            fontWeight: FontWeight.bold,

            color: TemaUniTask.verdeOscuro,
          ),
        ),

        const SizedBox(height: 16),

        // Resumen mensual.
        _construirResumenMensual(),

        const SizedBox(height: 20),

        // Calendario.
        _construirCalendario(),

        const SizedBox(height: 16),

        // Botón para registrar eventos.
        SizedBox(
          height: 50,

          child: FilledButton.icon(
            onPressed: _operando
                ? null
                : () => _abrirEvento(),

            icon: const Icon(Icons.add),

            label: const Text(
              'Agregar nuevo evento',
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Fecha seleccionada.
        Text(
          _formatearFecha(_diaSeleccionado),

          style: const TextStyle(
            fontSize: 19,

            fontWeight: FontWeight.bold,

            color: TemaUniTask.verdeOscuro,
          ),
        ),

        const SizedBox(height: 12),

        // Actividades del día.
        if (tareasSeleccionadas.isEmpty &&
            eventosSeleccionados.isEmpty)
          _construirEstadoVacio()

        else ...[
          ...tareasSeleccionadas.map(
            _construirTarea,
          ),

          ...eventosSeleccionados.map(
            _construirEvento,
          ),
        ],
      ],
    );
  }
}