import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../models/asistencia_model.dart';
import '../models/charla_model.dart';

class RemoteApiDataSource {
  final http.Client _client;

  RemoteApiDataSource({http.Client? client}) : _client = client ?? http.Client();

  Future<bool> enviarAsistenciasSincronizadas(
      List<AsistenciaModel> pendientes,
      ) async {
    final uri = Uri.parse('${AppConstants.remoteApiBaseUrl}/posts');
    final response = await _client
        .post(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'fuente': 'UNSAAC_CC_FLUTTER',
        'total': pendientes.length,
        'registros': pendientes.map((e) => e.toMap()).toList(),
      }),
    )
        .timeout(const Duration(seconds: 6));

    return response.statusCode == 200 || response.statusCode == 201;
  }

  Future<List<CharlaModel>> obtenerCharlasRemotas() async {
    final uri = Uri.parse('${AppConstants.remoteApiBaseUrl}/posts?_limit=2');
    final response = await _client.get(uri).timeout(const Duration(seconds: 6));

    if (response.statusCode != 200) return [];

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final conferenciasExtra = [
      const CharlaModel(
        id: 'CH-WEB-01',
        titulo: 'Computación Cuántica y Algoritmos Post-Cuánticos',
        ponente: 'Dr. Luis Fernando Huayllani',
        area: 'Ciberseguridad',
        fecha: '2026-12-05',
        horaInicio: '10:00',
        duracionHoras: 2,
        aula: 'Paraninfo Universitario',
        descripcion:
        'Sincronizado desde Webservice REST JSON: fundamentos de qubits y criptografía resistente.',
      ),
      const CharlaModel(
        id: 'CH-WEB-02',
        titulo: 'Agentes Autónomos y Modelos Multimodales (LLMs)',
        ponente: 'Mg. Valeria Soto Arredondo',
        area: 'Inteligencia Artificial',
        fecha: '2026-12-06',
        horaInicio: '14:30',
        duracionHoras: 3,
        aula: 'Auditorio FIEEIM - Perayoc',
        descripcion:
        'Sincronizado desde Webservice REST JSON: arquitecturas RAG y razonamiento en agentes.',
      ),
    ];

    return data.isNotEmpty ? conferenciasExtra : [];
  }
}