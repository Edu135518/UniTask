import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../datos/repositorio_tareas.dart';
import '../tema/tema_unitask.dart';
import '../servicios/servicio_perfil.dart';
import '../servicios/servicio_autenticacion.dart';

import '../pantallas/pantalla_principal.dart';
import '../pantallas/pantalla_crear_perfil.dart';
import '../pantallas/pantalla_desbloqueo.dart';

class UniTaskApp extends StatefulWidget {
  final ServicioPerfil? servicioPerfil;
  final ServicioAutenticacion? servicioAutenticacion;
  final RepositorioTareas? repositorioTareas;

  const UniTaskApp({
    super.key,
    this.servicioPerfil,
    this.servicioAutenticacion,
    this.repositorioTareas,
  });

  @override
  State<UniTaskApp> createState() =>
      _UniTaskAppState();
}

class _UniTaskAppState extends State<UniTaskApp>
    with WidgetsBindingObserver {
  late final ServicioPerfil _servicioPerfil;
  late final ServicioAutenticacion _autenticacion;

  String? _nombre;
  String? _errorCarga;
  String? _errorOperacion;

  bool _cargando = true;
  bool _ocupado = false;
  bool _desbloqueado = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _servicioPerfil =
        widget.servicioPerfil ?? ServicioPerfilLocal();

    _autenticacion = widget.servicioAutenticacion ??
        ServicioAutenticacionLocal();

    _cargarPerfil();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  // Comprueba si la aplicación está en primer plano.
  bool get _enPrimerPlano {
    final estado =
        WidgetsBinding.instance.lifecycleState;

    return estado == null ||
        estado == AppLifecycleState.resumed ||
        estado == AppLifecycleState.inactive;
  }

  // Bloquea UniTask cuando pasa a segundo plano.
  @override
  void didChangeAppLifecycleState(
      AppLifecycleState state,
      ) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_desbloqueado && mounted) {
        setState(() {
          _desbloqueado = false;
          _errorOperacion = null;
        });
      }
    }
  }

  // Recupera el perfil almacenado anteriormente.
  Future<void> _cargarPerfil() async {
    setState(() {
      _cargando = true;
      _errorCarga = null;
      _desbloqueado = false;
    });

    try {
      final nombre =
      await _servicioPerfil.leerNombre();

      if (!mounted) return;

      setState(() {
        _nombre = nombre;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorCarga =
        'No se pudo recuperar el perfil.';

        _cargando = false;
      });
    }
  }

  // Verifica la identidad antes de guardar
  // un perfil nuevo.
  Future<void> _guardarPerfil(String nombre) async {
    if (_ocupado) return;

    setState(() {
      _ocupado = true;
      _errorOperacion = null;
    });

    try {
      final autorizado =
      await _autenticacion.verificarIdentidad();

      if (!mounted) return;

      if (!autorizado) {
        setState(() {
          _errorOperacion =
          'No se completó la verificación.';
        });

        return;
      }

      await _servicioPerfil.guardarNombre(
        nombre.trim(),
      );

      if (!mounted) return;

      setState(() {
        _nombre = nombre.trim();
        _desbloqueado = _enPrimerPlano;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorOperacion =
        'No se pudo completar el registro. '
            'Comprueba la seguridad del dispositivo.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
        });
      }
    }
  }

  // Actualiza el nombre de un perfil existente.
  Future<void> _cambiarNombre(String nombre) async {
    final nuevoNombre = nombre.trim();

    if (nuevoNombre.isEmpty) {
      throw ArgumentError(
        'El nombre no puede estar vacío.',
      );
    }

    // Solo se permite editar el perfil
    // cuando la aplicación está desbloqueada.
    if (_ocupado ||
        !_desbloqueado ||
        _nombre == null) {
      throw StateError(
        'No se puede actualizar el perfil.',
      );
    }

    if (nuevoNombre == _nombre) return;

    setState(() {
      _ocupado = true;
    });

    try {
      // Guardar el nombre de manera permanente.
      await _servicioPerfil.guardarNombre(
        nuevoNombre,
      );

      if (!mounted) return;

      // Actualizar el nombre en toda la aplicación.
      setState(() {
        _nombre = nuevoNombre;
      });
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
        });
      }
    }
  }

  // Desbloquea un perfil existente.
  Future<void> _desbloquear() async {
    if (_ocupado) return;

    setState(() {
      _ocupado = true;
      _errorOperacion = null;
    });

    try {
      final autorizado =
      await _autenticacion.verificarIdentidad();

      if (!mounted) return;

      setState(() {
        if (autorizado && _enPrimerPlano) {
          _desbloqueado = true;
        } else {
          _errorOperacion =
          'No se completó la verificación.';
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorOperacion =
        'No fue posible verificar tu identidad. '
            'Comprueba que tienes configurado un '
            'bloqueo de pantalla.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _ocupado = false;
        });
      }
    }
  }

  // Selecciona la pantalla según el estado
  // de la aplicación.
  Widget _pantallaInicial() {
    // Pantalla de carga.
    if (_cargando) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Pantalla de error al recuperar el perfil.
    if (_errorCarga != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                ),

                const SizedBox(height: 16),

                Text(
                  _errorCarga!,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: _cargarPerfil,

                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Registro de un nuevo perfil.
    if (_nombre == null) {
      return PantallaCrearPerfil(
        onGuardar: _guardarPerfil,
        guardando: _ocupado,
        error: _errorOperacion,
      );
    }

    // Pantalla de autenticación.
    if (!_desbloqueado) {
      return PantallaDesbloqueo(
        onDesbloquear: _desbloquear,
        verificando: _ocupado,
        error: _errorOperacion,
      );
    }

    // Acceso a la pantalla principal
    // después de autenticarse.
    return PantallaPrincipal(
      nombre: _nombre!,
      repositorioTareas: widget.repositorioTareas,
      onCambiarNombre: _cambiarNombre,
    );
  }

  // Configuración general de UniTask.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      key: ValueKey(_desbloqueado),

      title: 'UniTask',

      debugShowCheckedModeBanner: false,

      // Idioma de la aplicación.
      locale: const Locale('es', 'EC'),

      supportedLocales: const [
        Locale('es', 'EC'),
        Locale('es'),
      ],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: TemaUniTask.claro,

      home: _pantallaInicial(),
    );
  }
}