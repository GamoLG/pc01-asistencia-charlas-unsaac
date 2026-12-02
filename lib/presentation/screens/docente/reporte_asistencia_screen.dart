import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/asistencia.dart';
import '../../providers/asistencia_provider.dart';

class ReporteAsistenciaScreen extends StatefulWidget {
  const ReporteAsistenciaScreen({super.key});

  @override
  State<ReporteAsistenciaScreen> createState() =>
      _ReporteAsistenciaScreenState();
}

class _ReporteAsistenciaScreenState extends State<ReporteAsistenciaScreen> {
  final _busquedaCtrl = TextEditingController();
  String _query = '';
  EstadoAsistencia? _filtroEstado;

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asisProv = context.watch<AsistenciaProvider>();
    final todas = asisProv.todasAsistencias;

    final listaFiltrada = todas.where((item) {
      final coincideEstado =
          _filtroEstado == null || item.estado == _filtroEstado;
      if (!coincideEstado) return false;

      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return item.estudianteCodigo.toLowerCase().contains(q) ||
          item.estudianteNombre.toLowerCase().contains(q);
    }).toList();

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
      body: todas.isEmpty
          ? const Center(
        child: Text('Aún no hay asistencias registradas.'),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _busquedaCtrl,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (valor) {
                    setState(() => _query = valor.trim());
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar por código universitario o nombre...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                      tooltip: 'Limpiar búsqueda',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _busquedaCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FiltroChip(
                        label: 'Todos (${todas.length})',
                        seleccionado: _filtroEstado == null,
                        onTap: () => setState(() => _filtroEstado = null),
                      ),
                      const SizedBox(width: 8),
                      _FiltroChip(
                        label: 'Por revisar',
                        seleccionado:
                        _filtroEstado == EstadoAsistencia.pendiente,
                        onTap: () => setState(
                              () => _filtroEstado = EstadoAsistencia.pendiente,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FiltroChip(
                        label: 'Validados',
                        seleccionado:
                        _filtroEstado == EstadoAsistencia.validado,
                        onTap: () => setState(
                              () => _filtroEstado = EstadoAsistencia.validado,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _FiltroChip(
                        label: 'Rechazados',
                        seleccionado:
                        _filtroEstado == EstadoAsistencia.rechazado,
                        onTap: () => setState(
                              () => _filtroEstado = EstadoAsistencia.rechazado,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Mostrando ${listaFiltrada.length} de ${todas.length} registros',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: listaFiltrada.isEmpty
                ? const Center(
              child: Text(
                'No se encontraron asistencias con ese filtro.',
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: listaFiltrada.length,
              itemBuilder: (context, index) {
                final item = listaFiltrada[index];
                final esPendiente =
                    item.estado == EstadoAsistencia.pendiente;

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
                          style:
                          Theme.of(context).textTheme.bodySmall,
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
                                    backgroundColor:
                                    AppTheme.emeraldSuccess,
                                    padding:
                                    const EdgeInsets.symmetric(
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
          ),
        ],
      ),
    );
  }
}

class _FiltroChip extends StatelessWidget {
  final String label;
  final bool seleccionado;
  final VoidCallback onTap;

  const _FiltroChip({
    required this.label,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: seleccionado,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.primarySlate,
      labelStyle: TextStyle(
        color: seleccionado ? Colors.white : AppTheme.primarySlate,
        fontWeight: FontWeight.w600,
        fontSize: 12.5,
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