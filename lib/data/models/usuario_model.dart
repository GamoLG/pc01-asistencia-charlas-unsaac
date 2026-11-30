import '../../domain/entities/usuario.dart';

class UsuarioModel extends Usuario {
  const UsuarioModel({
    required super.id,
    required super.codigo,
    required super.nombre,
    required super.rol,
  });

  factory UsuarioModel.fromMap(Map<String, dynamic> map) {
    return UsuarioModel(
      id: map['id'] as String,
      codigo: map['codigo'] as String,
      nombre: map['nombre'] as String,
      rol: (map['rol'] as String) == 'docente'
          ? RolUsuario.docente
          : RolUsuario.estudiante,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'codigo': codigo,
      'nombre': nombre,
      'rol': rol == RolUsuario.docente ? 'docente' : 'estudiante',
    };
  }
}