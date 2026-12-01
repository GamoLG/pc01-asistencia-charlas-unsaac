import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/errors/api_exceptions.dart';
import '../models/asistencia_model.dart';
import '../models/charla_model.dart';

typedef JsonRecord = Map<String, dynamic>;

class RemoteApiDataSource {
  SupabaseClient get _supabase => Supabase.instance.client;

  List<CharlaModel>? _cacheCharlas;
  DateTime? _ultimaConsultaCache;

  Future<bool> enviarAsistenciasSincronizadas(
      List<AsistenciaModel> pendientes,
      ) async {
    try {
      final payload = pendientes.map((a) {
        final map = a.toMap();
        map['sincronizado'] = true;
        return map;
      }).toList();

      await _supabase.from('asistencias').upsert(payload);
      return true;
    } on PostgrestException catch (e) {
      throw ServerException(
        int.tryParse(e.code ?? '500') ?? 500,
        'Error en Supabase PostgreSQL: ${e.message}',
      );
    } on SocketException {
      throw const NetworkException();
    } catch (_) {
      throw const NetworkException();
    }
  }

  Future<List<CharlaModel>> obtenerCharlasRemotas({
    bool forzarRecarga = false,
  }) async {
    if (!forzarRecarga &&
        _cacheCharlas != null &&
        _ultimaConsultaCache != null &&
        DateTime.now().difference(_ultimaConsultaCache!) <
            const Duration(minutes: 5)) {
      return _cacheCharlas!;
    }

    try {
      final response = await _supabase
          .from('charlas')
          .select()
          .order('fecha', ascending: true);

      final lista = (response as List<dynamic>)
          .map((item) => CharlaModel.fromMap(item as JsonRecord))
          .toList();

      _cacheCharlas = lista;
      _ultimaConsultaCache = DateTime.now();
      return lista;
    } on PostgrestException catch (e) {
      throw ServerException(
        int.tryParse(e.code ?? '500') ?? 500,
        'Error al consultar charlas en Supabase: ${e.message}',
      );
    } on SocketException {
      throw const NetworkException();
    } catch (_) {
      throw const NetworkException();
    }
  }

  Future<void> subirCharlaNube(CharlaModel charla) async {
    try {
      await _supabase.from('charlas').upsert(charla.toMap());
      _cacheCharlas = null;
    } on PostgrestException catch (e) {
      throw ServerException(
        int.tryParse(e.code ?? '500') ?? 500,
        'Error al guardar charla en Supabase: ${e.message}',
      );
    } on SocketException {
      throw const NetworkException();
    }
  }

  Future<String> subirComprobanteNube({
    required String filePath,
    required String estudianteCodigo,
    required String charlaId,
  }) async {
    try {
      final file = File(filePath);
      final ext = filePath.split('.').last;
      final storagePath =
          '$estudianteCodigo/${charlaId}_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _supabase.storage.from('comprobantes').upload(storagePath, file);
      return _supabase.storage.from('comprobantes').getPublicUrl(storagePath);
    } on StorageException catch (e) {
      throw ServerException(403, 'Error en Supabase Storage: ${e.message}');
    } on SocketException {
      throw const NetworkException();
    }
  }
}