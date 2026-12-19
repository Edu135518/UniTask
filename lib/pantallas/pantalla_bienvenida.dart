import 'package:flutter/material.dart';

import '../tema/tema_unitask.dart';

class PantallaBienvenida extends StatelessWidget {
  final String nombre;

  const PantallaBienvenida({
    super.key,
    required this.nombre,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.school_rounded,
                  size: 90,
                  color: TemaUniTask.verdeAgua,
                ),

                const SizedBox(height: 20),

                const Text(
                  'UniTask',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: TemaUniTask.verdeOscuro,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Hola, $nombre',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: TemaUniTask.verdeOscuro,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Organiza tus tareas y eventos académicos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: TemaUniTask.verdeOscuro,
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