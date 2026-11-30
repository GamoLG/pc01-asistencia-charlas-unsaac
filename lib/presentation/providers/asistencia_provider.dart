import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/asistencia.dart';
import '../../domain/entities/charla.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/asistencia_repository.dart';

class AsistenciaProvider extends ChangeNotifier {
  final AsistenciaRepository asistenciaRepository;
  final NetworkInfo networkInfo;

  List<Asistencia> _asistenciasEstudiante = [];
  List<Asistencia> _todasAsistencias = [];
  bool _estaOnline = true;
  bool _sincronizando = false;
  StreamSubscription<bool>? _connSub;

  AsistenciaProvider({
    required this.asistenciaRepository,
    required this.networkInfo,
  }) {
    _iniciarMonitoreoRed();
  }

  List<Asistencia> get asistenciasEstudiante => _asistenciasEstudiante;
  List<Asistencia> get todasAsistencias => _todasAsistencias;
  bool get estaOnline => _estaOnline;
  bool get isSimulatedOffline => networkInfo.isSimulatedOffline;
  bool get sincronizando => _sincronizando;

  int get pendientesSyncCount =>
      _todasAsistencias.where((a) => !a.sincronizado).length +
          _asistenciasEstudiante
              .where((a) =>
          !a.sincronizado &&
              !_todasAsistencias.any((t) => t.id == a.id))
              .length;

  int get horasValidadas => _asistenciasEstudiante
      .where((a) => a.estado == EstadoAsistencia.validado)
      .fold(0, (sum, a) => sum + a.horas);

  int get totalCharlasRegistradas => _asistenciasEstudiante.length;

  Future<void> _iniciarMonitoreoRed() async {
    _estaOnline = await networkInfo.isConnected;
    notifyListeners();

    _connSub = networkInfo.onConnectivityChanged.listen((online) async {
      final reconectado = !_estaOnline && online;
      _estaOnline = online;
      notifyListeners();
      if (reconectado) {
        await sincronizarAhora();
      }
    });
  }

  Future<int> alternarModoOfflineSimulado(
      bool offline, {
        String? estudianteCodigo,
      }) async {
    networkInfo.setSimulatedOffline(offline);
    _estaOnline = await networkInfo.isConnected;
    notifyListeners();

    if (_estaOnline) {
      return sincronizarAhora(estudianteCodigo: estudianteCodigo);
    }
    return 0;
  }

  Future<void> cargarHistorialEstudiante(String codigo) async {
    _asistenciasEstudiante =
    await asistenciaRepository.obtenerPorEstudiante(codigo);
    notifyListeners();
  }

  Future<void> cargarTodasParaDocente() async {
    _todasAsistencias = await asistenciaRepository.obtenerTodas();
    notifyListeners();
  }

  /// Valida formato QR: UNSAAC_CC_ASISTENCIA|CH-001|TOKEN
  Future<Asistencia?> registrarPorQr({
    required String rawQr,
    required Usuario estudiante,
    required List<Charla> catalogo,
  }) async {
    final partes = rawQr.trim().split('|');
    if (partes.length < 2 || partes[0] != AppConstants.qrPrefix) {
      return null;
    }

    final charlaId = partes[1].trim();
    final charla = catalogo.where((c) => c.id == charlaId).firstOrNull;
    if (charla == null) return null;

    final nueva = Asistencia(
      id: 'ASIS-${charla.id}-${estudiante.codigo}',
      charlaId: charla.id,
      charlaTitulo: charla.titulo,
      horas: charla.duracionHoras,
      estudianteCodigo: estudiante.codigo,
      estudianteNombre: estudiante.nombre,
      metodo: MetodoAsistencia.qr,
      estado: EstadoAsistencia.validado,
      sincronizado: _estaOnline,
      fechaRegistro: DateTime.now(),
    );

    final guardada = await asistenciaRepository.registrarAsistencia(nueva);
    await cargarHistorialEstudiante(estudiante.codigo);
    await cargarTodasParaDocente();
    return guardada;
  }

  Future<Asistencia> registrarPorComprobante({
    required Charla charla,
    required Usuario estudiante,
    required String archivoPath,
  }) async {
    final nueva = Asistencia(
      id: 'ASIS-${charla.id}-${estudiante.codigo}',
      charlaId: charla.id,
      charlaTitulo: charla.titulo,
      horas: charla.duracionHoras,
      estudianteCodigo: estudiante.codigo,
      estudianteNombre: estudiante.nombre,
      metodo: MetodoAsistencia.comprobante,
      estado: EstadoAsistencia.pendiente,
      sincronizado: _estaOnline,
      comprobantePath: archivoPath,
      fechaRegistro: DateTime.now(),
    );

    final guardada = await asistenciaRepository.registrarAsistencia(nueva);
    await cargarHistorialEstudiante(estudiante.codigo);
    await cargarTodasParaDocente();
    return guardada;
  }

  Future<void> validarComprobanteDocente(
      String asistenciaId,
      EstadoAsistencia nuevoEstado,
      ) async {
    await asistenciaRepository.actualizarEstado(asistenciaId, nuevoEstado);
    await cargarTodasParaDocente();
  }

  Future<int> sincronizarAhora({String? estudianteCodigo}) async {
    _sincronizando = true;
    notifyListeners();

    final sincronizados =
    await asistenciaRepository.sincronizarPendientesOffline();
    if (estudianteCodigo != null) {
      await cargarHistorialEstudiante(estudianteCodigo);
    }
    await cargarTodasParaDocente();

    _sincronizando = false;
    notifyListeners();
    return sincronizados;
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }
}