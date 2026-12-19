import 'configuracion_recordatorio.dart';

// Estados disponibles de una tarea.
enum EstadoTarea {
  pendiente,
  atrasada,
  completada,
}

class Tarea {
  final int? id;

  final String titulo;
  final String descripcion;

  final DateTime fechaEntrega;
  final bool completada;

  final int? horaMinutos;

  final ConfiguracionRecordatorio recordatorio;

  Tarea({
    this.id,
    required String titulo,
    String descripcion = '',
    required DateTime fechaEntrega,
    this.completada = false,
    this.horaMinutos,
    this.recordatorio =
    const ConfiguracionRecordatorio(),
  })  : titulo = titulo.trim(),
        descripcion = descripcion.trim(),
        fechaEntrega = DateTime(
          fechaEntrega.year,
          fechaEntrega.month,
          fechaEntrega.day,
        ) {
    if (this.titulo.isEmpty) {
      throw ArgumentError(
        'El título no puede estar vacío.',
      );
    }

    if (horaMinutos != null &&
        (horaMinutos! < 0 || horaMinutos! > 1439)) {
      throw ArgumentError(
        'La hora de entrega no es válida.',
      );
    }

    if (!ConfiguracionRecordatorio.opciones.containsKey(
      recordatorio.minutosAntes,
    )) {
      throw ArgumentError(
        'La anticipación del recordatorio no es válida.',
      );
    }
  }

  // Fecha y hora de entrega.
  DateTime? get fechaHoraEntrega {
    final minutos = horaMinutos;

    if (minutos == null) return null;

    return DateTime(
      fechaEntrega.year,
      fechaEntrega.month,
      fechaEntrega.day,
      minutos ~/ 60,
      minutos % 60,
    );
  }

  // Momento en el que vence la tarea.
  DateTime get limiteEntrega {
    return fechaHoraEntrega ??
        DateTime(
          fechaEntrega.year,
          fechaEntrega.month,
          fechaEntrega.day + 1,
        );
  }

  // Determina el estado según la fecha y hora.
  EstadoTarea estadoEn(DateTime ahora) {
    if (completada) {
      return EstadoTarea.completada;
    }

    if (!ahora.isBefore(limiteEntrega)) {
      return EstadoTarea.atrasada;
    }

    return EstadoTarea.pendiente;
  }

  // Estado actual de la tarea.
  EstadoTarea get estado {
    return estadoEn(DateTime.now());
  }

  bool get estaAtrasada {
    return estado == EstadoTarea.atrasada;
  }

  // Las tareas completadas no necesitan recordatorios.
  DateTime? get fechaRecordatorio {
    if (completada) return null;

    return recordatorio.calcularFechaAviso(
      fechaEntrega,
      horaMinutos,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,

      'titulo': titulo,

      'descripcion': descripcion,

      'fecha_entrega':
      fechaEntrega.toIso8601String().split('T').first,

      'completada': completada ? 1 : 0,

      'hora_minutos': horaMinutos,

      'modo_recordatorio': recordatorio.modo.name,

      'minutos_antes': recordatorio.minutosAntes,
    };
  }

  factory Tarea.fromMap(Map<String, Object?> map) {
    return Tarea(
      id: map['id'] as int?,

      titulo: map['titulo'] as String,

      descripcion:
      map['descripcion'] as String? ?? '',

      fechaEntrega: DateTime.parse(
        map['fecha_entrega'] as String,
      ),

      completada: map['completada'] == 1,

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

  Tarea copyWith({
    int? id,
    String? titulo,
    String? descripcion,
    DateTime? fechaEntrega,
    bool? completada,
    int? horaMinutos,
    bool quitarHora = false,
    ConfiguracionRecordatorio? recordatorio,
  }) {
    return Tarea(
      id: id ?? this.id,

      titulo: titulo ?? this.titulo,

      descripcion: descripcion ?? this.descripcion,

      fechaEntrega: fechaEntrega ?? this.fechaEntrega,

      completada: completada ?? this.completada,

      horaMinutos: quitarHora
          ? null
          : horaMinutos ?? this.horaMinutos,

      recordatorio:
      recordatorio ?? this.recordatorio,
    );
  }
}