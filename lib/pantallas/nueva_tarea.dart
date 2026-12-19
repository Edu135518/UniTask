import 'package:flutter/material.dart';

import '../modelos/tarea.dart';
import '../modelos/configuracion_recordatorio.dart';
import '../tema/tema_unitask.dart';

import 'campo_hora.dart';

class NuevaTareaScreen extends StatefulWidget {
  final Future<void> Function(Tarea) onGuardar;

  final Tarea? tareaInicial;

  const NuevaTareaScreen({
    super.key,
    required this.onGuardar,
    this.tareaInicial,
  });

  @override
  State<NuevaTareaScreen> createState() =>
      _NuevaTareaScreenState();
}

class _NuevaTareaScreenState
    extends State<NuevaTareaScreen> {

  final _formKey = GlobalKey<FormState>();

  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _fechaController = TextEditingController();

  DateTime? _fechaSeleccionada;
  int? _horaMinutos;

  ConfiguracionRecordatorio _recordatorio =
  const ConfiguracionRecordatorio();

  bool _guardando = false;

  String? _error;

  bool get _editando => widget.tareaInicial != null;

  @override
  void initState() {
    super.initState();

    final tarea = widget.tareaInicial;

    if (tarea != null) {
      _tituloController.text = tarea.titulo;
      _descripcionController.text = tarea.descripcion;

      _fechaSeleccionada = tarea.fechaEntrega;
      _horaMinutos = tarea.horaMinutos;

      _recordatorio = tarea.recordatorio;

      _fechaController.text =
          _formatearFecha(tarea.fechaEntrega);
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _fechaController.dispose();

    super.dispose();
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');

    return '$dia/$mes/${fecha.year}';
  }

  bool _esFechaOriginal(DateTime fecha) {
    final original =
        widget.tareaInicial?.fechaEntrega;

    return original != null &&
        DateUtils.isSameDay(fecha, original);
  }

  // Estilo común de los campos.
  InputDecoration _decoracion({
    required String etiqueta,
    String? ejemplo,
    IconData? icono,
    Widget? accesorio,
  }) {
    return InputDecoration(
      labelText: etiqueta,
      hintText: ejemplo,
      prefixIcon: icono == null
          ? null
          : Icon(icono),
      suffixIcon: accesorio,
      filled: true,
      fillColor: Colors.white,
      alignLabelWithHint: true,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  // Selector de fecha en español.
  Future<void> _seleccionarFecha() async {
    if (_guardando) return;

    final hoy = DateUtils.dateOnly(DateTime.now());
    final ultimaFecha = DateTime(2100, 12, 31);

    DateTime fechaInicial =
        _fechaSeleccionada ?? hoy;

    if (fechaInicial.isBefore(hoy) ||
        fechaInicial.isAfter(ultimaFecha)) {
      fechaInicial = hoy;
    }

    final fecha = await showDatePicker(
      context: context,

      locale: const Locale('es', 'EC'),

      initialDate: fechaInicial,

      firstDate: hoy,
      lastDate: ultimaFecha,

      helpText: 'Seleccionar fecha de entrega',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',

      errorFormatText: 'Formato de fecha incorrecto',
      errorInvalidText: 'Selecciona una fecha válida',

      fieldLabelText: 'Fecha de entrega',
      fieldHintText: 'dd/mm/aaaa',
    );

    if (!mounted || fecha == null) return;

    setState(() {
      _fechaSeleccionada =
          DateUtils.dateOnly(fecha);

      _fechaController.text =
          _formatearFecha(fecha);

      _error = null;
    });
  }

  String? _validarFecha() {
    final fecha = _fechaSeleccionada;

    if (fecha == null) {
      return 'Selecciona la fecha de entrega';
    }

    final hoy = DateUtils.dateOnly(DateTime.now());

    if (DateUtils.dateOnly(fecha).isBefore(hoy) &&
        !_esFechaOriginal(fecha)) {
      return 'No puedes seleccionar una fecha pasada';
    }

    return null;
  }

  // Registrar o modificar una tarea.
  Future<void> _guardarTarea() async {
    if (_guardando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _guardando = true;
      _error = null;
    });

    try {
      final original = widget.tareaInicial;

      final Tarea tarea;

      if (original != null) {
        tarea = original.copyWith(
          titulo: _tituloController.text.trim(),
          descripcion: _descripcionController.text.trim(),
          fechaEntrega: _fechaSeleccionada!,
          horaMinutos: _horaMinutos,
          quitarHora: _horaMinutos == null,
          recordatorio: _recordatorio,
        );
      } else {
        tarea = Tarea(
          titulo: _tituloController.text.trim(),
          descripcion: _descripcionController.text.trim(),
          fechaEntrega: _fechaSeleccionada!,
          horaMinutos: _horaMinutos,
          recordatorio: _recordatorio,
        );
      }

      await widget.onGuardar(tarea);

      if (!mounted) return;

      setState(() {
        _guardando = false;
      });

      Navigator.of(context).pop(true);

    } catch (_) {
      if (!mounted) return;

      setState(() {
        _guardando = false;

        _error = 'No se pudo guardar la tarea. '
            'Inténtalo nuevamente.';
      });
    }
  }

  // Vista previa del recordatorio.
  Widget _construirResumenRecordatorio() {
    final desactivado =
        _recordatorio.modo ==
            ModoRecordatorio.desactivado;

    final completada =
        widget.tareaInicial?.completada ?? false;

    final fecha = _fechaSeleccionada;

    final aviso = fecha == null
        ? null
        : _recordatorio.calcularFechaAviso(
      fecha,
      _horaMinutos,
    );

    final vencido = aviso != null &&
        !aviso.isAfter(DateTime.now());

    String titulo;
    String mensaje;

    if (completada) {
      titulo = 'Tarea completada';

      mensaje = 'No se enviarán recordatorios '
          'mientras permanezca completada.';

    } else if (desactivado) {
      titulo = 'Recordatorio desactivado';

      mensaje =
      'Esta tarea no generará notificaciones.';

    } else if (_recordatorio.modo ==
        ModoRecordatorio.personalizado) {

      titulo = 'Recordatorio personalizado';

      mensaje = ConfiguracionRecordatorio
          .opciones[_recordatorio.minutosAntes]!;

    } else {
      titulo = 'Recordatorio automático';

      mensaje = _horaMinutos == null
          ? 'Un día antes de la entrega, a las 7:00 AM.'
          : 'Una hora antes de la entrega.';
    }

    final mostrarAviso =
        !desactivado && !completada && aviso != null;

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: TemaUniTask.menta,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            desactivado || completada
                ? Icons.notifications_off_outlined
                : Icons.notifications_active_outlined,

            color: TemaUniTask.verdeOscuro,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  titulo,

                  style: const TextStyle(
                    color: TemaUniTask.verdeOscuro,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  mensaje,
                  style: const TextStyle(fontSize: 13),
                ),

                if (!desactivado &&
                    !completada &&
                    _recordatorio.modo ==
                        ModoRecordatorio.personalizado &&
                    _horaMinutos == null) ...[

                  const SizedBox(height: 6),

                  const Text(
                    'Se toman las 7:00 AM de la fecha '
                        'de entrega como referencia.',

                    style: TextStyle(fontSize: 12),
                  ),
                ],

                if (mostrarAviso) ...[
                  const SizedBox(height: 6),

                  Text(
                    'Aviso previsto: '
                        '${_formatearFecha(aviso)} a las '
                        '${CampoHora.formatear(
                      context,
                      aviso.hour * 60 + aviso.minute,
                    )}',

                    style: const TextStyle(
                      color: TemaUniTask.verdeOscuro,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (vencido) ...[
                    const SizedBox(height: 6),

                    const Text(
                      'La hora del aviso ya pasó. '
                          'Puedes guardar sin crear un aviso nuevo.',

                      style: TextStyle(
                        color: Color(0xFF8A4B08),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],

                if (fecha == null &&
                    !desactivado &&
                    !completada) ...[

                  const SizedBox(height: 6),

                  const Text(
                    'Selecciona la fecha de entrega '
                        'para conocer cuándo se enviará el aviso.',

                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Opciones de personalización.
  Widget _construirConfiguracion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        const Text(
          'Personalizar recordatorio',

          style: TextStyle(
            color: TemaUniTask.verdeOscuro,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<ModoRecordatorio>(
          initialValue: _recordatorio.modo,

          isExpanded: true,

          decoration: _decoracion(
            etiqueta: 'Configuración',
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

        if (_recordatorio.modo ==
            ModoRecordatorio.personalizado) ...[

          const SizedBox(height: 16),

          DropdownButtonFormField<int>(
            initialValue: _recordatorio.minutosAntes,

            isExpanded: true,

            decoration: _decoracion(
              etiqueta: 'Notificarme',
              icono: Icons.timer_outlined,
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando,

      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,

          title: Text(
            _editando ? 'Editar tarea' : 'Nueva tarea',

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

                  // Mensaje inicial.
                  Container(
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: TemaUniTask.menta,
                      borderRadius:
                      BorderRadius.circular(16),
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.assignment_outlined,
                          color: TemaUniTask.verdeAgua,
                          size: 28,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            _editando
                                ? 'Modifica los datos de tu tarea.'
                                : 'Registra los datos de tu tarea.',
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Título.
                  TextFormField(
                    controller: _tituloController,
                    enabled: !_guardando,
                    maxLength: 100,

                    textCapitalization:
                    TextCapitalization.sentences,

                    textInputAction:
                    TextInputAction.next,

                    decoration: _decoracion(
                      etiqueta: 'Título de la tarea *',
                      ejemplo: 'Ej. Realizar informe',
                      icono: Icons.assignment_outlined,
                    ),

                    validator: (valor) {
                      if (valor == null ||
                          valor.trim().isEmpty) {

                        return 'Ingresa el título de la tarea';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  // Descripción.
                  TextFormField(
                    controller: _descripcionController,
                    enabled: !_guardando,
                    maxLines: 4,
                    maxLength: 500,

                    textCapitalization:
                    TextCapitalization.sentences,

                    decoration: _decoracion(
                      etiqueta: 'Descripción (opcional)',
                      ejemplo: 'Detalles de la actividad',
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Fecha de entrega.
                  TextFormField(
                    controller: _fechaController,
                    readOnly: true,
                    enabled: !_guardando,

                    onTap: _seleccionarFecha,

                    decoration: _decoracion(
                      etiqueta: 'Fecha de entrega *',
                      ejemplo: 'Seleccionar fecha',
                      icono: Icons.calendar_month_outlined,

                      accesorio: const Icon(
                        Icons.arrow_drop_down,
                      ),
                    ),

                    validator: (_) => _validarFecha(),
                  ),

                  const SizedBox(height: 20),

                  // Hora de entrega.
                  CampoHora(
                    minutos: _horaMinutos,
                    habilitado: !_guardando,

                    etiqueta:
                    'Hora de entrega (opcional)',

                    mostrarMensaje: false,

                    onChanged: (minutos) {
                      setState(() {
                        _horaMinutos = minutos;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  // Vista previa del recordatorio.
                  _construirResumenRecordatorio(),

                  const SizedBox(height: 24),

                  // Personalización del recordatorio.
                  _construirConfiguracion(),

                  if (_error != null) ...[
                    const SizedBox(height: 16),

                    Text(
                      _error!,
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme.error,
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Guardar tarea.
                  SizedBox(
                    height: 52,

                    child: FilledButton.icon(
                      onPressed: _guardando
                          ? null
                          : _guardarTarea,

                      icon: const Icon(
                        Icons.save_outlined,
                      ),

                      label: Text(
                        _guardando
                            ? 'Guardando...'
                            : _editando
                            ? 'Guardar cambios'
                            : 'Guardar tarea',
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