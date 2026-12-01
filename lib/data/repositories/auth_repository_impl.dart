import 'package:flutter/foundation.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_database_datasource.dart';
import '../datasources/remote_api_datasource.dart';
import '../models/usuario_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDatabaseDataSource localDataSource;
  final RemoteApiDataSource? remoteDataSource;
  final NetworkInfo? networkInfo;

  AuthRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
    this.networkInfo,
  });

  /// Descarga en segundo plano los 90 usuarios de Supabase a SQLite para uso sin Wi-Fi
  Future<int> precargarUsuariosOffline() async {
    if (remoteDataSource == null || (networkInfo?.isSimulatedOffline ?? false)) {
      return 0;
    }
    try {
      final remotos = await remoteDataSource!
          .obtenerTodosUsuariosRemotos()
          .timeout(const Duration(seconds: 15));
      if (remotos.isEmpty) return 0;

      final modelos = remotos.map((r) {
        final cod = r['codigo'].toString().trim().toUpperCase();
        final esDocente = r['rol'].toString().toLowerCase() == 'docente';
        return UsuarioModel(
          id: 'USR-SUPA-$cod',
          codigo: cod,
          nombre: r['nombre'].toString(),
          rol: esDocente ? RolUsuario.docente : RolUsuario.estudiante,
        );
      }).toList();

      await localDataSource.upsertUsuarios(modelos);
      debugPrint('Caché offline: ${modelos.length} usuarios sincronizados');
      return modelos.length;
    } catch (e) {
      debugPrint('Precarga offline de usuarios omitida: $e');
      return 0;
    }
  }

  @override
  Future<Usuario?> login(String codigo, RolUsuario rol) async {
    final codigoLimpio = codigo.trim().toUpperCase();

    // 1. Buscar primero en SQLite local (funciona 100% sin Wi-Fi)
    final local = await localDataSource.autenticarUsuario(codigoLimpio, rol);
    if (local != null) return local;

    // 2. Fallback a Supabase si aún no estaba en caché local
    if (remoteDataSource != null && !(networkInfo?.isSimulatedOffline ?? false)) {
      try {
        final remoto = await remoteDataSource!
            .buscarUsuarioRemoto(codigoLimpio)
            .timeout(const Duration(seconds: 15));

        if (remoto != null) {
          final rolRemoto = (remoto['rol'] ?? '').toString().toLowerCase();
          final rolEsperado = rol == RolUsuario.docente ? 'docente' : 'estudiante';

          if (rolRemoto == rolEsperado) {
            final nuevoLocal = UsuarioModel(
              id: 'USR-SUPA-$codigoLimpio',
              codigo: codigoLimpio,
              nombre: remoto['nombre'].toString(),
              rol: rol,
            );
            return await localDataSource.insertarUsuario(nuevoLocal);
          }
        }
      } catch (e) {
        debugPrint('Error en AuthRepositoryImpl.login con Supabase: $e');
      }
    }
    return null;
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