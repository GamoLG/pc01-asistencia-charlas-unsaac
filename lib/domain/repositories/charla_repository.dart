import '../entities/charla.dart';

abstract class CharlaRepository {
  Future<List<Charla>> obtenerCharlas();
  Future<void> guardarCharla(Charla charla);
  Future<int> importarDesdeCsvAsset();
  Future<int> importarDesdeCsvTexto(String csvContenido);
  Future<int> sincronizarDesdeApiRemota();
}