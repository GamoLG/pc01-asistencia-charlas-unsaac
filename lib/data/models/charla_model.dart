import '../../domain/entities/charla.dart';

class CharlaModel extends Charla {
  const CharlaModel({
    required super.id,
    required super.titulo,
    required super.ponente,
    required super.area,
    required super.fecha,
    required super.horaInicio,
    required super.duracionHoras,
    required super.aula,
    required super.descripcion,
  });

  factory CharlaModel.fromEntity(Charla charla) {
    return CharlaModel(
      id: charla.id,
      titulo: charla.titulo,
      ponente: charla.ponente,
      area: charla.area,
      fecha: charla.fecha,
      horaInicio: charla.horaInicio,
      duracionHoras: charla.duracionHoras,
      aula: charla.aula,
      descripcion: charla.descripcion,
    );
  }

  factory CharlaModel.fromMap(Map<String, dynamic> map) {
    return CharlaModel(
      id: map['id'].toString(),
      titulo: map['titulo'].toString(),
      ponente: map['ponente'].toString(),
      area: map['area'].toString(),
      fecha: map['fecha'].toString(),
      horaInicio: map['hora_inicio'].toString(),
      duracionHoras: int.tryParse(map['duracion_horas'].toString()) ?? 2,
      aula: map['aula'].toString(),
      descripcion: map['descripcion']?.toString() ?? '',
    );
  }

  factory CharlaModel.fromCsvRow(List<dynamic> row) {
    return CharlaModel(
      id: row[0].toString().trim(),
      titulo: row[1].toString().trim(),
      ponente: row[2].toString().trim(),
      area: row[3].toString().trim(),
      fecha: row[4].toString().trim(),
      horaInicio: row[5].toString().trim(),
      duracionHoras: int.tryParse(row[6].toString().trim()) ?? 2,
      aula: row[7].toString().trim(),
      descripcion: row.length > 8 ? row[8].toString().trim() : '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'ponente': ponente,
      'area': area,
      'fecha': fecha,
      'hora_inicio': horaInicio,
      'duracion_horas': duracionHoras,
      'aula': aula,
      'descripcion': descripcion,
    };
  }
}