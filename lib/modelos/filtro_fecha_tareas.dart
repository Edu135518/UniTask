enum FiltroFechaTareas {
  todas('Todas'),
  hoy('Hoy'),
  semana('Esta semana'),
  mes('Este mes');

  final String etiqueta;

  const FiltroFechaTareas(this.etiqueta);

  bool incluye(DateTime fecha, DateTime referencia) {
    final dia = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
    );

    final hoy = DateTime(
      referencia.year,
      referencia.month,
      referencia.day,
    );

    switch (this) {
      case FiltroFechaTareas.todas:
        return true;

      case FiltroFechaTareas.hoy:
        return dia == hoy;

      case FiltroFechaTareas.semana:
        final inicioSemana = DateTime(
          hoy.year,
          hoy.month,
          hoy.day - (hoy.weekday - DateTime.monday),
        );

        final finSemana = DateTime(
          inicioSemana.year,
          inicioSemana.month,
          inicioSemana.day + 7,
        );

        return !dia.isBefore(inicioSemana) &&
            dia.isBefore(finSemana);

      case FiltroFechaTareas.mes:
        return dia.year == hoy.year &&
            dia.month == hoy.month;
    }
  }
}

// Filtro por estado de la tarea.

enum FiltroEstadoTareas {
  todas('Todas'),
  pendientes('Pendientes'),
  completadas('Completadas');

  final String etiqueta;

  const FiltroEstadoTareas(this.etiqueta);

  bool incluye(bool completada) {
    switch (this) {
      case FiltroEstadoTareas.todas:
        return true;

      case FiltroEstadoTareas.pendientes:
        return !completada;

      case FiltroEstadoTareas.completadas:
        return completada;
    }
  }
}

// Combina ambos filtros.

bool coincideConFiltros({
  required DateTime fechaEntrega,
  required bool completada,
  required DateTime referencia,
  required FiltroFechaTareas filtroFecha,
  required FiltroEstadoTareas filtroEstado,
}) {
  return filtroFecha.incluye(
    fechaEntrega,
    referencia,
  ) &&
      filtroEstado.incluye(completada);
}