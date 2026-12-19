import 'package:flutter/material.dart';

import '../modelos/evento_academico.dart';
import '../modelos/tipo_evento.dart';
import '../modelos/configuracion_recordatorio.dart';

import '../tema/tema_unitask.dart';

import 'campo_hora.dart';

class NuevoEventoScreen extends StatefulWidget {
  final Future<void> Function(EventoAcademico) onGuardar;

  final DateTime fechaInicial;

  final EventoAcademico? eventoInicial;

  const NuevoEventoScreen({
    super.key,
    required this.onGuardar,
    required this.fechaInicial,
    this.eventoInicial,
  });

  @override
  State<NuevoEventoScreen> createState() =>
      _NuevoEventoScreenState();
}

class _NuevoEventoScreenState
    extends State<NuevoEventoScreen> {

  final _formKey = GlobalKey<FormState>();

  final _tituloController = TextEditingController();

  final _descripcionController =
  TextEditingController();

  final _fechaController = TextEditingController();

  late DateTimeRange _rango;

  TipoEvento _tipo = TipoEvento.evento;

  int? _horaMinutos;

  // Configuración inicial del recordatorio.

  ConfiguracionRecordatorio _recordatorio =
  const ConfiguracionRecordatorio();

  bool _guardando = false;

  String? _error;

  bool get _editando =>
      widget.eventoInicial != null;

  @override
  void initState() {
    super.initState();

    final evento = widget.eventoInicial;

    if (evento != null) {
      _tituloController.text = evento.titulo;

      _descripcionController.text =
          evento.descripcion;

      _tipo = evento.tipo;

      _horaMinutos = evento.horaMinutos;

      _recordatorio = evento.recordatorio;

      _rango = DateTimeRange(
        start: evento.fechaInicio,

        end: evento.fechaFin,
      );
    } else {
      final hoy =
      DateUtils.dateOnly(DateTime.now());

      final fecha = DateUtils.dateOnly(
        widget.fechaInicial,
      );

      final fechaValida = fecha.isBefore(hoy)
          ? hoy
          : fecha;

      _rango = DateTimeRange(
        start: fechaValida,

        end: fechaValida,
      );
    }

    _actualizarFechaVisible();
  }

  @override
  void dispose() {
    _tituloController.dispose();

    _descripcionController.dispose();

    _fechaController.dispose();

    super.dispose();
  }

  // Formato de fechas.

  String _formatearFecha(DateTime fecha) {
    final dia =
    fecha.day.toString().padLeft(2, '0');

    final mes =
    fecha.month.toString().padLeft(2, '0');

    return '$dia/$mes/${fecha.year}';
  }

  // Formato de la fecha y hora del recordatorio.

  String _formatearAviso(DateTime fecha) {
    final minutos =
        fecha.hour * 60 + fecha.minute;

    final hora = CampoHora.formatear(
      context,
      minutos,
    );

    return '${_formatearFecha(fecha)} a las $hora';
  }

  // Actualiza las fechas mostradas.

  void _actualizarFechaVisible() {
    if (DateUtils.isSameDay(
      _rango.start,
      _rango.end,
    )) {
      _fechaController.text =
          _formatearFecha(_rango.start);
    } else {
      _fechaController.text =
      '${_formatearFecha(_rango.start)}'
          ' - '
          '${_formatearFecha(_rango.end)}';
    }
  }

  // Selecciona el rango de fechas.

  Future<void> _seleccionarFechas() async {
    if (_guardando) return;

    final hoy =
    DateUtils.dateOnly(DateTime.now());

    final ultimaFecha =
    DateTime(2100, 12, 31);

    DateTime inicio = _rango.start;

    DateTime fin = _rango.end;

    if (inicio.isBefore(hoy) ||
        inicio.isAfter(ultimaFecha)) {
      inicio = hoy;
    }

    if (fin.isBefore(inicio) ||
        fin.isAfter(ultimaFecha)) {
      fin = inicio;
    }

    final rango = await showDateRangePicker(
      context: context,

      locale: const Locale('es', 'EC'),

      firstDate: hoy,

      lastDate: ultimaFecha,

      initialDateRange: DateTimeRange(
        start: inicio,

        end: fin,
      ),

      helpText: 'Seleccionar fechas del evento',

      cancelText: 'Cancelar',

      confirmText: 'Aceptar',

      saveText: 'Aceptar',
    );

    if (!mounted || rango == null) return;

    setState(() {
      _rango = rango;

      _error = null;

      _actualizarFechaVisible();
    });
  }

  // Conserva las fechas originales al editar.

  bool _conservaRangoOriginal() {
    final evento = widget.eventoInicial;

    if (evento == null) return false;

    return DateUtils.isSameDay(
      _rango.start,
      evento.fechaInicio,
    ) &&
        DateUtils.isSameDay(
          _rango.end,
          evento.fechaFin,
        );
  }

  // Validación de fechas.

  String? _validarFechas() {
    final hoy =
    DateUtils.dateOnly(DateTime.now());

    if (_rango.end.isBefore(_rango.start)) {
      return 'La fecha final no puede ser anterior a la inicial';
    }

    if (_rango.start.isBefore(hoy) &&
        !_conservaRangoOriginal()) {
      return 'No puedes seleccionar fechas pasadas';
    }

    return null;
  }

  // Fecha calculada del recordatorio.

  DateTime? get _fechaRecordatorio {
    return _recordatorio.calcularFechaAviso(
      _rango.start,

      _horaMinutos,
    );
  }

  // Título informativo.

  String get _tituloRecordatorio {
    switch (_recordatorio.modo) {
      case ModoRecordatorio.automatico:
        return 'Recordatorio automático';

      case ModoRecordatorio.personalizado:
        return 'Recordatorio personalizado';

      case ModoRecordatorio.desactivado:
        return 'Recordatorios desactivados';
    }
  }

  // Descripción del recordatorio.

  String get _textoRecordatorio {
    switch (_recordatorio.modo) {
      case ModoRecordatorio.desactivado:
        return 'No recibirás notificaciones '
            'para este evento.';

      case ModoRecordatorio.personalizado:
        final anticipacion =
        ConfiguracionRecordatorio.opciones[
        _recordatorio.minutosAntes];

        if (_horaMinutos != null) {
          return 'Recibirás un aviso '
              '$anticipacion del inicio del evento.';
        }

        return 'El recordatorio se calculará '
            '$anticipacion de las 7:00 AM '
            'del día de inicio.';

      case ModoRecordatorio.automatico:
        if (_horaMinutos != null) {
          return 'Recibirás un aviso una hora antes '
              'del inicio del evento.';
        }

        return 'Recibirás un aviso el día anterior '
            'al inicio del evento, a las 7:00 AM.';
    }
  }

  // Tarjeta informativa del recordatorio.

  Widget _construirRecordatorio() {
    final fechaAviso = _fechaRecordatorio;

    final avisoPasado = fechaAviso != null &&
        !fechaAviso.isAfter(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: TemaUniTask.menta,

        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.stretch,

        children: [
          Row(
            children: [
              Icon(
                _recordatorio.modo ==
                    ModoRecordatorio.desactivado
                    ? Icons.notifications_off_outlined
                    : Icons.notifications_active_outlined,

                color: TemaUniTask.verdeAgua,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  _tituloRecordatorio,

                  style: const TextStyle(
                    color: TemaUniTask.verdeOscuro,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            _textoRecordatorio,

            style: const TextStyle(
              fontSize: 13,

              color: TemaUniTask.verdeOscuro,

              height: 1.4,
            ),
          ),

          // Un solo recordatorio para todo el rango.

          if (_recordatorio.modo !=
              ModoRecordatorio.desactivado) ...[
            const SizedBox(height: 8),

            const Text(
              'Se enviará un único recordatorio, '
                  'aunque el evento dure varios días.',

              style: TextStyle(
                fontSize: 12,

                color: TemaUniTask.verdeOscuro,
              ),
            ),
          ],

          if (fechaAviso != null) ...[
            const SizedBox(height: 12),

            Text(
              'Fecha del aviso: '
                  '${_formatearAviso(fechaAviso)}',

              style: const TextStyle(
                fontSize: 13,

                color: TemaUniTask.verdeOscuro,

                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          // Advertencia si el aviso ya pasó.

          if (avisoPasado) ...[
            const SizedBox(height: 12),

            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Icon(
                  Icons.info_outline,

                  color: Colors.orange.shade900,

                  size: 19,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    'La hora del recordatorio ya pasó. '
                        'Puedes guardar el evento, '
                        'pero no se programará este aviso.',

                    style: TextStyle(
                      fontSize: 12,

                      color: Colors.orange.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Selector del modo de recordatorio.

  Widget _construirSelectorRecordatorio() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.stretch,

      children: [
        const Text(
          'Personalizar recordatorio',

          style: TextStyle(
            fontSize: 16,

            fontWeight: FontWeight.bold,

            color: TemaUniTask.verdeOscuro,
          ),
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<ModoRecordatorio>(
          initialValue: _recordatorio.modo,

          isExpanded: true,

          decoration: const InputDecoration(
            labelText: 'Configuración',

            prefixIcon: Icon(
              Icons.notifications_outlined,
            ),

            border: OutlineInputBorder(),
          ),

          items: const [
            DropdownMenuItem(
              value: ModoRecordatorio.automatico,

              child: Text('Automático'),
            ),

            DropdownMenuItem(
              value: ModoRecordatorio.personalizado,

              child: Text('Personalizado'),
            ),

            DropdownMenuItem(
              value: ModoRecordatorio.desactivado,

              child: Text('Desactivado'),
            ),
          ],

          onChanged: _guardando
              ? null
              : (modo) {
            if (modo == null) return;

            setState(() {
              _recordatorio =
                  _recordatorio.copyWith(
                    modo: modo,
                  );
            });
          },
        ),

        // Selección de anticipación.

        if (_recordatorio.modo ==
            ModoRecordatorio.personalizado) ...[
          const SizedBox(height: 16),

          DropdownButtonFormField<int>(
            initialValue:
            _recordatorio.minutosAntes,

            isExpanded: true,

            decoration: const InputDecoration(
              labelText: 'Anticipación del recordatorio',

              prefixIcon: Icon(
                Icons.schedule_outlined,
              ),

              border: OutlineInputBorder(),
            ),

            items: ConfiguracionRecordatorio
                .opciones.entries
                .map((opcion) {
              return DropdownMenuItem<int>(
                value: opcion.key,

                child: Text(opcion.value),
              );
            }).toList(),

            onChanged: _guardando
                ? null
                : (minutos) {
              if (minutos == null) return;

              setState(() {
                _recordatorio =
                    _recordatorio.copyWith(
                      minutosAntes: minutos,
                    );
              });
            },
          ),
        ],
      ],
    );
  }

  // Registra o actualiza un evento.

  Future<void> _guardarEvento() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _guardando = true;

      _error = null;
    });

    try {
      final titulo =
      _tituloController.text.trim();

      final descripcion =
      _descripcionController.text.trim();

      final original = widget.eventoInicial;

      final EventoAcademico evento;

      if (original != null) {
        evento = original.copyWith(
          titulo: titulo,

          descripcion: descripcion,

          fechaInicio: _rango.start,

          fechaFin: _rango.end,

          tipo: _tipo,

          horaMinutos: _horaMinutos,

          quitarHora: _horaMinutos == null,

          recordatorio: _recordatorio,
        );
      } else {
        evento = EventoAcademico(
          titulo: titulo,

          descripcion: descripcion,

          fechaInicio: _rango.start,

          fechaFin: _rango.end,

          tipo: _tipo,

          horaMinutos: _horaMinutos,

          recordatorio: _recordatorio,
        );
      }

      await widget.onGuardar(evento);

      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _guardando = false;

        _error =
        'No se pudo guardar el evento. '
            'Inténtalo nuevamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando,

      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,

          title: Text(
            _editando
                ? 'Editar evento'
                : 'Nuevo evento',

            style: const TextStyle(
              color: TemaUniTask.verdeOscuro,

              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.stretch,

                children: [
                  // Título del evento.

                  TextFormField(
                    controller: _tituloController,

                    enabled: !_guardando,

                    maxLength: 100,

                    textCapitalization:
                    TextCapitalization.sentences,

                    textInputAction:
                    TextInputAction.next,

                    decoration: const InputDecoration(
                      labelText: 'Título del evento',

                      hintText: 'Ej. Exámenes finales',

                      prefixIcon: Icon(
                        Icons.event_outlined,
                      ),

                      border: OutlineInputBorder(),
                    ),

                    validator: (valor) {
                      if (valor == null ||
                          valor.trim().isEmpty) {
                        return 'Ingresa el título del evento';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Tipo de evento.

                  DropdownButtonFormField<TipoEvento>(
                    initialValue: _tipo,

                    isExpanded: true,

                    decoration: const InputDecoration(
                      labelText: 'Tipo de evento',

                      prefixIcon: Icon(
                        Icons.category_outlined,
                      ),

                      border: OutlineInputBorder(),
                    ),

                    items: TipoEvento.values.map((tipo) {
                      return DropdownMenuItem<TipoEvento>(
                        value: tipo,

                        child: Text(tipo.etiqueta),
                      );
                    }).toList(),

                    onChanged: _guardando
                        ? null
                        : (tipo) {
                      if (tipo == null) return;

                      setState(() {
                        _tipo = tipo;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // Descripción.

                  TextFormField(
                    controller: _descripcionController,

                    enabled: !_guardando,

                    maxLines: 4,

                    maxLength: 500,

                    textCapitalization:
                    TextCapitalization.sentences,

                    decoration: const InputDecoration(
                      labelText: 'Descripción',

                      hintText: 'Detalles del evento',

                      alignLabelWithHint: true,

                      prefixIcon: Icon(
                        Icons.description_outlined,
                      ),

                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Rango de fechas.

                  TextFormField(
                    controller: _fechaController,

                    readOnly: true,

                    enabled: !_guardando,

                    onTap: _seleccionarFechas,

                    decoration: const InputDecoration(
                      labelText: 'Fechas del evento',

                      prefixIcon: Icon(
                        Icons.date_range_outlined,
                      ),

                      suffixIcon: Icon(
                        Icons.arrow_drop_down,
                      ),

                      border: OutlineInputBorder(),
                    ),

                    validator: (_) => _validarFechas(),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Selecciona un día o un rango de fechas.',

                    style: TextStyle(
                      color: TemaUniTask.verdeOscuro,

                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Hora de inicio.

                  CampoHora(
                    minutos: _horaMinutos,

                    habilitado: !_guardando,

                    etiqueta: 'Hora de inicio (opcional)',

                    esEvento: true,

                    mostrarMensaje: false,

                    onChanged: (minutos) {
                      setState(() {
                        _horaMinutos = minutos;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // Información del recordatorio.

                  _construirRecordatorio(),

                  const SizedBox(height: 20),

                  // Personalización del aviso.

                  _construirSelectorRecordatorio(),

                  if (_error != null) ...[
                    const SizedBox(height: 16),

                    Text(
                      _error!,

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .error,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Botón para guardar.

                  SizedBox(
                    height: 52,

                    child: FilledButton.icon(
                      onPressed: _guardando
                          ? null
                          : _guardarEvento,

                      icon: const Icon(
                        Icons.save_outlined,
                      ),

                      label: Text(
                        _guardando
                            ? 'Guardando...'
                            : _editando
                            ? 'Guardar cambios'
                            : 'Guardar evento',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}