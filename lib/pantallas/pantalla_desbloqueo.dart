import 'package:flutter/material.dart';
import '../tema/tema_unitask.dart';

class PantallaDesbloqueo extends StatelessWidget {
  final Future<void> Function() onDesbloquear;
  final bool verificando;
  final String? error;

  const PantallaDesbloqueo({
    super.key,
    required this.onDesbloquear,
    required this.verificando,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.school_rounded,
                  size: 75,
                  color: TemaUniTask.verdeAgua,
                ),
                const SizedBox(height: 12),

                const Text(
                  'UniTask',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: TemaUniTask.verdeOscuro,
                  ),
                ),

                const SizedBox(height: 48),

                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: TemaUniTask.menta,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.fingerprint_rounded,
                    size: 64,
                    color: TemaUniTask.verdeAgua,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Verifica tu identidad',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Utiliza tu huella digital o el bloqueo '
                      'del teléfono para acceder a tus '
                      'actividades académicas.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 28),

                if (error != null) ...[
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                    verificando ? null : onDesbloquear,
                    icon: const Icon(Icons.lock_outline),
                    label: Text(
                      verificando
                          ? 'Verificando...'
                          : 'Desbloquear UniTask',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}