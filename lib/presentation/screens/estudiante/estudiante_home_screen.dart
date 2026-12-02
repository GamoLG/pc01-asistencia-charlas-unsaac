import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/charla_provider.dart';
import '../../widgets/charla_card.dart';
import '../../widgets/offline_status_banner.dart';
import '../auth/login_screen.dart';
import '../shared/perfil_screen.dart';
import 'contingencia_upload_screen.dart';
import 'historial_screen.dart';
import 'qr_scanner_screen.dart';

class EstudianteHomeScreen extends StatelessWidget {
  const EstudianteHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().usuarioActual;
    final charlaProv = context.watch<CharlaProvider>();
    final asisProv = context.watch<AsistenciaProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Catálogo de Charlas CC'),
            Text(
              '${user?.nombre ?? ""} • Cód. ${user?.codigo ?? ""}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mi Historial y Horas',
            icon: const Icon(Icons.workspace_premium_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistorialScreen()),
              );
            },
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
        backgroundColor: AppTheme.accentCrimson,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const QrScannerScreen()),
          );
        },
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Escanear QR'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          const OfflineStatusBanner(),
          // Tarjeta resumen de horas acumuladas
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistorialScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primarySlate, Color(0xFF263B70)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Horas Académicas Validadas',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${asisProv.horasValidadas} hrs (${asisProv.totalCharlasRegistradas} charlas)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppTheme.accentGold,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: charlaProv.actualizarBusqueda,
            decoration: const InputDecoration(
              hintText: 'Buscar por título, ponente o auditorio...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.areasTematicas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final area = AppConstants.areasTematicas[index];
                final seleccionada = charlaProv.areaSeleccionada == area;
                return ChoiceChip(
                  label: Text(area),
                  selected: seleccionada,
                  onSelected: (_) => charlaProv.seleccionarArea(area),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          ...charlaProv.charlasFiltradas.map((charla) {
            final yaRegistrada = asisProv.asistenciasEstudiante
                .any((a) => a.charlaId == charla.id);

            return CharlaCard(
              charla: charla,
              trailingAction: Row(
                children: [
                  if (yaRegistrada)
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.emeraldSuccess,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Asistencia registrada',
                            style: TextStyle(
                              color: AppTheme.emeraldSuccess,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ContingenciaUploadScreen(charla: charla),
                            ),
                          );
                        },
                        icon: const Icon(Icons.attach_file_rounded, size: 17),
                        label: const Text('Subir Comprobante PDF/Foto'),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}