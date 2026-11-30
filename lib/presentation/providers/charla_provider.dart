import 'package:flutter/foundation.dart';
import '../../domain/entities/charla.dart';
import '../../domain/repositories/charla_repository.dart';

class CharlaProvider extends ChangeNotifier {
  final CharlaRepository charlaRepository;

  List<Charla> _todas = [];
  String _areaSeleccionada = 'Todas';
  String _busqueda = '';
  String _fechaFiltro = '';
  bool _cargando = false;

  CharlaProvider({required this.charlaRepository});

  bool get cargando => _cargando;
  String get areaSeleccionada => _areaSeleccionada;
  String get busqueda => _busqueda;
  String get fechaFiltro => _fechaFiltro;
  List<Charla> get todas => _todas;

  List<Charla> get charlasFiltradas {
    return _todas.where((c) {
      final coincideArea =
          _areaSeleccionada == 'Todas' || c.area == _areaSeleccionada;
      final q = _busqueda.toLowerCase();
      final coincideTexto = q.isEmpty ||
          c.titulo.toLowerCase().contains(q) ||
          c.ponente.toLowerCase().contains(q) ||
          c.aula.toLowerCase().contains(q);
      final coincideFecha =
          _fechaFiltro.isEmpty || c.fecha.contains(_fechaFiltro);
      return coincideArea && coincideTexto && coincideFecha;
    }).toList();
  }

  Future<void> cargarCharlasIniciales() async {
    _cargando = true;
    notifyListeners();
    _todas = await charlaRepository.obtenerCharlas();
    _cargando = false;
    notifyListeners();
  }

  void seleccionarArea(String area) {
    _areaSeleccionada = area;
    notifyListeners();
  }

  void actualizarBusqueda(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  void actualizarFechaFiltro(String fecha) {
    _fechaFiltro = fecha;
    notifyListeners();
  }

  Future<void> guardarCharla(Charla charla) async {
    await charlaRepository.guardarCharla(charla);
    _todas = await charlaRepository.obtenerCharlas();
    notifyListeners();
  }

  Future<int> importarCsvAsset() async {
    final count = await charlaRepository.importarDesdeCsvAsset();
    _todas = await charlaRepository.obtenerCharlas();
    notifyListeners();
    return count;
  }

  Future<int> importarCsvExterno(String contenido) async {
    final count = await charlaRepository.importarDesdeCsvTexto(contenido);
    _todas = await charlaRepository.obtenerCharlas();
    notifyListeners();
    return count;
  }

  Future<int> sincronizarWebServiceJson() async {
    final count = await charlaRepository.sincronizarDesdeApiRemota();
    _todas = await charlaRepository.obtenerCharlas();
    notifyListeners();
    return count;
  }
}