import 'package:flutter/foundation.dart';
import '../../core/security/token_storage.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;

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
        token:
        'jwt_${user.codigo}_${DateTime.now().millisecondsSinceEpoch}',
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
    _usuarioActual = null;
    _error = null;
    notifyListeners();
  }
}