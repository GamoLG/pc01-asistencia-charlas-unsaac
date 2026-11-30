import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'unsaac_charlas_asistencia.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id TEXT PRIMARY KEY,
            codigo TEXT UNIQUE NOT NULL,
            nombre TEXT NOT NULL,
            rol TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE charlas (
            id TEXT PRIMARY KEY,
            titulo TEXT NOT NULL,
            ponente TEXT NOT NULL,
            area TEXT NOT NULL,
            fecha TEXT NOT NULL,
            hora_inicio TEXT NOT NULL,
            duracion_horas INTEGER NOT NULL,
            aula TEXT NOT NULL,
            descripcion TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE asistencias (
            id TEXT PRIMARY KEY,
            charla_id TEXT NOT NULL,
            charla_titulo TEXT NOT NULL,
            horas INTEGER NOT NULL,
            estudiante_codigo TEXT NOT NULL,
            estudiante_nombre TEXT NOT NULL,
            metodo TEXT NOT NULL,
            estado TEXT NOT NULL,
            sincronizado INTEGER NOT NULL DEFAULT 0,
            comprobante_path TEXT,
            fecha_registro TEXT NOT NULL,
            UNIQUE(charla_id, estudiante_codigo)
          )
        ''');

        // Cuentas precargadas para demostración inmediata
        await db.insert('usuarios', {
          'id': 'USR-DOC-01',
          'codigo': 'DOC001',
          'nombre': 'Dr. Carlos Mendoza Quispe',
          'rol': 'docente',
        });

        await db.insert('usuarios', {
          'id': 'USR-EST-224871',
          'codigo': '224871',
          'nombre': 'Jhoel Alex Luicho Quispe',
          'rol': 'estudiante',
        });
      },
    );
  }
}