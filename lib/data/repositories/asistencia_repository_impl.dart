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
    var rutaComprobante = asistencia.comprobantePath;

    if (conectado &&
        rutaComprobante != null &&
        rutaComprobante.isNotEmpty &&
        !rutaComprobante.startsWith('http')) {
      try {
        rutaComprobante = await remoteDataSource.subirComprobanteNube(
          filePath: rutaComprobante,
          estudianteCodigo: asistencia.estudianteCodigo,
          charlaId: asistencia.charlaId,
        );
      } catch (_) {}
    }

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
      comprobantePath: rutaComprobante,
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
      ) async {
    await localDataSource.actualizarEstadoAsistencia(asistenciaId, nuevoEstado);

    if (await networkInfo.isConnected) {
      try {
        final todas = await localDataSource.obtenerTodasAsistencias();
        final actualizada = todas.where((a) => a.id == asistenciaId).toList();
        if (actualizada.isNotEmpty) {
          await remoteDataSource.enviarAsistenciasSincronizadas(actualizada);
        }
      } catch (_) {}
    }
  }

  @override
  Future<int> sincronizarPendientesOffline() async {
    if (!await networkInfo.isConnected) return 0;

    final pendientes = await localDataSource.obtenerPendientesSincronizacion();
    int subidas = 0;

    if (pendientes.isNotEmpty) {
      final listosParaNube = <AsistenciaModel>[];
      for (final item in pendientes) {
        var pathActual = item.comprobantePath;
        if (pathActual != null &&
            pathActual.isNotEmpty &&
            !pathActual.startsWith('http')) {
          try {
            pathActual = await remoteDataSource.subirComprobanteNube(
              filePath: pathActual,
              estudianteCodigo: item.estudianteCodigo,
              charlaId: item.charlaId,
            );
          } catch (_) {}
        }
        listosParaNube.add(
          AsistenciaModel(
            id: item.id,
            charlaId: item.charlaId,
            charlaTitulo: item.charlaTitulo,
            horas: item.horas,
            estudianteCodigo: item.estudianteCodigo,
            estudianteNombre: item.estudianteNombre,
            metodo: item.metodo,
            estado: item.estado,
            sincronizado: true,
            comprobantePath: pathActual,
            fechaRegistro: item.fechaRegistro,
          ),
        );
      }

      final enviado =
      await remoteDataSource.enviarAsistenciasSincronizadas(listosParaNube);
      if (enviado) {
        await localDataSource
            .marcarComoSincronizadas(pendientes.map((e) => e.id).toList());
        subidas = pendientes.length;
      }
    }

    try {
      final remotas = await remoteDataSource.obtenerAsistenciasRemotas();
      await localDataSource.upsertAsistencias(remotas);
    } catch (_) {}

    return subidas;
  }
}