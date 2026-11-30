import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/asistencia.dart';
import '../../providers/asistencia_provider.dart';

class ReporteAsistenciaScreen extends StatelessWidget {
  const ReporteAsistenciaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final asisProv = context.watch<AsistenciaProvider>();
    final lista = asisProv.todasAsistencias;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reporte y Validación'),
        actions: [
          IconButton(
            tooltip: 'Sincronizar pendientes',
            icon: const Icon(Icons.sync_rounded),
            onPressed: () => asisProv.sincronizarAhora(),
          ),
        ],
      ),
      body: lista.isEmpty
          ? const Center(
        child: Text('Aún no hay asistencias registradas.'),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lista.length,
        itemBuilder: (context, index) {
          final item = lista[index];
          final esPendiente = item.estado == EstadoAsistencia.pendiente;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.estudianteNombre} (${item.estudianteCodigo})',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      _EstadoBadge(estado: item.estado),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.charlaTitulo,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Método: ${item.metodo == MetodoAsistencia.qr ? "Escaneo QR" : "Comprobante Adjunto"} • ${item.sincronizado ? "Sincronizado" : "Local Offline"}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  if (item.comprobantePath != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Archivo: ${item.comprobantePath!.split(RegExp(r'[/\\]')).last}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primarySlate,
                      ),
                    ),
                  ],
                  if (esPendiente) ...[
                    const Divider(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => asisProv
                                .validarComprobanteDocente(
                              item.id,
                              EstadoAsistencia.rechazado,
                            ),
                            child: const Text('Rechazar'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.emeraldSuccess,
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                            ),
                            onPressed: () => asisProv
                                .validarComprobanteDocente(
                              item.id,
                              EstadoAsistencia.validado,
                            ),
                            child: const Text('Aprobar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  final EstadoAsistencia estado;

  const _EstadoBadge({required this.estado});

  @override
  Widget build(BuildContext context) {
    Color color;
    String texto;
    switch (estado) {
      case EstadoAsistencia.validado:
        color = AppTheme.emeraldSuccess;
        texto = 'VALIDADO';
        break;
      case EstadoAsistencia.rechazado:
        color = AppTheme.accentCrimson;
        texto = 'RECHAZADO';
        break;
      case EstadoAsistencia.pendiente:
        color = const Color(0xFFD97706);
        texto = 'POR REVISAR';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 10.5,
        ),
      ),
    );
  }
}