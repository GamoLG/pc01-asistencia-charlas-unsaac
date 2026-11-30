import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/charla.dart';
import '../../providers/charla_provider.dart';

class CharlaFormScreen extends StatefulWidget {
  final Charla? charlaEditar;

  const CharlaFormScreen({super.key, this.charlaEditar});

  @override
  State<CharlaFormScreen> createState() => _CharlaFormScreenState();
}

class _CharlaFormScreenState extends State<CharlaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloCtrl;
  late final TextEditingController _ponenteCtrl;
  late final TextEditingController _fechaCtrl;
  late final TextEditingController _horaCtrl;
  late final TextEditingController _horasDuracionCtrl;
  late final TextEditingController _aulaCtrl;
  late final TextEditingController _descCtrl;
  late String _area;

  @override
  void initState() {
    super.initState();
    final c = widget.charlaEditar;
    _tituloCtrl = TextEditingController(text: c?.titulo ?? '');
    _ponenteCtrl = TextEditingController(text: c?.ponente ?? '');
    _fechaCtrl = TextEditingController(text: c?.fecha ?? '2026-12-07');
    _horaCtrl = TextEditingController(text: c?.horaInicio ?? '10:00');
    _horasDuracionCtrl =
        TextEditingController(text: (c?.duracionHoras ?? 2).toString());
    _aulaCtrl =
        TextEditingController(text: c?.aula ?? 'Auditorio FIEEIM - Perayoc');
    _descCtrl = TextEditingController(text: c?.descripcion ?? '');
    _area = c?.area ?? 'Inteligencia Artificial';
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _ponenteCtrl.dispose();
    _fechaCtrl.dispose();
    _horaCtrl.dispose();
    _horasDuracionCtrl.dispose();
    _aulaCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final nueva = Charla(
      id: widget.charlaEditar?.id ??
          'CH-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      titulo: _tituloCtrl.text.trim(),
      ponente: _ponenteCtrl.text.trim(),
      area: _area,
      fecha: _fechaCtrl.text.trim(),
      horaInicio: _horaCtrl.text.trim(),
      duracionHoras: int.tryParse(_horasDuracionCtrl.text.trim()) ?? 2,
      aula: _aulaCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
    );

    await context.read<CharlaProvider>().guardarCharla(nueva);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final areasValidas =
    AppConstants.areasTematicas.where((a) => a != 'Todas').toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.charlaEditar == null ? 'Nueva Conferencia' : 'Editar Charla',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(labelText: 'Título de la Charla'),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'Ingresa el título' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ponenteCtrl,
              decoration: const InputDecoration(labelText: 'Ponente'),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'Ingresa el ponente' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: areasValidas.contains(_area)
                  ? _area
                  : areasValidas.first,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Área Temática'),
              items: areasValidas
                  .map(
                    (a) => DropdownMenuItem(
                  value: a,
                  child: Text(a, overflow: TextOverflow.ellipsis),
                ),
              )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _area = val);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _fechaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Fecha (YYYY-MM-DD)',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _horaCtrl,
                    decoration: const InputDecoration(labelText: 'Hora Inicio'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _horasDuracionCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Horas Crédito'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _aulaCtrl,
                    decoration: const InputDecoration(labelText: 'Auditorio / Aula'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Resumen / Descripción'),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Guardar Conferencia'),
            ),
          ],
        ),
      ),
    );
  }
}