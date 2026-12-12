// Acceso a la web de administración: pide la clave y solo deja pasar a la cuenta con el permiso
// `registro`. La sesión se cierra sola tras un rato sin uso.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:missale_mozarabicum/screens/admin_screen.dart';
import 'package:missale_mozarabicum/widgets/arco_herradura.dart';

/// Tiempo sin tocar nada tras el que se cierra la sesión
const tiempoSinUso = Duration(minutes: 15);

/// Navegador de la administración: al salir se vuelve a la pantalla de la clave desde cualquier sitio
final navegadorAdmin = GlobalKey<NavigatorState>();

Future<void> cerrarSesionAdmin() async {
  navegadorAdmin.currentState?.popUntil((r) => r.isFirst);
  await FirebaseAuth.instance.signOut();
}

/// Cierra la sesión tras [tiempoSinUso] sin toques ni teclado
class CierrePorInactividad extends StatefulWidget {
  final Widget child;
  const CierrePorInactividad({super.key, required this.child});

  @override
  State<CierrePorInactividad> createState() => _CierrePorInactividadState();
}

class _CierrePorInactividadState extends State<CierrePorInactividad> with WidgetsBindingObserver {
  late final Timer _reloj;
  DateTime _ultimoUso = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_tecla);
    _reloj = Timer.periodic(const Duration(seconds: 30), (_) => _comprobar());
  }

  @override
  void dispose() {
    _reloj.cancel();
    HardwareKeyboard.instance.removeHandler(_tecla);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool _tecla(KeyEvent _) {
    _usar();
    return false;
  }

  /// Primero se comprueba: con la pantalla apagada los relojes se paran
  void _usar() {
    _comprobar();
    _ultimoUso = DateTime.now();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _comprobar();
  }

  void _comprobar() {
    if (DateTime.now().difference(_ultimoUso) < tiempoSinUso) return;
    _ultimoUso = DateTime.now();
    if (FirebaseAuth.instance.currentUser != null) cerrarSesionAdmin();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _usar(),
        onPointerSignal: (_) => _usar(),
        child: widget.child,
      );
}

class AdminAcceso extends StatelessWidget {
  const AdminAcceso({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snap.data;
        if (user == null) return const _Acceso();
        return _ComprobarPermiso(user: user);
      },
    );
  }
}

/// Formulario estrecho y centrado, también en pantallas de ordenador
class _Centrado extends StatelessWidget {
  final List<Widget> children;
  const _Centrado({required this.children});

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(padding: const EdgeInsets.all(24), children: children),
        ),
      );
}

// ---------------------------------------------------------------------------
// Inicio de sesión con una clave única (decisión del usuario, 21/11/2026): hay una sola
// cuenta compartida, con correo fijo; solo se escribe la clave. La clave no está en el código:
// se pone o se cambia desde el ordenador con src/clave_registro.js del importador.
// ---------------------------------------------------------------------------

const _correoRegistro = 'registro@missalemozarabicum.web.app';

class _Acceso extends StatefulWidget {
  const _Acceso();

  @override
  State<_Acceso> createState() => _AccesoState();
}

class _AccesoState extends State<_Acceso> {
  final _clave = TextEditingController();
  bool _ocupado = false;
  bool _verClave = false;
  String? _error;

  Future<void> _entrar() async {
    if (_clave.text.isEmpty) return;
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      // La sesión se cierra al cerrar la pestaña: puede ser un ordenador compartido
      if (kIsWeb) await FirebaseAuth.instance.setPersistence(Persistence.SESSION);
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: _correoRegistro, password: _clave.text);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _mensajeError(e.code));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  String _mensajeError(String codigo) {
    switch (codigo) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Clave incorrecta.';
      case 'network-request-failed':
        return 'No hay conexión a internet.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un poco y vuelve a probar.';
      default:
        return 'No se ha podido entrar ($codigo).';
    }
  }

  @override
  void dispose() {
    _clave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administración')),
      body: _Centrado(
        children: [
          const Center(child: ArcoHerradura(alto: 130)),
          const SizedBox(height: 20),
          const Text('Página privada. Escribe la clave para entrar.', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          TextField(
            controller: _clave,
            obscureText: !_verClave,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Clave',
              suffixIcon: IconButton(
                icon: Icon(_verClave ? Icons.visibility_off : Icons.visibility),
                tooltip: _verClave ? 'Ocultar' : 'Mostrar',
                onPressed: () => setState(() => _verClave = !_verClave),
              ),
            ),
            onSubmitted: (_) => _entrar(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _ocupado ? null : _entrar, child: const Text('Entrar')),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Permiso: la cuenta debe tener `registro: true`, que se da desde el ordenador
// ---------------------------------------------------------------------------

class _ComprobarPermiso extends StatefulWidget {
  final User user;
  const _ComprobarPermiso({required this.user});

  @override
  State<_ComprobarPermiso> createState() => _ComprobarPermisoState();
}

class _ComprobarPermisoState extends State<_ComprobarPermiso> {
  late Future<bool> _permiso = _comprobar();

  /// Pide un pase nuevo a Firebase para enterarse si se acaba de dar el permiso
  Future<bool> _comprobar() async {
    final t = await widget.user.getIdTokenResult(true);
    return t.claims?['registro'] == true;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _permiso,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.data == true) return const AdminScreen();
        return Scaffold(
          appBar: AppBar(title: const Text('Administración')),
          body: _Centrado(
            children: [
              Text(
                snap.hasError
                    ? 'No se ha podido comprobar el permiso. ¿Hay conexión a internet?'
                    : 'Esta cuenta todavía no tiene permiso de administración.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => setState(() => _permiso = _comprobar()),
                child: const Text('Comprobar de nuevo'),
              ),
              TextButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('Cerrar sesión'),
              ),
            ],
          ),
        );
      },
    );
  }
}
