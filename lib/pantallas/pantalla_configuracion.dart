import 'package:flutter/material.dart';

import '../tema/tema_unitask.dart';

class PantallaConfiguracion extends StatefulWidget {
  final String nombre;
  final Future<void> Function(String) onCambiarNombre;

  const PantallaConfiguracion({
    super.key,
    required this.nombre,
    required this.onCambiarNombre,
  });

  @override
  State<PantallaConfiguracion> createState() =>
      _PantallaConfiguracionState();
}

class _PantallaConfiguracionState
    extends State<PantallaConfiguracion> {
  late String _nombre;

  bool _guardando = false;

  @override
  void initState() {
    super.initState();

    _nombre = widget.nombre;
  }

  // Editar el nombre del usuario.
  Future<void> _editarNombre() async {
    if (_guardando) return;

    final nuevoNombre = await showDialog<String>(
      context: context,
      builder: (context) => _DialogoEditarNombre(
        nombre: _nombre,
      ),
    );

    if (!mounted ||
        nuevoNombre == null ||
        nuevoNombre == _nombre) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      await widget.onCambiarNombre(nuevoNombre);

      if (!mounted) return;

      setState(() {
        _nombre = nuevoNombre;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nombre actualizado correctamente.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo actualizar el nombre.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  // Mostrar la información de UniTask.
  void _mostrarAcercaDe() {
    showDialog<void>(
      context: context,
      builder: (context) => const _DialogoAcercaDe(),
    );
  }

  // Encabezado de cada apartado.
  Widget _tituloSeccion(String titulo) {
    return Text(
      titulo,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: TemaUniTask.verdeOscuro,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),

          children: [
            _tituloSeccion('Mi perfil'),

            const SizedBox(height: 12),

            // Tarjeta del perfil.
            Card(
              margin: EdgeInsets.zero,
              color: Colors.white,
              elevation: 0,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              child: ListTile(
                contentPadding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                leading: const CircleAvatar(
                  radius: 28,
                  backgroundColor: TemaUniTask.menta,

                  child: Icon(
                    Icons.person_outline_rounded,
                    color: TemaUniTask.verdeAgua,
                    size: 30,
                  ),
                ),

                title: Text(
                  _nombre,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: TemaUniTask.verdeOscuro,
                  ),
                ),

                subtitle: const Text(
                  'Nombre de usuario',
                ),

                trailing: _guardando
                    ? const SizedBox(
                  width: 22,
                  height: 22,

                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(
                  Icons.edit_outlined,
                  color: TemaUniTask.verdeAgua,
                ),

                onTap: _guardando
                    ? null
                    : _editarNombre,
              ),
            ),

            const SizedBox(height: 28),

            _tituloSeccion('Información'),

            const SizedBox(height: 12),

            // Información acerca de la aplicación.
            Card(
              margin: EdgeInsets.zero,
              color: Colors.white,
              elevation: 0,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),

              child: ListTile(
                contentPadding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),

                leading: const Icon(
                  Icons.info_outline_rounded,
                  color: TemaUniTask.verdeAgua,
                  size: 28,
                ),

                title: const Text(
                  'Acerca de UniTask',
                  style: TextStyle(
                    color: TemaUniTask.verdeOscuro,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                trailing: const Icon(
                  Icons.chevron_right_rounded,
                ),

                onTap: _mostrarAcercaDe,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Ventana para editar el nombre de usuario.
class _DialogoEditarNombre extends StatefulWidget {
  final String nombre;

  const _DialogoEditarNombre({
    required this.nombre,
  });

  @override
  State<_DialogoEditarNombre> createState() =>
      _DialogoEditarNombreState();
}

class _DialogoEditarNombreState
    extends State<_DialogoEditarNombre> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _controlador;

  @override
  void initState() {
    super.initState();

    _controlador = TextEditingController(
      text: widget.nombre,
    );
  }

  @override
  void dispose() {
    _controlador.dispose();

    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      _controlador.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),

      title: const Text(
        'Editar nombre',
        style: TextStyle(
          color: TemaUniTask.verdeOscuro,
          fontWeight: FontWeight.bold,
        ),
      ),

      content: Form(
        key: _formKey,

        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              const Text(
                'Introduce el nombre con el que '
                    'deseas aparecer en UniTask.',
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _controlador,
                autofocus: true,
                maxLength: 40,
                textCapitalization:
                TextCapitalization.words,
                textInputAction: TextInputAction.done,

                decoration: InputDecoration(
                  labelText: 'Nombre de usuario',

                  prefixIcon: const Icon(
                    Icons.person_outline_rounded,
                  ),

                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(14),
                  ),
                ),

                validator: (valor) {
                  if (valor == null ||
                      valor.trim().isEmpty) {
                    return 'Escribe tu nombre.';
                  }

                  return null;
                },

                onFieldSubmitted: (_) => _guardar(),
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },

          child: const Text('Cancelar'),
        ),

        FilledButton(
          onPressed: _guardar,

          child: const Text('Guardar cambios'),
        ),
      ],
    );
  }
}

// Ventana de información del proyecto.
class _DialogoAcercaDe extends StatelessWidget {
  const _DialogoAcercaDe();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFFEEFFFC),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
      ),

      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 360,
        ),

        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Easter egg.
              const Align(
                alignment: Alignment.topRight,

                child: Text(
                  'A',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF83B8B2),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Mascota de UniTask.
              ClipOval(
                child: Image.asset(
                  'assets/icon/unitask_icon.png',
                  width: 92,
                  height: 92,
                  fit: BoxFit.cover,

                  semanticLabel: 'Mascota de UniTask',

                  errorBuilder:
                      (context, error, stackTrace) {
                    return const CircleAvatar(
                      radius: 46,
                      backgroundColor: TemaUniTask.menta,

                      child: Icon(
                        Icons.school_rounded,
                        size: 48,
                        color: TemaUniTask.verdeAgua,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 14),

              const Text(
                'UniTask',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: TemaUniTask.verdeOscuro,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Gestor de tareas universitarias',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: TemaUniTask.verdeOscuro,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Versión 0.1.0',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 10),

              // Identificación del prototipo.
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: TemaUniTask.menta,

                  borderRadius:
                  BorderRadius.circular(20),
                ),

                child: const Text(
                  'Prototipo académico',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: TemaUniTask.verdeOscuro,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              const Divider(),

              const SizedBox(height: 12),

              const Text(
                'UniTask es una aplicación móvil '
                    'diseñada para facilitar la organización '
                    'de tareas, eventos y actividades '
                    'académicas de los estudiantes '
                    'universitarios.',

                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 14),

              const Text(
                'Este proyecto constituye un prototipo '
                    'funcional desarrollado con fines '
                    'educativos.',

                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 12),

              const Divider(),

              const SizedBox(height: 12),

              const Text(
                'Desarrollado por',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Jordan Eduardo R.R',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: TemaUniTask.verdeOscuro,
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,

                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },

                  child: const Text('Entendido'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}