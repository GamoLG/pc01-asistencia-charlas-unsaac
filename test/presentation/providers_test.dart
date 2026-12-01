import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pc01_asistencia_charlas/core/constants/app_constants.dart';
import 'package:pc01_asistencia_charlas/core/network/network_info.dart';
import 'package:pc01_asistencia_charlas/domain/entities/asistencia.dart';
import 'package:pc01_asistencia_charlas/domain/entities/charla.dart';
import 'package:pc01_asistencia_charlas/domain/entities/usuario.dart';
import 'package:pc01_asistencia_charlas/domain/repositories/asistencia_repository.dart';
import 'package:pc01_asistencia_charlas/presentation/providers/asistencia_provider.dart';

class MockAsistenciaRepo extends Mock implements AsistenciaRepository {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockAsistenciaRepo repo;
  late MockNetworkInfo networkInfo;
  late StreamController<bool> connController;

  const estudiante = Usuario(
    id: 'USR-191222',
    codigo: '191222',
    nombre: 'Sebastián Ninancuro',
    rol: RolUsuario.estudiante,
  );

  const charla = Charla(
    id: 'CH-01',
    titulo: 'IA en Medicina',
    ponente: 'Dr. Carlos Mendoza',
    area: 'Inteligencia Artificial',
    fecha: '2026-12-01',
    horaInicio: '09:00',
    duracionHoras: 3,
    aula: 'Paraninfo',
    descripcion: 'Grad-CAM',
  );

  setUpAll(() {
    registerFallbackValue(
      Asistencia(
        id: '1',
        charlaId: 'CH-01',
        charlaTitulo: 'T',
        horas: 2,
        estudianteCodigo: '191222',
        estudianteNombre: 'Est',
        metodo: MetodoAsistencia.qr,
        estado: EstadoAsistencia.validado,
        sincronizado: true,
        fechaRegistro: DateTime(2026),
      ),
    );
  });

  setUp(() {
    repo = MockAsistenciaRepo();
    networkInfo = MockNetworkInfo();
    connController = StreamController<bool>.broadcast();

    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(() => networkInfo.isSimulatedOffline).thenReturn(false);
    when(() => networkInfo.onConnectivityChanged)
        .thenAnswer((_) => connController.stream);
  });

  tearDown(() async {
    await connController.close();
  });

  group('AsistenciaProvider', () {
    test('registrarPorQr valida prefijo y registra asistencia validada', () async {
      final provider = AsistenciaProvider(
        asistenciaRepository: repo,
        networkInfo: networkInfo,
      );

      when(() => repo.registrarAsistencia(any()))
          .thenAnswer((inv) async => inv.positionalArguments.first as Asistencia);
      when(() => repo.obtenerPorEstudiante('191222')).thenAnswer(
            (_) async => [
          Asistencia(
            id: 'ASIS-CH-01-191222',
            charlaId: 'CH-01',
            charlaTitulo: 'IA en Medicina',
            horas: 3,
            estudianteCodigo: '191222',
            estudianteNombre: 'Sebastián Ninancuro',
            metodo: MetodoAsistencia.qr,
            estado: EstadoAsistencia.validado,
            sincronizado: true,
            fechaRegistro: DateTime(2026),
          ),
        ],
      );
      when(() => repo.obtenerTodas()).thenAnswer((_) async => []);

      // QR inválido retorna null
      final invalido = await provider.registrarPorQr(
        rawQr: 'OTRO_PREFIJO|CH-01|123',
        estudiante: estudiante,
        catalogo: const [charla],
      );
      expect(invalido, isNull);

      // QR válido registra y suma 3 horas validadas
      final valido = await provider.registrarPorQr(
        rawQr: '${AppConstants.qrPrefix}|CH-01|TOKEN2026',
        estudiante: estudiante,
        catalogo: const [charla],
      );
      expect(valido, isNotNull);
      expect(provider.horasValidadas, 3);
      expect(provider.totalCharlasRegistradas, 1);
    });

    test('registrarPorComprobante y validarComprobanteDocente actualizan estado', () async {
      final provider = AsistenciaProvider(
        asistenciaRepository: repo,
        networkInfo: networkInfo,
      );

      when(() => repo.registrarAsistencia(any()))
          .thenAnswer((inv) async => inv.positionalArguments.first as Asistencia);
      when(() => repo.obtenerPorEstudiante('191222')).thenAnswer((_) async => []);
      when(() => repo.obtenerTodas()).thenAnswer((_) async => []);
      when(() => repo.actualizarEstado('ASIS-CH-01-191222', EstadoAsistencia.validado))
          .thenAnswer((_) async {});

      final reg = await provider.registrarPorComprobante(
        charla: charla,
        estudiante: estudiante,
        archivoPath: '/tmp/certificado.pdf',
      );
      expect(reg.estado, EstadoAsistencia.pendiente);

      await provider.validarComprobanteDocente(
        'ASIS-CH-01-191222',
        EstadoAsistencia.validado,
      );
      verify(() => repo.actualizarEstado(
        'ASIS-CH-01-191222',
        EstadoAsistencia.validado,
      )).called(1);
    });
  });
}