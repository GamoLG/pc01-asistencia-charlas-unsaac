import '../../core/network/network_info.dart';
import '../../domain/entities/asistencia.dart';
import '../../domain/repositories/asistencia_repository.dart';
import '../datasources/local_database_datasource.dart';
import '../datasources/remote_api_datasource.dart';
import '../models/asistencia_model.dart';

class AsistenciaRepositoryImpl implements AsistenciaRepository {
  final LocalDatabaseDataSource localDataSource;
  final RemoteApiDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AsistenciaRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Asistencia> registrarAsistencia(Asistencia asistencia) async {
    final conectado = await networkInfo.isConnected;
    var modelo = AsistenciaModel(
      id: asistencia.id,
      charlaId: asistencia.charlaId,
      charlaTitulo: asistencia.charlaTitulo,
      horas: asistencia.horas,
      estudianteCodigo: asistencia.estudianteCodigo,
      estudianteNombre: asistencia.estudianteNombre,
      metodo: asistencia.metodo,
      estado: asistencia.estado,
      sincronizado: conectado,
      comprobantePath: asistencia.comprobantePath,
      fechaRegistro: asistencia.fechaRegistro,
    );

    if (conectado) {
      try {
        await remoteDataSource.enviarAsistenciasSincronizadas([modelo]);
      } catch (_) {
        modelo = AsistenciaModel(
          id: modelo.id,
          charlaId: modelo.charlaId,
          charlaTitulo: modelo.charlaTitulo,
          horas: modelo.horas,
          estudianteCodigo: modelo.estudianteCodigo,
          estudianteNombre: modelo.estudianteNombre,
          metodo: modelo.metodo,
          estado: modelo.estado,
          sincronizado: false,
          comprobantePath: modelo.comprobantePath,
          fechaRegistro: modelo.fechaRegistro,
        );
      }
    }

    await localDataSource.insertarAsistencia(modelo);
    return modelo;
  }

  @override
  Future<List<Asistencia>> obtenerPorEstudiante(String estudianteCodigo) {
    return localDataSource.obtenerAsistenciasPorEstudiante(estudianteCodigo);
  }

  @override
  Future<List<Asistencia>> obtenerPorCharla(String charlaId) {
    return localDataSource.obtenerAsistenciasPorCharla(charlaId);
  }

  @override
  Future<List<Asistencia>> obtenerTodas() {
    return localDataSource.obtenerTodasAsistencias();
  }

  @override
  Future<void> actualizarEstado(
      String asistenciaId,
      EstadoAsistencia nuevoEstado,
      ) {
    return localDataSource.actualizarEstadoAsistencia(asistenciaId, nuevoEstado);
  }

  @override
  Future<int> sincronizarPendientesOffline() async {
    if (!await networkInfo.isConnected) return 0;
    final pendientes = await localDataSource.obtenerPendientesSincronizacion();
    if (pendientes.isEmpty) return 0;

    final enviado =
    await remoteDataSource.enviarAsistenciasSincronizadas(pendientes);
    if (enviado) {
      await localDataSource
          .marcarComoSincronizadas(pendientes.map((e) => e.id).toList());
      return pendientes.length;
    }
    return 0;
  }
}