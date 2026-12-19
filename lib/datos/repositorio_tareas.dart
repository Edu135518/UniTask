import '../modelos/tarea.dart';

abstract class RepositorioTareas {
  // Registra una nueva tarea.
  Future<int> crear(Tarea tarea);

  // Recupera todas las tareas.
  Future<List<Tarea>> listar();

  // Actualiza una tarea existente.
  Future<int> actualizar(Tarea tarea);

  // Elimina una tarea mediante su identificador.
  Future<int> eliminar(int id);
}