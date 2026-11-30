import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/asistencia.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';

class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().usuarioActual;
    final asisProv = context.watch<AsistenciaProvider>();
    final historial = asisProv.asistenciasEstudiante;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial y Certificación'),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Sincronizar registros locales',
              icon: const Icon(Icons.sync_rounded),
              onPressed: () async {
                final count = await asisProv.sincronizarAhora(
                  estudianteCodigo: user.codigo,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      count > 0
                          ? '$count registro(s) sincronizados.'
                          : 'Todo está sincronizado.',
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.primarySlate,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _ResumenStat(
                  valor: '${asisProv.horasValidadas} hrs',
                  etiqueta: 'Horas Validadas',
                ),
                _ResumenStat(
                  valor: '${historial.length}',
                  etiqueta: 'Charlas Registradas',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (historial.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: Text('Aún no tienes asistencias registradas.'),
              ),
            )
          else
            ...historial.map(
                  (a) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: a.estado == EstadoAsistencia.validado
                        ? AppTheme.emeraldSuccess.withValues(alpha: 0.15)
                        : const Color(0xFFFEF3C7),
                    child: Icon(
                      a.metodo == MetodoAsistencia.qr
                          ? Icons.qr_code_rounded
                          : Icons.description_rounded,
                      color: a.estado == EstadoAsistencia.validado
                          ? AppTheme.emeraldSuccess
                          : const Color(0xFFD97706),
                    ),
                  ),
                  title: Text(
                    a.charlaTitulo,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${a.horas} hrs • Estado: ${a.estado.name.toUpperCase()} • ${a.sincronizado ? "En nube" : "Pendiente sync"}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResumenStat extends StatelessWidget {
  final String valor;
  final String etiqueta;

  const _ResumenStat({required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valor,
          style: const TextStyle(
            color: AppTheme.accentGold,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          etiqueta,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}