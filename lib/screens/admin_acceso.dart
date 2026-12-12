// Acceso al registro dominical: pide la clave y solo deja pasar a la cuenta con el permiso `registro`.
// La sesión queda guardada en el navegador hasta que se cierra (decisión del usuario, 12/12/2026).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:missale_mozarabicum/screens/registro_screen.dart';
import 'package:missale_mozarabicum/widgets/arco_herradura.dart';

/// Pide la clave si hace falta y muestra el registro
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
      // Se guarda la sesión en el navegador, no la clave: no hay que volver a escribirla
      if (kIsWeb) await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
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
      appBar: AppBar(title: const Text('Registro dominical')),
      body: _Centrado(
        children: [
          const Center(child: ArcoHerradura(alto: 130)),
          const SizedBox(height: 20),
          const Text('Estos datos son privados. Escribe la clave para entrar.', textAlign: TextAlign.center),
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
          const SizedBox(height: 16),
          Text(
            'Solo hay que escribirla una vez en este navegador. En un ordenador compartido, cierra la sesión al terminar.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).hintColor),
          ),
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
        if (snap.data == true) return const RegistroScreen();
        return Scaffold(
          appBar: AppBar(title: const Text('Registro dominical')),
          body: _Centrado(
            children: [
              Text(
                snap.hasError
                    ? 'No se ha podido comprobar el permiso. ¿Hay conexión a internet?'
                    : 'Esta cuenta todavía no tiene permiso para el registro.',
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
