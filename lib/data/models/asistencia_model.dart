import '../../domain/entities/asistencia.dart';

class AsistenciaModel extends Asistencia {
  const AsistenciaModel({
    required super.id,
    required super.charlaId,
    required super.charlaTitulo,
    required super.horas,
    required super.estudianteCodigo,
    required super.estudianteNombre,
    required super.metodo,
    required super.estado,
    required super.sincronizado,
    super.comprobantePath,
    required super.fechaRegistro,
  });

  factory AsistenciaModel.fromEntity(Asistencia a) {
    return AsistenciaModel(
      id: a.id,
      charlaId: a.charlaId,
      charlaTitulo: a.charlaTitulo,
      horas: a.horas,
      estudianteCodigo: a.estudianteCodigo,
      estudianteNombre: a.estudianteNombre,
      metodo: a.metodo,
      estado: a.estado,
      sincronizado: a.sincronizado,
      comprobantePath: a.comprobantePath,
      fechaRegistro: a.fechaRegistro,
    );
  }

  factory AsistenciaModel.fromMap(Map<String, dynamic> map) {
    final rawSync = map['sincronizado'];
    final esSincronizado = rawSync == true || rawSync == 1;

    return AsistenciaModel(
      id: map['id'].toString(),
      charlaId: map['charla_id'].toString(),
      charlaTitulo: map['charla_titulo'].toString(),
      horas: (map['horas'] as num).toInt(),
      estudianteCodigo: map['estudiante_codigo'].toString(),
      estudianteNombre: map['estudiante_nombre'].toString(),
      metodo: map['metodo'].toString() == 'qr'
          ? MetodoAsistencia.qr
          : MetodoAsistencia.comprobante,
      estado: _parseEstado(map['estado'].toString()),
      sincronizado: esSincronizado,
      comprobantePath: map['comprobante_path']?.toString(),
      fechaRegistro: DateTime.parse(map['fecha_registro'].toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'charla_id': charlaId,
      'charla_titulo': charlaTitulo,
      'horas': horas,
      'estudiante_codigo': estudianteCodigo,
      'estudiante_nombre': estudianteNombre,
      'metodo': metodo == MetodoAsistencia.qr ? 'qr' : 'comprobante',
      'estado': estado.name,
      'sincronizado': sincronizado ? 1 : 0,
      'comprobante_path': comprobantePath,
      'fecha_registro': fechaRegistro.toIso8601String(),
    };
  }

  static EstadoAsistencia _parseEstado(String raw) {
    switch (raw.toLowerCase()) {
      case 'validado':
      case 'validada':
        return EstadoAsistencia.validado;
      case 'rechazado':
      case 'rechazada':
        return EstadoAsistencia.rechazado;
      default:
        return EstadoAsistencia.pendiente;
    }
  }
}