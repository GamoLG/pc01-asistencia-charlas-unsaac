enum RolUsuario { docente, estudiante }

class Usuario {
  final String id;
  final String codigo;
  final String nombre;
  final RolUsuario rol;

  const Usuario({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.rol,
  });
}