import 'package:local_auth/local_auth.dart';

// Contrato del servicio de autenticación.
abstract class ServicioAutenticacion {
  Future<bool> verificarIdentidad();
}

// Implementación mediante la seguridad del dispositivo.
class ServicioAutenticacionLocal
    implements ServicioAutenticacion {
  final LocalAuthentication _autenticacion =
  LocalAuthentication();

  @override
  Future<bool> verificarIdentidad() async {
    final compatible =
    await _autenticacion.isDeviceSupported();

    if (!compatible) {
      throw StateError(
        'El dispositivo no admite autenticación local.',
      );
    }

    return _autenticacion.authenticate(
      localizedReason:
      'Verifica tu identidad para acceder a UniTask.',
      biometricOnly: false,
      persistAcrossBackgrounding: true,
    );
  }
}