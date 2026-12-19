import 'package:shared_preferences/shared_preferences.dart';

abstract class ServicioPerfil {
  Future<String?> leerNombre();

  Future<void> guardarNombre(String nombre);
}

class ServicioPerfilLocal implements ServicioPerfil {
  final _preferencias = SharedPreferencesAsync();

  static const _claveNombre = 'unitask_nombre';

  @override
  Future<String?> leerNombre() async {
    final nombre = await _preferencias.getString(_claveNombre);

    if (nombre == null || nombre.trim().isEmpty) {
      return null;
    }

    return nombre.trim();
  }

  @override
  Future<void> guardarNombre(String nombre) async {
    final nombreLimpio = nombre.trim();

    if (nombreLimpio.isEmpty) {
      throw ArgumentError('El nombre no puede estar vacío.');
    }

    await _preferencias.setString(
      _claveNombre,
      nombreLimpio,
    );
  }
}