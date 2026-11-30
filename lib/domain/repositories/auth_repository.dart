import '../entities/usuario.dart';

abstract class AuthRepository {
  Future<Usuario?> login(String codigo, RolUsuario rol);
  Future<Usuario> registrar({
    required String codigo,
    required String nombre,
    required RolUsuario rol,
  });
}