import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/charla_provider.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _procesado = false;
  final _manualCtrl = TextEditingController();

  @override
  void dispose() {
    _manualCtrl.dispose();
    super.dispose();
  }

  Future<void> _validarCodigo(String raw) async {
    if (_procesado) return;
    _procesado = true;

    final user = context.read<AuthProvider>().usuarioActual!;
    final catalogo = context.read<CharlaProvider>().todas;
    final asisProv = context.read<AsistenciaProvider>();

    final registrada = await asisProv.registrarPorQr(
      rawQr: raw,
      estudiante: user,
      catalogo: catalogo,
    );

    if (!mounted) return;

    if (registrada == null) {
      _procesado = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Código QR inválido o charla no encontrada.'),
          backgroundColor: AppTheme.accentCrimson,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          registrada.sincronizado
              ? 'Asistencia registrada y sincronizada: ${registrada.charlaTitulo}'
              : 'Guardada en caché Offline SQLite (se sincronizará al volver la red).',
        ),
        backgroundColor: AppTheme.emeraldSuccess,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final primeraCharlaId =
        context.read<CharlaProvider>().todas.firstOrNull?.id ?? 'CH-001';

    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR de Charla')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              child: MobileScanner(
                onDetect: (capture) {
                  final code = capture.barcodes.firstOrNull?.rawValue;
                  if (code != null) _validarCodigo(code);
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Apunta la cámara al QR proyectado por el docente o ingresa el token manualmente:',
                    style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _manualCtrl,
                          decoration: InputDecoration(
                            hintText:
                            '${AppConstants.qrPrefix}|$primeraCharlaId|...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _validarCodigo(_manualCtrl.text),
                        child: const Text('Validar'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}