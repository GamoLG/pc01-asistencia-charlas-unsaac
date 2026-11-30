import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkInfo {
  final Connectivity _connectivity;
  bool _simulatedOffline = false;

  NetworkInfo({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  bool get isSimulatedOffline => _simulatedOffline;

  void setSimulatedOffline(bool value) {
    _simulatedOffline = value;
  }

  Future<bool> get isConnected async {
    if (_simulatedOffline) return false;
    final results = await _connectivity.checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((results) {
      if (_simulatedOffline) return false;
      return results.any((r) => r != ConnectivityResult.none);
    });
  }
}