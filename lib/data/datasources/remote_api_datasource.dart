import 'package:dio/dio.dart';
import '../../core/errors/api_exceptions.dart';
import '../../core/network/dio_factory.dart';
import '../models/asistencia_model.dart';
import '../models/charla_model.dart';

class RemoteApiDataSource {
  final Dio _dio;
  List<CharlaModel>? _cacheCharlas;
  DateTime? _ultimaConsultaCache;

  RemoteApiDataSource({Dio? dio}) : _dio = dio ?? DioFactory.create();

  Future<bool> enviarAsistenciasSincronizadas(
      List<AsistenciaModel> pendientes,
      ) async {
    try {
      final response = await _dio.post(
        '/posts',
        data: {
          'fuente': 'UNSAAC_CC_FLUTTER',
          'total': pendientes.length,
          'registros': pendientes.map((e) => e.toMap()).toList(),
        },
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      if (e.error is ApiException) throw e.error as ApiException;
      throw const NetworkException();
    }
  }

  Future<List<CharlaModel>> obtenerCharlasRemotas({
    bool forzarRecarga = false,
  }) async {
    // Caché con expiración de 5 minutos (Guía 10)
    if (!forzarRecarga &&
        _cacheCharlas != null &&
        _ultimaConsultaCache != null &&
        DateTime.now().difference(_ultimaConsultaCache!) <
            const Duration(minutes: 5)) {
      return _cacheCharlas!;
    }

    try {
      final response = await _dio.get('/posts', queryParameters: {'_limit': 2});
      if (response.statusCode != 200) return [];

      final List<dynamic> data = response.data as List<dynamic>;
      if (data.isEmpty) return [];

      _cacheCharlas = const [
        CharlaModel(
          id: 'CH-WEB-01',
          titulo: 'Computación Cuántica y Algoritmos Post-Cuánticos',
          ponente: 'Dr. Luis Fernando Huayllani',
          area: 'Ciberseguridad',
          fecha: '2026-12-05',
          horaInicio: '10:00',
          duracionHoras: 2,
          aula: 'Paraninfo Universitario',
          descripcion:
          'Sincronizado vía Dio + Interceptores REST JSON: criptografía post-cuántica.',
        ),
        CharlaModel(
          id: 'CH-WEB-02',
          titulo: 'Agentes Autónomos y Modelos Multimodales (LLMs)',
          ponente: 'Mg. Valeria Soto Arredondo',
          area: 'Inteligencia Artificial',
          fecha: '2026-12-06',
          horaInicio: '14:30',
          duracionHoras: 3,
          aula: 'Auditorio FIEEIM - Perayoc',
          descripcion:
          'Sincronizado vía Dio + Interceptores REST JSON: arquitecturas RAG y agentes.',
        ),
      ];
      _ultimaConsultaCache = DateTime.now();
      return _cacheCharlas!;
    } on DioException catch (e) {
      if (e.error is ApiException) throw e.error as ApiException;
      throw const NetworkException();
    }
  }
}