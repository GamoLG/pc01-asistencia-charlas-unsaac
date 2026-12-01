import '../../core/network/network_info.dart';
import '../../domain/entities/charla.dart';
import '../../domain/repositories/charla_repository.dart';
import '../datasources/csv_charlas_datasource.dart';
import '../datasources/local_database_datasource.dart';
import '../datasources/remote_api_datasource.dart';
import '../models/charla_model.dart';

class CharlaRepositoryImpl implements CharlaRepository {
  final LocalDatabaseDataSource localDataSource;
  final CsvCharlasDataSource csvDataSource;
  final RemoteApiDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  CharlaRepositoryImpl({
    required this.localDataSource,
    required this.csvDataSource,
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<List<Charla>> obtenerCharlas() async {
    var locales = await localDataSource.obtenerCharlas();
    if (locales.isEmpty) {
      await importarDesdeCsvAsset();
      locales = await localDataSource.obtenerCharlas();
    }
    return locales;
  }

  @override
  Future<void> guardarCharla(Charla charla) async {
    final modelo = CharlaModel.fromEntity(charla);
    await localDataSource.upsertCharlas([modelo]);

    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.subirCharlaNube(modelo);
      } catch (_) {}
    }
  }

  @override
  Future<int> importarDesdeCsvAsset() async {
    final desdeCsv = await csvDataSource.cargarDesdeAsset();
    await localDataSource.upsertCharlas(desdeCsv);

    if (await networkInfo.isConnected) {
      for (final charla in desdeCsv) {
        try {
          await remoteDataSource.subirCharlaNube(charla);
        } catch (_) {}
      }
    }
    return desdeCsv.length;
  }

  @override
  Future<int> importarDesdeCsvTexto(String csvContenido) async {
    final desdeCsv = csvDataSource.parsearCsv(csvContenido);
    await localDataSource.upsertCharlas(desdeCsv);

    if (await networkInfo.isConnected) {
      for (final charla in desdeCsv) {
        try {
          await remoteDataSource.subirCharlaNube(charla);
        } catch (_) {}
      }
    }
    return desdeCsv.length;
  }

  @override
  Future<int> sincronizarDesdeApiRemota() async {
    if (!await networkInfo.isConnected) return 0;
    final remotas = await remoteDataSource.obtenerCharlasRemotas(
      forzarRecarga: true,
    );
    if (remotas.isNotEmpty) {
      await localDataSource.upsertCharlas(remotas);
    }
    return remotas.length;
  }
}