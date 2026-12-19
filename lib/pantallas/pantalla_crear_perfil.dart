import 'package:flutter/material.dart';

import '../tema/tema_unitask.dart';

class PantallaCrearPerfil extends StatefulWidget {
  final Future<void> Function(String) onGuardar;
  final bool guardando;
  final String? error;

  const PantallaCrearPerfil({
    super.key,
    required this.onGuardar,
    required this.guardando,
    this.error,
  });

  @override
  State<PantallaCrearPerfil> createState() =>
      _PantallaCrearPerfilState();
}

class _PantallaCrearPerfilState
    extends State<PantallaCrearPerfil> {

  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();

  Future<void> _continuar() async {
    if (widget.guardando) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    await widget.onGuardar(_nombre.text.trim());
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      size: 85,
                      color: TemaUniTask.verdeAgua,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'UniTask',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: TemaUniTask.verdeOscuro,
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Crea tu perfil',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: TemaUniTask.verdeOscuro,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Personaliza tu espacio académico.',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 28),

                    TextFormField(
                      controller: _nombre,
                      enabled: !widget.guardando,
                      maxLength: 40,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,

                      decoration: InputDecoration(
                        labelText: 'Tu nombre',
                        hintText: 'Ej. Jordan',
                        prefixIcon: const Icon(Icons.person_outline),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),

                      validator: (valor) {
                        if (valor == null || valor.trim().isEmpty) {
                          return 'Escribe tu nombre.';
                        }
                        return null;
                      },

                      onFieldSubmitted: (_) => _continuar(),
                    ),

                    const SizedBox(height: 12),

                    if (widget.error != null) ...[
                      Text(
                        widget.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    FilledButton(
                      onPressed: widget.guardando
                          ? null
                          : _continuar,
                      child: Text(
                        widget.guardando
                            ? 'Guardando...'
                            : 'Continuar',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}