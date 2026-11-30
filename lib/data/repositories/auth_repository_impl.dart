import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_database_datasource.dart';
import '../models/usuario_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDatabaseDataSource localDataSource;

  AuthRepositoryImpl({required this.localDataSource});

  @override
  Future<Usuario?> login(String codigo, RolUsuario rol) {
    return localDataSource.autenticarUsuario(codigo, rol);
  }

  @override
  Future<Usuario> registrar({
    required String codigo,
    required String nombre,
    required RolUsuario rol,
  }) {
    final nuevo = UsuarioModel(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch}',
      codigo: codigo.trim().toUpperCase(),
      nombre: nombre.trim(),
      rol: rol,
    );
    return localDataSource.insertarUsuario(nuevo);
  }
}