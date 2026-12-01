import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pc01_asistencia_charlas/core/network/network_info.dart';
import 'package:pc01_asistencia_charlas/data/datasources/local_database_datasource.dart';
import 'package:pc01_asistencia_charlas/data/datasources/remote_api_datasource.dart';
import 'package:pc01_asistencia_charlas/data/models/asistencia_model.dart';
import 'package:pc01_asistencia_charlas/data/models/usuario_model.dart';
import 'package:pc01_asistencia_charlas/data/repositories/asistencia_repository_impl.dart';
import 'package:pc01_asistencia_charlas/data/repositories/auth_repository_impl.dart';
import 'package:pc01_asistencia_charlas/domain/entities/asistencia.dart';
import 'package:pc01_asistencia_charlas/domain/entities/usuario.dart';

class MockLocalDs extends Mock implements LocalDatabaseDataSource {}
class MockRemoteDs extends Mock implements RemoteApiDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockLocalDs localDs;
  late MockRemoteDs remoteDs;
  late MockNetworkInfo networkInfo;

  setUpAll(() {
    registerFallbackValue(
      const UsuarioModel(
        id: '1',
        codigo: '1',
        nombre: 'A',
        rol: RolUsuario.estudiante,
      ),
    );
    registerFallbackValue(
      AsistenciaModel(
        id: '1',
        charlaId: 'CH-1',
        charlaTitulo: 'T',
        horas: 2,
        estudianteCodigo: '1',
        estudianteNombre: 'A',
        metodo: MetodoAsistencia.qr,
        estado: EstadoAsistencia.validado,
        sincronizado: true,
        fechaRegistro: DateTime(2026),
      ),
    );
  });

  setUp(() {
    localDs = MockLocalDs();
    remoteDs = MockRemoteDs();
    networkInfo = MockNetworkInfo();
    when(() => networkInfo.isSimulatedOffline).thenReturn(false);
  });

  group('AuthRepositoryImpl', () {
    test('Autentica desde SQLite local sin llamar a Supabase si ya existe', () async {
      final repo = AuthRepositoryImpl(
        localDataSource: localDs,
        remoteDataSource: remoteDs,
        networkInfo: networkInfo,
      );
      const user = UsuarioModel(
        id: 'USR-1',
        codigo: '224871',
        nombre: 'Jhoel Luicho',
        rol: RolUsuario.estudiante,
      );

      when(() => localDs.autenticarUsuario('224871', RolUsuario.estudiante))
          .thenAnswer((_) async => user);

      final res = await repo.login('224871', RolUsuario.estudiante);
      expect(res?.codigo, '224871');
      verifyNever(() => remoteDs.buscarUsuarioRemoto(any()));
    });

    test('Descarga usuario desde Supabase y lo guarda en SQLite si no está en local', () async {
      final repo = AuthRepositoryImpl(
        localDataSource: localDs,
        remoteDataSource: remoteDs,
        networkInfo: networkInfo,
      );

      when(() => localDs.autenticarUsuario('191222', RolUsuario.estudiante))
          .thenAnswer((_) async => null);
      when(() => remoteDs.buscarUsuarioRemoto('191222')).thenAnswer(
            (_) async => {
          'codigo': '191222',
          'nombre': 'Sebastián Ninancuro',
          'rol': 'estudiante',
        },
      );
      when(() => localDs.insertarUsuario(any()))
          .thenAnswer((inv) async => inv.positionalArguments.first as UsuarioModel);

      final res = await repo.login('191222', RolUsuario.estudiante);
      expect(res, isNotNull);
      expect(res!.nombre, 'Sebastián Ninancuro');
      verify(() => localDs.insertarUsuario(any())).called(1);
    });

    test('precargarUsuariosOffline descarga lote y hace upsert en SQLite', () async {
      final repo = AuthRepositoryImpl(
        localDataSource: localDs,
        remoteDataSource: remoteDs,
        networkInfo: networkInfo,
      );

      when(() => remoteDs.obtenerTodosUsuariosRemotos()).thenAnswer(
            (_) async => [
          {'codigo': '191222', 'nombre': 'Est 1', 'rol': 'estudiante'},
          {'codigo': 'DOC-101', 'nombre': 'Doc 1', 'rol': 'docente'},
        ],
      );
      when(() => localDs.upsertUsuarios(any())).thenAnswer((_) async {});

      final count = await repo.precargarUsuariosOffline();
      expect(count, 2);
      verify(() => localDs.upsertUsuarios(any())).called(1);
    });
  });

  group('AsistenciaRepositoryImpl', () {
    test('registrarAsistencia guarda offline con sincronizado=false sin red', () async {
      final repo = AsistenciaRepositoryImpl(
        localDataSource: localDs,
        remoteDataSource: remoteDs,
        networkInfo: networkInfo,
      );

      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDs.insertarAsistencia(any())).thenAnswer((_) async {});

      final entrada = Asistencia(
        id: 'ASIS-1',
        charlaId: 'CH-01',
        charlaTitulo: 'Charla 1',
        horas: 2,
        estudianteCodigo: '224871',
        estudianteNombre: 'Jhoel',
        metodo: MetodoAsistencia.qr,
        estado: EstadoAsistencia.validado,
        sincronizado: true,
        fechaRegistro: DateTime(2026),
      );

      final guardada = await repo.registrarAsistencia(entrada);
      expect(guardada.sincronizado, isFalse);
      verifyNever(() => remoteDs.enviarAsistenciasSincronizadas(any()));
    });

    test('sincronizarPendientesOffline sube pendientes y descarga asistencias remotas', () async {
      final repo = AsistenciaRepositoryImpl(
        localDataSource: localDs,
        remoteDataSource: remoteDs,
        networkInfo: networkInfo,
      );

      final pendiente = AsistenciaModel(
        id: 'ASIS-P1',
        charlaId: 'CH-01',
        charlaTitulo: 'Charla 1',
        horas: 2,
        estudianteCodigo: '224871',
        estudianteNombre: 'Jhoel',
        metodo: MetodoAsistencia.qr,
        estado: EstadoAsistencia.validado,
        sincronizado: false,
        fechaRegistro: DateTime(2026),
      );

      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => localDs.obtenerPendientesSincronizacion())
          .thenAnswer((_) async => [pendiente]);
      when(() => remoteDs.enviarAsistenciasSincronizadas(any()))
          .thenAnswer((_) async => true);
      when(() => localDs.marcarComoSincronizadas(['ASIS-P1']))
          .thenAnswer((_) async {});
      when(() => remoteDs.obtenerAsistenciasRemotas())
          .thenAnswer((_) async => [pendiente]);
      when(() => localDs.upsertAsistencias(any())).thenAnswer((_) async {});

      final subidas = await repo.sincronizarPendientesOffline();
      expect(subidas, 1);
      verify(() => localDs.marcarComoSincronizadas(['ASIS-P1'])).called(1);
      verify(() => localDs.upsertAsistencias(any())).called(1);
    });
  });
}