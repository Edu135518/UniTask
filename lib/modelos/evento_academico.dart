import 'tipo_evento.dart';
import 'configuracion_recordatorio.dart';

class EventoAcademico {
  final int? id;

  final String titulo;
  final String descripcion;

  final DateTime fechaInicio;
  final DateTime fechaFin;

  final TipoEvento tipo;

  final int? horaMinutos;

  // Configuración del recordatorio.
  final ConfiguracionRecordatorio recordatorio;

  EventoAcademico({
    this.id,
    required String titulo,
    String descripcion = '',
    required DateTime fechaInicio,
    required DateTime fechaFin,
    this.tipo = TipoEvento.evento,
    this.horaMinutos,
    this.recordatorio =
    const ConfiguracionRecordatorio(),
  })  : titulo = titulo.trim(),
        descripcion = descripcion.trim(),
        fechaInicio = _soloFecha(fechaInicio),
        fechaFin = _soloFecha(fechaFin) {

    if (this.titulo.isEmpty) {
      throw ArgumentError(
        'El título del evento no puede estar vacío.',
      );
    }

    if (this.fechaFin.isBefore(this.fechaInicio)) {
      throw ArgumentError(
        'La fecha final no puede ser anterior a la inicial.',
      );
    }

    if (horaMinutos != null &&
        (horaMinutos! < 0 || horaMinutos! > 1439)) {
      throw ArgumentError(
        'La hora del evento no es válida.',
      );
    }

    if (!ConfiguracionRecordatorio.opciones
        .containsKey(recordatorio.minutosAntes)) {
      throw ArgumentError(
        'La anticipación del recordatorio no es válida.',
      );
    }
  }

  static DateTime _soloFecha(DateTime fecha) {
    return DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    );
  }

  static String _fechaSql(DateTime fecha) {
    return fecha.toIso8601String().split('T').first;
  }

  // Fecha y hora de inicio del evento.

  DateTime? get fechaHoraInicio {
    final minutos = horaMinutos;

    if (minutos == null) return null;

    return DateTime(
      fechaInicio.year,
      fechaInicio.month,
      fechaInicio.day,
      minutos ~/ 60,
      minutos % 60,
    );
  }

  // Calcula un único recordatorio.
  // Siempre utiliza la fecha de inicio.

  DateTime? get fechaRecordatorio {
    return recordatorio.calcularFechaAviso(
      fechaInicio,
      horaMinutos,
    );
  }

  // Comprueba si el evento ocurre en un día.

  bool ocurreEn(DateTime fecha) {
    final dia = _soloFecha(fecha);

    return !dia.isBefore(fechaInicio) &&
        !dia.isAfter(fechaFin);
  }

  // Comprueba si el evento coincide con un mes.

  bool coincideConMes(DateTime mes) {
    final inicioMes = DateTime(
      mes.year,
      mes.month,
      1,
    );

    final finMes = DateTime(
      mes.year,
      mes.month + 1,
      0,
    );

    return !fechaInicio.isAfter(finMes) &&
        !fechaFin.isBefore(inicioMes);
  }

  // Convierte el evento en un registro SQLite.

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,

      'titulo': titulo,

      'descripcion': descripcion,

      'fecha_inicio': _fechaSql(fechaInicio),

      'fecha_fin': _fechaSql(fechaFin),

      'tipo': tipo.name,

      'hora_minutos': horaMinutos,

      'modo_recordatorio': recordatorio.modo.name,

      'minutos_antes': recordatorio.minutosAntes,
    };
  }

  // Recupera un evento desde SQLite.

  factory EventoAcademico.fromMap(
      Map<String, Object?> map,
      ) {
    return EventoAcademico(
      id: map['id'] as int?,

      titulo: map['titulo'] as String,

      descripcion: map['descripcion'] as String? ?? '',

      fechaInicio: DateTime.parse(
        map['fecha_inicio'] as String,
      ),

      fechaFin: DateTime.parse(
        map['fecha_fin'] as String,
      ),

      tipo: TipoEvento.desdeValor(
        map['tipo'] as String?,
      ),

      horaMinutos: map['hora_minutos'] as int?,

      recordatorio: ConfiguracionRecordatorio(
        modo: ModoRecordatorio.values.byName(
          map['modo_recordatorio'] as String? ??
              'automatico',
        ),

        minutosAntes:
        map['minutos_antes'] as int? ?? 60,
      ),
    );
  }

  // Permite modificar el evento conservando
  // los demás datos.

  EventoAcademico copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    DateTime? fechaInicio,
    DateTime? fechaFin,
    TipoEvento? tipo,
    int? horaMinutos,
    bool quitarHora = false,
    ConfiguracionRecordatorio? recordatorio,
  }) {
    return EventoAcademico(
      id: id ?? this.id,

      titulo: titulo ?? this.titulo,

      descripcion: descripcion ?? this.descripcion,

      fechaInicio: fechaInicio ?? this.fechaInicio,

      fechaFin: fechaFin ?? this.fechaFin,

      tipo: tipo ?? this.tipo,

      horaMinutos: quitarHora
          ? null
          : horaMinutos ?? this.horaMinutos,

      recordatorio:
      recordatorio ?? this.recordatorio,
    );
  }
}