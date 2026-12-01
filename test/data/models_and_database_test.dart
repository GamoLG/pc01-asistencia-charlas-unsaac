import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pc01_asistencia_charlas/data/datasources/local_database_datasource.dart';
import 'package:pc01_asistencia_charlas/data/models/asistencia_model.dart';
import 'package:pc01_asistencia_charlas/data/models/charla_model.dart';
import 'package:pc01_asistencia_charlas/data/models/usuario_model.dart';
import 'package:pc01_asistencia_charlas/domain/entities/asistencia.dart';
import 'package:pc01_asistencia_charlas/domain/entities/usuario.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('Modelos de Datos (JSON/Map Serialization)', () {
    test('UsuarioModel convierte correctamente entre Map y Entidad', () {
      final map = {
        'id': 'USR-191222',
        'codigo': '191222',
        'nombre': 'Sebastián Ninancuro',
        'rol': 'estudiante',
      };
      final model = UsuarioModel.fromMap(map);
      expect(model.codigo, '191222');
      expect(model.rol, RolUsuario.estudiante);
      expect(model.toMap()['rol'], 'estudiante');

      final docente = UsuarioModel.fromMap({...map, 'rol': 'docente'});
      expect(docente.rol, RolUsuario.docente);
      expect(docente.toMap()['rol'], 'docente');
    });

    test('AsistenciaModel soporta bool (Supabase) e int (SQLite) y estados', () {
      final baseMap = {
        'id': 'ASIS-CH01-191222',
        'charla_id': 'CH-01',
        'charla_titulo': 'IA Médica',
        'horas': 2,
        'estudiante_codigo': '191222',
        'estudiante_nombre': 'Sebastián Ninancuro',
        'metodo': 'qr',
        'estado': 'validada',
        'sincronizado': true,
        'comprobante_path': null,
        'fecha_registro': '2026-12-01T10:00:00.000',
      };

      final desdeSupabase = AsistenciaModel.fromMap(baseMap);
      expect(desdeSupabase.sincronizado, isTrue);
      expect(desdeSupabase.estado, EstadoAsistencia.validado);
      expect(desdeSupabase.metodo, MetodoAsistencia.qr);

      final desdeSqlite = AsistenciaModel.fromMap({
        ...baseMap,
        'metodo': 'comprobante',
        'estado': 'rechazado',
        'sincronizado': 0,
      });
      expect(desdeSqlite.sincronizado, isFalse);
      expect(desdeSqlite.estado, EstadoAsistencia.rechazado);
      expect(desdeSqlite.metodo, MetodoAsistencia.comprobante);
      expect(desdeSqlite.toMap()['sincronizado'], 0);
    });

    test('CharlaModel serializa y deserializa correctamente', () {
      final map = {
        'id': 'CH-01',
        'titulo': 'Deep Learning en Cusco',
        'ponente': 'Dr. Carlos Mendoza',
        'area': 'Inteligencia Artificial',
        'fecha': '2026-12-01',
        'hora_inicio': '09:00',
        'duracion_horas': 3,
        'aula': 'Paraninfo',
        'descripcion': 'Taller práctico',
      };
      final charla = CharlaModel.fromMap(map);
      expect(charla.id, 'CH-01');
      expect(charla.duracionHoras, 3);
      expect(charla.toMap()['titulo'], 'Deep Learning en Cusco');
    });
  });

  group('LocalDatabaseDataSource (SQLite Offline)', () {
    late LocalDatabaseDataSource localDs;

    setUp(() {
      localDs = LocalDatabaseDataSource();
    });

    test('Inserta, actualiza masivamente y autentica usuarios', () async {
      const u1 = UsuarioModel(
        id: 'USR-TEST-1',
        codigo: '193220',
        nombre: 'Estudiante Prueba',
        rol: RolUsuario.estudiante,
      );
      await localDs.upsertUsuarios([u1]);

      final autenticado =
      await localDs.autenticarUsuario('193220', RolUsuario.estudiante);
      expect(autenticado, isNotNull);
      expect(autenticado!.nombre, 'Estudiante Prueba');

      final rolIncorrecto =
      await localDs.autenticarUsuario('193220', RolUsuario.docente);
      expect(rolIncorrecto, isNull);
    });

    test('CRUD de charlas y asistencias pendientes de sincronización', () async {
      const charla = CharlaModel(
        id: 'CH-TEST-01',
        titulo: 'Seguridad Informática',
        ponente: 'Mg. Sofía Huamán',
        area: 'Ciberseguridad',
        fecha: '2026-12-02',
        horaInicio: '10:00',
        duracionHoras: 2,
        aula: 'Auditorio FIEEIM',
        descripcion: 'Pentesting móvil',
      );
      await localDs.upsertCharlas([charla]);
      final charlas = await localDs.obtenerCharlas();
      expect(charlas.any((c) => c.id == 'CH-TEST-01'), isTrue);

      final asistencia = AsistenciaModel(
        id: 'ASIS-TEST-01',
        charlaId: 'CH-TEST-01',
        charlaTitulo: 'Seguridad Informática',
        horas: 2,
        estudianteCodigo: '193220',
        estudianteNombre: 'Estudiante Prueba',
        metodo: MetodoAsistencia.qr,
        estado: EstadoAsistencia.pendiente,
        sincronizado: false,
        fechaRegistro: DateTime(2026, 12, 1, 11, 0),
      );

      await localDs.insertarAsistencia(asistencia);
      final pendientes = await localDs.obtenerPendientesSincronizacion();
      expect(pendientes.any((a) => a.id == 'ASIS-TEST-01'), isTrue);

      await localDs.actualizarEstadoAsistencia(
        'ASIS-TEST-01',
        EstadoAsistencia.validado,
      );
      await localDs.marcarComoSincronizadas(['ASIS-TEST-01']);

      final delEstudiante =
      await localDs.obtenerAsistenciasPorEstudiante('193220');
      final item = delEstudiante.firstWhere((a) => a.id == 'ASIS-TEST-01');
      expect(item.estado, EstadoAsistencia.validado);
      expect(item.sincronizado, isTrue);
    });
  });
}