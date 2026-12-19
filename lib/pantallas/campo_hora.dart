import 'package:flutter/material.dart';

import '../tema/tema_unitask.dart';

class CampoHora extends StatelessWidget {
  final int? minutos;
  final ValueChanged<int?> onChanged;

  final bool habilitado;
  final String etiqueta;
  final bool esEvento;
  final bool mostrarMensaje;

  const CampoHora({
    super.key,
    required this.minutos,
    required this.onChanged,
    this.habilitado = true,
    this.etiqueta = 'Hora (opcional)',
    this.esEvento = false,
    this.mostrarMensaje = true,
  });

  // Formato de 12 horas.
  static String formatear(
      BuildContext context,
      int minutos,
      ) {
    final hora24 = minutos ~/ 60;

    final minuto = (minutos % 60)
        .toString()
        .padLeft(2, '0');

    final hora12 = hora24 % 12 == 0
        ? 12
        : hora24 % 12;

    final periodo = hora24 < 12 ? 'AM' : 'PM';

    return '$hora12:$minuto $periodo';
  }

  Future<void> _seleccionarHora(
      BuildContext context,
      ) async {
    final valor = minutos;

    final horaInicial = valor == null
        ? const TimeOfDay(hour: 8, minute: 0)
        : TimeOfDay(
      hour: valor ~/ 60,
      minute: valor % 60,
    );

    final seleccion = await showTimePicker(
      context: context,
      initialTime: horaInicial,
      initialEntryMode: TimePickerEntryMode.dial,
      helpText: 'Seleccionar hora',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
      hourLabelText: 'Hora',
      minuteLabelText: 'Minutos',
      errorInvalidText: 'Ingresa una hora válida',
      builder: (context, child) {
        return Localizations.override(
          context: context,
          locale: const Locale('es', 'US'),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              alwaysUse24HourFormat: false,
            ),
            child: child!,
          ),
        );
      },
    );

    if (!context.mounted || seleccion == null) {
      return;
    }

    onChanged(
      seleccion.hour * 60 + seleccion.minute,
    );
  }

  String? get _mensajeRecordatorio {
    if (!mostrarMensaje) return null;

    if (minutos == null) {
      return esEvento
          ? 'Se programará un único recordatorio un día '
          'antes del inicio del evento, a las 7:00 AM.'
          : 'Se programará un recordatorio un día antes '
          'de la entrega, a las 7:00 AM.';
    }

    if (esEvento) {
      return 'Recibirás un único recordatorio por evento, '
          'aunque su duración sea de varios días.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final valor = minutos;
    final mensaje = _mensajeRecordatorio;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [

        // Etiqueta y opción para quitar la hora.
        Row(
          children: [
            Expanded(
              child: Text(
                etiqueta,
                style: const TextStyle(
                  color: TemaUniTask.verdeOscuro,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            if (valor != null)
              TextButton(
                onPressed: habilitado
                    ? () => onChanged(null)
                    : null,
                child: const Text('Quitar'),
              ),
          ],
        ),

        const SizedBox(height: 8),

        SizedBox(
          height: 52,

          child: OutlinedButton.icon(
            onPressed: habilitado
                ? () => _seleccionarHora(context)
                : null,

            icon: const Icon(
              Icons.access_time_outlined,
              size: 20,
            ),

            label: Text(
              valor == null
                  ? 'Seleccionar hora'
                  : formatear(context, valor),
            ),

            style: OutlinedButton.styleFrom(
              foregroundColor: TemaUniTask.verdeOscuro,
              shape: const StadiumBorder(),
            ),
          ),
        ),

        if (mensaje != null) ...[
          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: TemaUniTask.menta,
              borderRadius: BorderRadius.circular(14),
            ),

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Icon(
                  Icons.notifications_outlined,
                  color: TemaUniTask.verdeAgua,
                  size: 20,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    mensaje,
                    style: const TextStyle(
                      color: TemaUniTask.verdeOscuro,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}