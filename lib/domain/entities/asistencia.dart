enum MetodoAsistencia { qr, comprobante }

enum EstadoAsistencia { validado, pendiente, rechazado }

class Asistencia {
  final String id;
  final String charlaId;
  final String charlaTitulo;
  final int horas;
  final String estudianteCodigo;
  final String estudianteNombre;
  final MetodoAsistencia metodo;
  final EstadoAsistencia estado;
  final bool sincronizado;
  final String? comprobantePath;
  final DateTime fechaRegistro;

  const Asistencia({
    required this.id,
    required this.charlaId,
    required this.charlaTitulo,
    required this.horas,
    required this.estudianteCodigo,
    required this.estudianteNombre,
    required this.metodo,
    required this.estado,
    required this.sincronizado,
    this.comprobantePath,
    required this.fechaRegistro,
  });
}