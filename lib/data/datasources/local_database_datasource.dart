import 'package:sqflite/sqflite.dart';
import '../../core/database/app_database.dart';
import '../../domain/entities/asistencia.dart';
import '../../domain/entities/usuario.dart';
import '../models/asistencia_model.dart';
import '../models/charla_model.dart';
import '../models/usuario_model.dart';

class LocalDatabaseDataSource {
  final AppDatabase _dbProvider;

  LocalDatabaseDataSource({AppDatabase? dbProvider})
      : _dbProvider = dbProvider ?? AppDatabase.instance;

  Future<UsuarioModel?> autenticarUsuario(String codigo, RolUsuario rol) async {
    final db = await _dbProvider.database;
    final rolStr = rol == RolUsuario.docente ? 'docente' : 'estudiante';
    final res = await db.query(
      'usuarios',
      where: 'UPPER(codigo) = ? AND rol = ?',
      whereArgs: [codigo.trim().toUpperCase(), rolStr],
    );
    if (res.isEmpty) return null;
    return UsuarioModel.fromMap(res.first);
  }

  Future<UsuarioModel> insertarUsuario(UsuarioModel usuario) async {
    final db = await _dbProvider.database;
    await db.insert(
      'usuarios',
      usuario.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return usuario;
  }

  Future<void> upsertUsuarios(List<UsuarioModel> usuarios) async {
    if (usuarios.isEmpty) return;
    final db = await _dbProvider.database;
    final batch = db.batch();
    for (final u in usuarios) {
      batch.insert(
        'usuarios',
        u.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<CharlaModel>> obtenerCharlas() async {
    final db = await _dbProvider.database;
    final res = await db.query('charlas', orderBy: 'fecha ASC, hora_inicio ASC');
    return res.map(CharlaModel.fromMap).toList();
  }

  Future<void> upsertCharlas(List<CharlaModel> charlas) async {
    final db = await _dbProvider.database;
    final batch = db.batch();
    for (final c in charlas) {
      batch.insert(
        'charlas',
        c.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> insertarAsistencia(AsistenciaModel asistencia) async {
    final db = await _dbProvider.database;
    await db.insert(
      'asistencias',
      asistencia.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertAsistencias(List<AsistenciaModel> asistencias) async {
    if (asistencias.isEmpty) return;
    final db = await _dbProvider.database;
    final batch = db.batch();
    for (final a in asistencias) {
      batch.insert(
        'asistencias',
        a.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<AsistenciaModel>> obtenerAsistenciasPorEstudiante(
      String codigo,
      ) async {
    final db = await _dbProvider.database;
    final res = await db.query(
      'asistencias',
      where: 'UPPER(estudiante_codigo) = ?',
      whereArgs: [codigo.trim().toUpperCase()],
      orderBy: 'fecha_registro DESC',
    );
    return res.map(AsistenciaModel.fromMap).toList();
  }

  Future<List<AsistenciaModel>> obtenerAsistenciasPorCharla(
      String charlaId,
      ) async {
    final db = await _dbProvider.database;
    final res = await db.query(
      'asistencias',
      where: 'charla_id = ?',
      whereArgs: [charlaId],
      orderBy: 'fecha_registro DESC',
    );
    return res.map(AsistenciaModel.fromMap).toList();
  }

  Future<List<AsistenciaModel>> obtenerTodasAsistencias() async {
    final db = await _dbProvider.database;
    final res = await db.query('asistencias', orderBy: 'fecha_registro DESC');
    return res.map(AsistenciaModel.fromMap).toList();
  }

  Future<void> actualizarEstadoAsistencia(
      String id,
      EstadoAsistencia estado,
      ) async {
    final db = await _dbProvider.database;
    await db.update(
      'asistencias',
      {'estado': estado.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<AsistenciaModel>> obtenerPendientesSincronizacion() async {
    final db = await _dbProvider.database;
    final res = await db.query(
      'asistencias',
      where: 'sincronizado = ?',
      whereArgs: [0],
    );
    return res.map(AsistenciaModel.fromMap).toList();
  }

  Future<void> marcarComoSincronizadas(List<String> ids) async {
    if (ids.isEmpty) return;
    final db = await _dbProvider.database;
    final batch = db.batch();
    for (final id in ids) {
      batch.update(
        'asistencias',
        {'sincronizado': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }
}