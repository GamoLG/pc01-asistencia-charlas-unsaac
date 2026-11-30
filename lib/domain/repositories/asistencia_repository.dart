import '../entities/asistencia.dart';

abstract class AsistenciaRepository {
  Future<Asistencia> registrarAsistencia(Asistencia asistencia);
  Future<List<Asistencia>> obtenerPorEstudiante(String estudianteCodigo);
  Future<List<Asistencia>> obtenerPorCharla(String charlaId);
  Future<List<Asistencia>> obtenerTodas();
  Future<void> actualizarEstado(String asistenciaId, EstadoAsistencia nuevoEstado);
  Future<int> sincronizarPendientesOffline();
}