import 'dart:async';

import 'package:flutter/material.dart';

import '../modelos/tarea.dart';
import '../modelos/filtro_fecha_tareas.dart';
import '../datos/repositorio_tareas.dart';
import '../tema/tema_unitask.dart';

import 'nueva_tarea.dart';
import 'campo_hora.dart';
import 'etiqueta_estado_tarea.dart';
import 'tarjeta_estado_actividad.dart';

enum AccionTarea {
  editar,
  eliminar,
}

class VistaTareas extends StatefulWidget {
  final String nombre;
  final RepositorioTareas repositorio;

  const VistaTareas({
    super.key,
    required this.nombre,
    required this.repositorio,
  });

  @override
  State<VistaTareas> createState() =>
      _VistaTareasState();
}

class _VistaTareasState extends State<VistaTareas>
    with WidgetsBindingObserver {

  List<Tarea> _tareas = [];

  bool _cargando = true;
  bool _ocupado = false;

  String? _error;

  // Filtros seleccionados.

  FiltroFechaTareas _filtroFecha =
      FiltroFechaTareas.todas;

  FiltroEstadoTareas _filtroEstado =
      FiltroEstadoTareas.todas;

  Timer? _temporizadorFiltro;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _cargarTareas();

    _programarCambioDia();
  }

  @override
  void dispose() {
    _temporizadorFiltro?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(
      AppLifecycleState state,
      ) {
    if (state == AppLifecycleState.resumed) {
      if (mounted) {
        setState(() {});
        _programarCambioDia();
      }
    } else {
      _temporizadorFiltro?.cancel();
    }
  }

  // Actualiza automáticamente el filtro
  // cuando comienza un nuevo día.

  void _programarCambioDia() {
    _temporizadorFiltro?.cancel();

    if (_filtroFecha == FiltroFechaTareas.todas) {
      return;
    }

    final ahora = DateTime.now();

    final siguienteDia = DateTime(
      ahora.year,
      ahora.month,
      ahora.day + 1,
    );

    _temporizadorFiltro = Timer(
      siguienteDia.difference(ahora),
          () {
        if (!mounted) return;

        setState(() {});

        _programarCambioDia();
      },
    );
  }

  // Obtiene las tareas que coinciden
  // con los dos filtros.

  List<Tarea> get _tareasFiltradas {
    final ahora = DateTime.now();

    return _tareas.where((tarea) {
      return coincideConFiltros(
        fechaEntrega: tarea.fechaEntrega,
        completada: tarea.completada,
        referencia: ahora,
        filtroFecha: _filtroFecha,
        filtroEstado: _filtroEstado,
      );
    }).toList();
  }

  // Cambia el filtro de fecha.

  void _cambiarFiltroFecha(
      FiltroFechaTareas filtro,
      ) {
    setState(() {
      _filtroFecha = filtro;
    });

    _programarCambioDia();
  }

  // Cambia el filtro de estado.

  void _cambiarFiltroEstado(
      FiltroEstadoTareas filtro,
      ) {
    setState(() {
      _filtroEstado = filtro;
    });
  }

  // Restablece ambos filtros.

  void _restablecerFiltros() {
    setState(() {
      _filtroFecha = FiltroFechaTareas.todas;

      _filtroEstado = FiltroEstadoTareas.todas;
    });

    _programarCambioDia();
  }

  // Recupera las tareas almacenadas.

  Future<void> _cargarTareas() async {
    if (!mounted) return;

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final tareas =
      await widget.repositorio.listar();

      if (!mounted) return;

      setState(() {
        _tareas = tareas;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'No se pudieron cargar las tareas.';
        _cargando = false;
      });
    }
  }

  // Evita operaciones simultáneas.

  Future<void> _ejecutarOperacion(
      Future<void> Function() operacion,
      ) async {
    if (_ocupado || _cargando) return;

    setState(() {
      _ocupado = true;
    });

    try {
      await operacion();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo completar la operación.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
        });
      }
    }
  }

  // Abre el formulario de edición.

  Future<void> _editarTarea(Tarea tarea) async {
    await _ejecutarOperacion(() async {
      final guardada =
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) => NuevaTareaScreen(
            tareaInicial: tarea,

            onGuardar: (tareaGuardada) async {
              final filas =
              await widget.repositorio.actualizar(
                tareaGuardada,
              );

              if (filas != 1) {
                throw StateError(
                  'No se pudo actualizar la tarea.',
                );
              }
            },
          ),
        ),
      );

      if (!mounted) return;

      if (guardada == true) {
        await _cargarTareas();
      }
    });
  }

  // Cambia el estado de una tarea.

  Future<void> _cambiarEstado(Tarea tarea) async {
    await _ejecutarOperacion(() async {
      final modificada = tarea.copyWith(
        completada: !tarea.completada,
      );

      final filas =
      await widget.repositorio.actualizar(
        modificada,
      );

      if (filas != 1) {
        throw StateError(
          'No se pudo cambiar el estado de la tarea.',
        );
      }

      if (!mounted) return;

      await _cargarTareas();
    });
  }

  // Elimina una tarea con confirmación.

  Future<void> _eliminarTarea(Tarea tarea) async {
    await _ejecutarOperacion(() async {
      final confirmar = await showDialog<bool>(
        context: context,

        builder: (context) {
          return AlertDialog(
            title: const Text('Eliminar tarea'),

            content: Text(
              '¿Estás seguro de que deseas eliminar '
                  '"${tarea.titulo}"? '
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
                  backgroundColor:
                  Theme.of(context).colorScheme.error,

                  foregroundColor:
                  Theme.of(context).colorScheme.onError,
                ),

                onPressed: () {
                  Navigator.of(context).pop(true);
                },

                child: const Text('Eliminar'),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmar != true) return;

      final id = tarea.id;

      if (id == null) {
        throw StateError(
          'La tarea no tiene identificador.',
        );
      }

      final filas =
      await widget.repositorio.eliminar(id);

      if (filas != 1) {
        throw StateError(
          'No se pudo eliminar la tarea.',
        );
      }

      if (!mounted) return;

      await _cargarTareas();
    });
  }

  // Formato de fecha.

  String _formatearFecha(DateTime fecha) {
    final dia =
    fecha.day.toString().padLeft(2, '0');

    final mes =
    fecha.month.toString().padLeft(2, '0');

    return '$dia/$mes/${fecha.year}';
  }

  // Filtro por fecha.

  Widget _construirFiltroFecha() {
    return PopupMenuButton<FiltroFechaTareas>(
      tooltip: 'Filtrar por fecha',

      initialValue: _filtroFecha,

      onSelected: _cambiarFiltroFecha,

      itemBuilder: (context) {
        return FiltroFechaTareas.values
            .map((filtro) {
          return CheckedPopupMenuItem<
              FiltroFechaTareas>(
            value: filtro,

            checked: _filtroFecha == filtro,

            child: Text(filtro.etiqueta),
          );
        }).toList();
      },

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: TemaUniTask.verdeAgua,
          ),
        ),

        child: Row(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.filter_list,
              size: 19,
              color: TemaUniTask.verdeAgua,
            ),

            const SizedBox(width: 6),

            Text(
              _filtroFecha.etiqueta,

              style: const TextStyle(
                color: TemaUniTask.verdeOscuro,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),

            const Icon(
              Icons.arrow_drop_down,
              color: TemaUniTask.verdeAgua,
            ),
          ],
        ),
      ),
    );
  }

  // Filtros por estado con selección única.

  Widget _construirFiltroEstado() {
    return Wrap(
      spacing: 8,

      runSpacing: 6,

      children: [
        for (final filtro in FiltroEstadoTareas.values)
          ChoiceChip(
            label: Text(filtro.etiqueta),

            selected: _filtroEstado == filtro,

            showCheckmark: true,

            checkmarkColor: Colors.white,

            backgroundColor: Colors.white,

            selectedColor: TemaUniTask.verdeAgua,

            labelStyle: TextStyle(
              fontSize: 12,

              fontWeight: FontWeight.w600,

              color: _filtroEstado == filtro
                  ? Colors.white
                  : TemaUniTask.verdeOscuro,
            ),

            side: BorderSide(
              color: _filtroEstado == filtro
                  ? TemaUniTask.verdeAgua
                  : const Color(0xFFB2DFDB),
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            onSelected: (_) {
              _cambiarFiltroEstado(filtro);
            },
          ),
      ],
    );
  }

  // Mensaje cuando no existen resultados.

  Widget _construirEstadoVacio() {
    final sinTareas = _tareas.isEmpty;

    return Card(
      color: Colors.white,

      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),

      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            Icon(
              sinTareas
                  ? Icons.assignment_turned_in_outlined
                  : Icons.search_off_outlined,

              size: 54,

              color: TemaUniTask.verdeAgua,
            ),

            const SizedBox(height: 14),

            Text(
              sinTareas
                  ? 'No tienes tareas registradas'
                  : 'No se encontraron tareas',

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: TemaUniTask.verdeOscuro,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              sinTareas
                  ? 'Registra una nueva tarea para comenzar.'
                  : 'No hay tareas que coincidan '
                  'con los filtros seleccionados.',

              textAlign: TextAlign.center,

              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),

            if (!sinTareas) ...[
              const SizedBox(height: 14),

              OutlinedButton.icon(
                onPressed: _restablecerFiltros,

                icon: const Icon(Icons.refresh),

                label: const Text(
                  'Restablecer filtros',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Tarjeta individual de cada tarea.

  Widget _construirTarjetaTarea(Tarea tarea) {
    return TarjetaEstadoActividad.tarea(
      tarea: tarea,

      margen: const EdgeInsets.only(bottom: 14),

      radio: 18,

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.stretch,

          children: [
            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Expanded(
                  child: Text(
                    tarea.titulo,

                    style: TextStyle(
                      fontSize: 17,

                      fontWeight: FontWeight.bold,

                      color: TemaUniTask.verdeOscuro,

                      decoration: tarea.completada
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),

                PopupMenuButton<AccionTarea>(
                  enabled: !_ocupado,

                  tooltip: 'Opciones de tarea',

                  icon: const Icon(Icons.more_vert),

                  onSelected: (accion) {
                    switch (accion) {
                      case AccionTarea.editar:
                        _editarTarea(tarea);
                        break;

                      case AccionTarea.eliminar:
                        _eliminarTarea(tarea);
                        break;
                    }
                  },

                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: AccionTarea.editar,

                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),

                          SizedBox(width: 12),

                          Text('Editar'),
                        ],
                      ),
                    ),

                    PopupMenuItem(
                      value: AccionTarea.eliminar,

                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),

                          SizedBox(width: 12),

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

            if (tarea.descripcion.isNotEmpty) ...[
              const SizedBox(height: 6),

              Text(
                tarea.descripcion,

                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Fecha de entrega.

            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,

                  size: 16,

                  color: TemaUniTask.verdeAgua,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    'Entrega: '
                        '${_formatearFecha(tarea.fechaEntrega)}',
                  ),
                ),
              ],
            ),

            // Hora de entrega.

            if (tarea.horaMinutos != null) ...[
              const SizedBox(height: 7),

              Row(
                children: [
                  const Icon(
                    Icons.access_time_outlined,

                    size: 16,

                    color: TemaUniTask.verdeAgua,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      CampoHora.formatear(
                        context,
                        tarea.horaMinutos!,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),

            // Estado y botón de acción.

            Wrap(
              spacing: 12,

              runSpacing: 8,

              crossAxisAlignment:
              WrapCrossAlignment.center,

              alignment: WrapAlignment.spaceBetween,

              children: [
                EtiquetaEstadoTarea(
                  tarea: tarea,
                ),

                if (tarea.completada)
                  OutlinedButton(
                    onPressed: _ocupado
                        ? null
                        : () => _cambiarEstado(tarea),

                    child: const Text(
                      'Marcar pendiente',
                    ),
                  )
                else
                  FilledButton(
                    onPressed: _ocupado
                        ? null
                        : () => _cambiarEstado(tarea),

                    child: const Text('Completar'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendientes = _tareas
        .where((tarea) => !tarea.completada)
        .length;

    final completadas = _tareas
        .where((tarea) => tarea.completada)
        .length;

    final tareasFiltradas = _tareasFiltradas;

    return SafeArea(
      bottom: false,

      child: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Text(
            'Hola, ${widget.nombre}',

            style: const TextStyle(
              fontSize: 26,

              fontWeight: FontWeight.bold,

              color: TemaUniTask.verdeOscuro,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Organiza tus actividades académicas.',
          ),

          const SizedBox(height: 24),

          if (_cargando)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (_error != null) ...[
            Text(
              _error!,

              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            FilledButton(
              onPressed: _cargarTareas,

              child: const Text('Reintentar'),
            ),
          ] else ...[
            // Contadores generales.

            Row(
              children: [
                Expanded(
                  child: _TarjetaResumen(
                    titulo: 'Pendientes',

                    cantidad: pendientes,

                    icono: Icons.assignment_outlined,

                    fondo: TemaUniTask.menta,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _TarjetaResumen(
                    titulo: 'Completadas',

                    cantidad: completadas,

                    icono: Icons.check_circle_outline,

                    fondo: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Encabezado y filtro de fecha.

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Mis tareas',

                    style: TextStyle(
                      fontSize: 21,

                      fontWeight: FontWeight.bold,

                      color: TemaUniTask.verdeOscuro,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                _construirFiltroFecha(),
              ],
            ),

            const SizedBox(height: 12),

            // Filtro de estado.

            _construirFiltroEstado(),

            const SizedBox(height: 10),

            // Número de resultados.

            Text(
              tareasFiltradas.length == 1
                  ? '1 tarea encontrada'
                  : '${tareasFiltradas.length} '
                  'tareas encontradas',

              style: const TextStyle(
                fontSize: 12,

                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 14),

            // Listado filtrado.

            if (tareasFiltradas.isEmpty)
              _construirEstadoVacio()
            else
              for (final tarea in tareasFiltradas)
                _construirTarjetaTarea(tarea),
          ],
        ],
      ),
    );
  }
}

// Componente reutilizable para los contadores.

class _TarjetaResumen extends StatelessWidget {
  final String titulo;
  final int cantidad;
  final IconData icono;
  final Color fondo;

  const _TarjetaResumen({
    required this.titulo,
    required this.cantidad,
    required this.icono,
    required this.fondo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: fondo,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Icon(
            icono,

            color: TemaUniTask.verdeAgua,

            size: 28,
          ),

          const SizedBox(height: 10),

          Text(
            '$cantidad',

            style: const TextStyle(
              fontSize: 32,

              fontWeight: FontWeight.bold,

              color: TemaUniTask.verdeOscuro,
            ),
          ),

          Text(titulo),
        ],
      ),
    );
  }
}