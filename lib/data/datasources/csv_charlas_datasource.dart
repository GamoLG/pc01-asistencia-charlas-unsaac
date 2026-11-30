import 'package:flutter/services.dart' show rootBundle;
import '../../core/constants/app_constants.dart';
import '../models/charla_model.dart';

class CsvCharlasDataSource {
  Future<List<CharlaModel>> cargarDesdeAsset() async {
    final contenido = await rootBundle.loadString(AppConstants.csvAssetPath);
    return parsearCsv(contenido);
  }

  List<CharlaModel> parsearCsv(String contenidoCsv) {
    final lineas = contenidoCsv
        .replaceAll('\r\n', '\n')
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();

    if (lineas.length <= 1) return [];

    final charlas = <CharlaModel>[];
    for (int i = 1; i < lineas.length; i++) {
      final columnas = _dividirFilaCsv(lineas[i]);
      if (columnas.length >= 8 && columnas[0].isNotEmpty) {
        charlas.add(CharlaModel.fromCsvRow(columnas));
      }
    }
    return charlas;
  }

  List<String> _dividirFilaCsv(String linea) {
    final resultado = <String>[];
    final buffer = StringBuffer();
    bool enComillas = false;

    for (int i = 0; i < linea.length; i++) {
      final char = linea[i];
      if (char == '"') {
        enComillas = !enComillas;
      } else if (char == ',' && !enComillas) {
        resultado.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    resultado.add(buffer.toString().trim());
    return resultado;
  }
}