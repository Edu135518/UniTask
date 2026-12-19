import 'package:flutter/material.dart';

import '../tema/tema_unitask.dart';
import '../datos/repositorio_tareas.dart';
import '../datos/base_datos_tareas.dart';

import 'vista_tareas.dart';
import 'nueva_tarea.dart';
import 'agenda_academica.dart';
import 'pantalla_configuracion.dart';

class PantallaPrincipal extends StatefulWidget {
  final String nombre;
  final RepositorioTareas? repositorioTareas;
  final Future<void> Function(String)? onCambiarNombre;

  const PantallaPrincipal({
    super.key,
    required this.nombre,
    this.repositorioTareas,
    this.onCambiarNombre,
  });

  @override
  State<PantallaPrincipal> createState() =>
      _PantallaPrincipalState();
}

class _PantallaPrincipalState
    extends State<PantallaPrincipal> {
  late final RepositorioTareas _repositorio;

  int _indiceSeleccionado = 0;
  int _revisionTareas = 0;

  bool _registrando = false;

  @override
  void initState() {
    super.initState();

    _repositorio = widget.repositorioTareas ??
        BaseDatosTareas.instancia;
  }

  // Abre la pantalla de configuración.
  Future<void> _abrirConfiguracion() async {
    final cambiarNombre = widget.onCambiarNombre;

    if (cambiarNombre == null || _registrando) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => PantallaConfiguracion(
          nombre: widget.nombre,
          onCambiarNombre: cambiarNombre,
        ),
      ),
    );
  }

  // Abre el registro desde el botón central.
  Future<void> _registrarTarea() async {
    if (_registrando) return;

    setState(() {
      _registrando = true;
    });

    try {
      final guardada =
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) => NuevaTareaScreen(
            onGuardar: (tarea) async {
              await _repositorio.crear(tarea);
            },
          ),
        ),
      );

      if (!mounted) return;

      if (guardada == true) {
        setState(() {
          _indiceSeleccionado = 0;
          _revisionTareas++;
        });
      }
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir el registro de tareas.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _registrando = false;
        });
      }
    }
  }

  // Controla las tres opciones de navegación.
  void _seleccionarDestino(int indice) {
    if (_registrando) return;

    if (indice == 1) {
      _registrarTarea();
      return;
    }

    setState(() {
      _indiceSeleccionado = indice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.school_rounded,
              color: TemaUniTask.verdeAgua,
              size: 30,
            ),

            SizedBox(width: 10),

            Text(
              'UniTask',

              style: TextStyle(
                color: TemaUniTask.verdeOscuro,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        // Botón de configuración.
        actions: [
          if (widget.onCambiarNombre != null)
            IconButton(
              tooltip: 'Configuración',

              onPressed: _registrando
                  ? null
                  : _abrirConfiguracion,

              icon: const Icon(
                Icons.settings_outlined,
                color: TemaUniTask.verdeOscuro,
                size: 27,
              ),
            ),

          const SizedBox(width: 8),
        ],
      ),

      // Pantallas principales.
      body: IndexedStack(
        index: _indiceSeleccionado == 0 ? 0 : 1,

        children: [
          VistaTareas(
            key: ValueKey(_revisionTareas),
            nombre: widget.nombre,
            repositorio: _repositorio,
          ),

          AgendaAcademica(
            repositorioTareas: _repositorio,
            activa: _indiceSeleccionado == 2,
          ),
        ],
      ),

      // Conservamos la navegación acordada.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceSeleccionado,
        indicatorColor: TemaUniTask.menta,
        onDestinationSelected: _seleccionarDestino,

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.add_circle_rounded,
              size: 40,
              color: TemaUniTask.verdeAgua,
            ),

            label: 'Nueva tarea',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.calendar_month_outlined,
            ),

            selectedIcon: Icon(
              Icons.calendar_month_rounded,
            ),

            label: 'Agenda',
          ),
        ],
      ),
    );
  }
}