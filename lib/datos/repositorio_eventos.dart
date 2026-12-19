import '../modelos/evento_academico.dart';

abstract class RepositorioEventos {
  Future<int> crear(EventoAcademico evento);

  Future<List<EventoAcademico>> listar();

  Future<int> actualizar(EventoAcademico evento);

  Future<int> eliminar(int id);
}