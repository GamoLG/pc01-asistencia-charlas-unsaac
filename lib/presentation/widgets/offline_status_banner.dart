import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../providers/asistencia_provider.dart';
import '../providers/auth_provider.dart';

class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final asisProv = context.watch<AsistenciaProvider>();
    final user = context.read<AuthProvider>().usuarioActual;
    final online = asisProv.estaOnline;
    final pendientes = asisProv.pendientesSyncCount;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: online
            ? AppTheme.emeraldSuccess.withValues(alpha: 0.1)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: online
              ? AppTheme.emeraldSuccess.withValues(alpha: 0.35)
              : const Color(0xFFF59E0B),
        ),
      ),
      child: Row(
        children: [
          Icon(
            online ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            color: online ? AppTheme.emeraldSuccess : const Color(0xFFB45309),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  online
                      ? 'Conectado • Sincronización activa'
                      : 'Modo Offline (Paraninfo sin señal)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: online
                        ? AppTheme.emeraldSuccess
                        : const Color(0xFF92400E),
                  ),
                ),
                Text(
                  pendientes > 0
                      ? '$pendientes registro(s) en cola SQLite esperando red'
                      : 'Caché SQLite al día',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: online
                        ? AppTheme.textMuted
                        : const Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          // Interruptor rápido para probar modo Offline/Online en la sustentación
          Tooltip(
            message: 'Simular pérdida/recuperación de red',
            child: Switch.adaptive(
              value: !asisProv.isSimulatedOffline,
              activeTrackColor: AppTheme.emeraldSuccess,
              onChanged: (conectado) async {
                final syncCount = await asisProv.alternarModoOfflineSimulado(
                  !conectado,
                  estudianteCodigo: user?.codigo,
                );
                if (context.mounted && syncCount > 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Red recuperada: $syncCount asistencia(s) sincronizadas automáticamente.',
                      ),
                      backgroundColor: AppTheme.emeraldSuccess,
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}