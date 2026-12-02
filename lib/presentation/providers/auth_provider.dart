import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/security/token_storage.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;
  bool _googleInicializado = false;

  static const String _serverClientId =
      '445279152140-sp9u2ron49ivl55uio87och56kpq5gea.apps.googleusercontent.com';

  Usuario? _usuarioActual;
  bool _cargando = false;
  String? _error;

  AuthProvider({required this.authRepository});

  Usuario? get usuarioActual => _usuarioActual;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get estaAutenticado => _usuarioActual != null;

  Future<bool> iniciarSesion(String codigo, RolUsuario rol) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final user = await authRepository.login(codigo, rol);
      if (user == null) {
        _error = 'Código no encontrado para ese rol. Regístrate abajo.';
        _cargando = false;
        notifyListeners();
        return false;
      }
      _usuarioActual = user;
      await TokenStorage.saveSession(
        token: 'jwt_${user.codigo}_${DateTime.now().millisecondsSinceEpoch}',
        codigo: user.codigo,
        rol: user.rol.name,
      );
      _cargando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al iniciar sesión: $e';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> iniciarSesionConGoogle(RolUsuario rol) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      if (!_googleInicializado) {
        await GoogleSignIn.instance.initialize(
          serverClientId: _serverClientId,
        );
        _googleInicializado = true;
      }

      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCred =
      await FirebaseAuth.instance.signInWithCredential(credential);
      final fbUser = userCred.user;

      if (fbUser == null) {
        throw Exception('No se pudo obtener el perfil de Google.');
      }

      final email = fbUser.email ?? '';
      final codigo = email.toLowerCase().endsWith('@unsaac.edu.pe')
          ? email.split('@').first.toUpperCase()
          : fbUser.uid.substring(0, 8).toUpperCase();

      final nombre = (fbUser.displayName?.trim().isNotEmpty ?? false)
          ? fbUser.displayName!.trim()
          : email.split('@').first;

      var user = await authRepository.login(codigo, rol);
      user ??= await authRepository.registrar(
        codigo: codigo,
        nombre: nombre,
        rol: rol,
      );

      _usuarioActual = user;
      final firebaseToken = await fbUser.getIdToken();
      await TokenStorage.saveSession(
        token: firebaseToken ?? 'google_${user.codigo}',
        codigo: user.codigo,
        rol: user.rol.name,
      );

      _cargando = false;
      notifyListeners();
      return true;
    } on GoogleSignInException catch (e) {
      _error = e.code == GoogleSignInExceptionCode.canceled
          ? 'Inicio de sesión con Google cancelado.'
          : 'Error de Google Sign-In: ${e.description ?? e.code.name}';
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'No se pudo autenticar con Google: $e';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registrarYEntrar({
    required String codigo,
    required String nombre,
    required RolUsuario rol,
  }) async {
    if (codigo.trim().isEmpty || nombre.trim().isEmpty) {
      _error = 'Completa tu código universitario/docente y nombre completo.';
      notifyListeners();
      return false;
    }

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _usuarioActual = await authRepository.registrar(
        codigo: codigo,
        nombre: nombre,
        rol: rol,
      );
      await TokenStorage.saveSession(
        token:
        'jwt_${_usuarioActual!.codigo}_${DateTime.now().millisecondsSinceEpoch}',
        codigo: _usuarioActual!.codigo,
        rol: _usuarioActual!.rol.name,
      );
      _cargando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'No se pudo registrar: $e';
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> cerrarSesion() async {
    await TokenStorage.clear();
    try {
      await FirebaseAuth.instance.signOut();
      if (_googleInicializado) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    _usuarioActual = null;
    _error = null;
    notifyListeners();
  }
}