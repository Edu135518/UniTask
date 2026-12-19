enum TipoEvento {
  evento,
  feriado,
  festividad,
  otro;

  String get etiqueta {
    switch (this) {
      case TipoEvento.evento:
        return 'Evento';

      case TipoEvento.feriado:
        return 'Feriado';

      case TipoEvento.festividad:
        return 'Festividad';

      case TipoEvento.otro:
        return 'Otro';
    }
  }

  static TipoEvento desdeValor(String? valor) {
    for (final tipo in TipoEvento.values) {
      if (tipo.name == valor) {
        return tipo;
      }
    }

    return TipoEvento.evento;
  }
}