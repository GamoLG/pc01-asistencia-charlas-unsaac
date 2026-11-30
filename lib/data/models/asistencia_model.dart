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
    return AsistenciaModel(
      id: map['id'] as String,
      charlaId: map['charla_id'] as String,
      charlaTitulo: map['charla_titulo'] as String,
      horas: map['horas'] as int,
      estudianteCodigo: map['estudiante_codigo'] as String,
      estudianteNombre: map['estudiante_nombre'] as String,
      metodo: (map['metodo'] as String) == 'qr'
          ? MetodoAsistencia.qr
          : MetodoAsistencia.comprobante,
      estado: _parseEstado(map['estado'] as String),
      sincronizado: (map['sincronizado'] as int) == 1,
      comprobantePath: map['comprobante_path'] as String?,
      fechaRegistro: DateTime.parse(map['fecha_registro'] as String),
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
    switch (raw) {
      case 'validado':
        return EstadoAsistencia.validado;
      case 'rechazado':
        return EstadoAsistencia.rechazado;
      default:
        return EstadoAsistencia.pendiente;
    }
  }
}