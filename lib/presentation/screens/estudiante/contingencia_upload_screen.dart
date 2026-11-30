import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/charla.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';

class ContingenciaUploadScreen extends StatefulWidget {
  final Charla charla;

  const ContingenciaUploadScreen({super.key, required this.charla});

  @override
  State<ContingenciaUploadScreen> createState() =>
      _ContingenciaUploadScreenState();
}

class _ContingenciaUploadScreenState extends State<ContingenciaUploadScreen> {
  String? _archivoPath;
  String? _archivoNombre;

  Future<void> _seleccionarArchivo() async {
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (res.isNotEmpty && res.single.path != null) {
      setState(() {
        _archivoPath = res.single.path;
        _archivoNombre = res.single.name;
      });
    }
  }

  Future<void> _enviarComprobante() async {
    if (_archivoPath == null) return;
    final user = context.read<AuthProvider>().usuarioActual!;
    final guardada = await context
        .read<AsistenciaProvider>()
        .registrarPorComprobante(
      charla: widget.charla,
      estudiante: user,
      archivoPath: _archivoPath!,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          guardada.sincronizado
              ? 'Comprobante enviado para validación docente.'
              : 'Comprobante guardado en SQLite Offline para envío posterior.',
        ),
        backgroundColor: AppTheme.emeraldSuccess,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Asistencia por Contingencia')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.charla.titulo,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Si tuviste inconvenientes con el escaneo QR, adjunta una fotografía del evento o tu resumen en formato PDF para revisión del docente.',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: _seleccionarArchivo,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: Text(
                    _archivoNombre ?? 'Seleccionar PDF o Imagen (JPG/PNG)',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _archivoPath == null ? null : _enviarComprobante,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Registrar Asistencia con Comprobante'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}