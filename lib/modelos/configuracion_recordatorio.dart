enum ModoRecordatorio {
  automatico,
  personalizado,
  desactivado,
}

class ConfiguracionRecordatorio {
  final ModoRecordatorio modo;

  // Anticipación utilizada en el modo personalizado.
  final int minutosAntes;

  const ConfiguracionRecordatorio({
    this.modo = ModoRecordatorio.automatico,
    this.minutosAntes = 60,
  });

  static const Map<int, String> opciones = {
    5: '5 minutos antes',
    15: '15 minutos antes',
    30: '30 minutos antes',
    60: '1 hora antes',
    120: '2 horas antes',
    1440: '1 día antes',
    2880: '2 días antes',
  };

  String get etiqueta {
    switch (modo) {
      case ModoRecordatorio.automatico:
        return 'Automático';

      case ModoRecordatorio.personalizado:
        return 'Personalizado';

      case ModoRecordatorio.desactivado:
        return 'Desactivado';
    }
  }

  DateTime? calcularFechaAviso(
      DateTime fechaActividad,
      int? horaMinutos,
      ) {
    if (modo == ModoRecordatorio.desactivado) {
      return null;
    }

    // Una actividad sin hora utiliza las 7:00 AM
    // como referencia.
    final minutos = horaMinutos ?? 420;

    final anticipacion =
    modo == ModoRecordatorio.personalizado
        ? minutosAntes
        : horaMinutos == null
        ? 1440
        : 60;

    // Los días completos se calculan por calendario.
    if (anticipacion % 1440 == 0) {
      return DateTime(
        fechaActividad.year,
        fechaActividad.month,
        fechaActividad.day - anticipacion ~/ 1440,
        minutos ~/ 60,
        minutos % 60,
      );
    }

    final fechaHora = DateTime(
      fechaActividad.year,
      fechaActividad.month,
      fechaActividad.day,
      minutos ~/ 60,
      minutos % 60,
    );

    return fechaHora.subtract(
      Duration(minutes: anticipacion),
    );
  }

  ConfiguracionRecordatorio copyWith({
    ModoRecordatorio? modo,
    int? minutosAntes,
  }) {
    return ConfiguracionRecordatorio(
      modo: modo ?? this.modo,
      minutosAntes: minutosAntes ?? this.minutosAntes,
    );
  }
}