import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/charla.dart';

class CharlaQrScreen extends StatefulWidget {
  final Charla charla;

  const CharlaQrScreen({super.key, required this.charla});

  @override
  State<CharlaQrScreen> createState() => _CharlaQrScreenState();
}

class _CharlaQrScreenState extends State<CharlaQrScreen> {
  late String _tokenDinamico;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _regenerarToken();
    // Renueva token dinámico cada 30 segundos para evitar suplantación
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(_regenerarToken);
    });
  }

  void _regenerarToken() {
    final seg = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    _tokenDinamico =
    '${AppConstants.qrPrefix}|${widget.charla.id}|TKN-$seg';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Código QR de Asistencia')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.charla.titulo,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.charla.ponente} • ${widget.charla.aula}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.primarySlate.withValues(alpha: 0.15),
                        width: 2,
                      ),
                    ),
                    child: QrImageView(
                      data: _tokenDinamico,
                      version: QrVersions.auto,
                      size: 230,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppTheme.primarySlate,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppTheme.primarySlate,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    _tokenDinamico,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _tokenDinamico));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Token QR copiado (útil para simular escaneo en pruebas).',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copiar Código QR'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}