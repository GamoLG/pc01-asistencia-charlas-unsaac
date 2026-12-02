import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/charla.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/charla_provider.dart';
import '../../widgets/charla_card.dart';
import '../../widgets/offline_status_banner.dart';
import '../auth/login_screen.dart';
import '../shared/perfil_screen.dart';
import 'charla_form_screen.dart';
import 'charla_qr_screen.dart';
import 'reporte_asistencia_screen.dart';

class DocenteHomeScreen extends StatelessWidget {
  const DocenteHomeScreen({super.key});

  Future<void> _importarArchivoCsv(BuildContext context) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result.isEmpty || result.single.path == null || !context.mounted) {
      return;
    }

    final contenido = await File(result.single.path!).readAsString();
    if (!context.mounted) return;
    final importadas =
    await context.read<CharlaProvider>().importarCsvExterno(contenido);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Se importaron $importadas charla(s) desde el CSV.'),
        backgroundColor: AppTheme.emeraldSuccess,
      ),
    );
  }

  Future<void> _sincronizarRestJson(BuildContext context) async {
    final agregadas =
    await context.read<CharlaProvider>().sincronizarWebServiceJson();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          agregadas > 0
              ? 'Sincronizadas $agregadas charla(s) desde servicio REST JSON.'
              : 'Sin conexión o catálogo remoto ya actualizado.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().usuarioActual;
    final charlaProv = context.watch<CharlaProvider>();
    final asisProv = context.watch<AsistenciaProvider>();
    final pendientesValidar = asisProv.todasAsistencias
        .where((a) => a.estado.name == 'pendiente')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Panel Docente / Ponente'),
            Text(
              user?.nombre ?? '',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sincronizar catálogo REST JSON',
            icon: const Icon(Icons.cloud_download_outlined),
            onPressed: () => _sincronizarRestJson(context),
          ),
          IconButton(
            tooltip: 'Importar CSV masivo',
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => _importarArchivoCsv(context),
          ),
          IconButton(
            tooltip: 'Mi Perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PerfilScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              context.read<AuthProvider>().cerrarSesion();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primarySlate,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CharlaFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva Charla'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          const OfflineStatusBanner(),
          Row(
            children: [
              Expanded(
                child: _KpiTile(
                  titulo: 'Charlas Activas',
                  valor: '${charlaProv.todas.length}',
                  icono: Icons.event_available_rounded,
                  color: AppTheme.primarySlate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReporteAsistenciaScreen(),
                      ),
                    );
                  },
                  child: _KpiTile(
                    titulo: 'Asistencias ($pendientesValidar por revisar)',
                    valor: '${asisProv.todasAsistencias.length}',
                    icono: Icons.fact_check_rounded,
                    color: AppTheme.accentCrimson,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Conferencias Programadas',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReporteAsistenciaScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.analytics_outlined, size: 18),
                label: const Text('Reportes'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...charlaProv.todas.map(
                (Charla c) => CharlaCard(
              charla: c,
              trailingAction: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CharlaFormScreen(charlaEditar: c),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.accentCrimson,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CharlaQrScreen(charla: c),
                          ),
                        );
                      },
                      icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                      label: const Text('Proyectar QR'),
                    ),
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

class _KpiTile extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;

  const _KpiTile({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueGrey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color, size: 22),
          const SizedBox(height: 8),
          Text(
            valor,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            titulo,
            style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}