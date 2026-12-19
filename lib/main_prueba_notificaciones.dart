import 'package:flutter/material.dart';
import 'servicios/servicio_notificaciones.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PantallaPruebaNotificaciones(),
    ),
  );
}

class PantallaPruebaNotificaciones
    extends StatefulWidget {
  const PantallaPruebaNotificaciones({super.key});

  @override
  State<PantallaPruebaNotificaciones> createState() =>
      _PantallaPruebaNotificacionesState();
}

class _PantallaPruebaNotificacionesState
    extends State<PantallaPruebaNotificaciones> {
  bool _ocupado = false;

  String _mensaje =
      'Presiona el botón para programar una notificación.';

  Future<void> _probar() async {
    setState(() {
      _ocupado = true;
    });

    try {
      final servicio = ServicioNotificaciones.instancia;

      final autorizado =
      await servicio.solicitarPermisos();

      if (!autorizado) {
        if (!mounted) return;

        setState(() {
          _mensaje = 'No se concedieron los permisos.';
        });

        return;
      }

      final exacta = await servicio.programarPrueba();

      if (!mounted) return;

      setState(() {
        _mensaje = exacta
            ? 'Notificación programada en 30 segundos.'
            : 'Notificación programada. Android podría retrasarla.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _mensaje = 'Error: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prueba de notificaciones'),
        backgroundColor: const Color(0xFFCCEFEB),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.notifications_active_outlined,
                size: 64,
                color: Color(0xFF009688),
              ),
              const SizedBox(height: 24),
              Text(
                _mensaje,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _ocupado ? null : _probar,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF009688),
                ),
                child: const Text('Probar notificación'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}