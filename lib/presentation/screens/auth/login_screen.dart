import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/usuario.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/charla_provider.dart';
import '../docente/docente_home_screen.dart';
import '../estudiante/estudiante_home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  RolUsuario _rolSeleccionado = RolUsuario.estudiante;
  bool _modoRegistro = false;
  final _codigoCtrl = TextEditingController(text: '224871');
  final _nombreCtrl = TextEditingController();

  @override
  void dispose() {
    _codigoCtrl.dispose();
    _nombreCtrl.dispose();
    super.dispose();
  }

  void _cambiarRol(RolUsuario rol) {
    setState(() {
      _rolSeleccionado = rol;
      if (!_modoRegistro) {
        _codigoCtrl.text = rol == RolUsuario.estudiante ? '224871' : 'DOC001';
      }
    });
  }

  Future<void> _procesarAcceso() async {
    final auth = context.read<AuthProvider>();
    final charlas = context.read<CharlaProvider>();
    final asistencias = context.read<AsistenciaProvider>();

    bool ok;
    if (_modoRegistro) {
      ok = await auth.registrarYEntrar(
        codigo: _codigoCtrl.text,
        nombre: _nombreCtrl.text,
        rol: _rolSeleccionado,
      );
    } else {
      ok = await auth.iniciarSesion(_codigoCtrl.text, _rolSeleccionado);
    }

    if (!ok || !mounted) return;

    await charlas.cargarCharlasIniciales();
    final user = auth.usuarioActual!;

    if (user.rol == RolUsuario.docente) {
      await asistencias.cargarTodasParaDocente();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DocenteHomeScreen()),
      );
    } else {
      await asistencias.cargarHistorialEstudiante(user.codigo);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EstudianteHomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primarySlate, Color(0xFF233567)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentGold.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'UNSAAC • ING. INFORMÁTICA Y DE SISTEMAS',
                            style: TextStyle(
                              color: AppTheme.accentGold,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Control de Asistencia\na Charlas Magistrales',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Registro QR inteligente, catálogo CSV y soporte Offline-First.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SegmentedButton<RolUsuario>(
                    segments: const [
                      ButtonSegment(
                        value: RolUsuario.estudiante,
                        label: Text('Estudiante'),
                        icon: Icon(Icons.school_rounded),
                      ),
                      ButtonSegment(
                        value: RolUsuario.docente,
                        label: Text('Docente / Ponente'),
                        icon: Icon(Icons.co_present_rounded),
                      ),
                    ],
                    selected: {_rolSeleccionado},
                    onSelectionChanged: (set) => _cambiarRol(set.first),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _modoRegistro
                                ? 'Crear Cuenta Institucional'
                                : 'Iniciar Sesión',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _codigoCtrl,
                            decoration: InputDecoration(
                              labelText: _rolSeleccionado == RolUsuario.estudiante
                                  ? 'Código Universitario'
                                  : 'Código Docente / Ponente',
                              prefixIcon: const Icon(Icons.badge_outlined),
                              hintText: _rolSeleccionado == RolUsuario.estudiante
                                  ? 'Ej. 224871'
                                  : 'Ej. DOC001',
                            ),
                          ),
                          if (_modoRegistro) ...[
                            const SizedBox(height: 14),
                            TextField(
                              controller: _nombreCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Apellidos y Nombres',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                                hintText: 'Ej. Luicho Quispe, Jhoel Alex',
                              ),
                            ),
                          ],
                          if (auth.error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              auth.error!,
                              style: const TextStyle(
                                color: AppTheme.accentCrimson,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: auth.cargando ? null : _procesarAcceso,
                            icon: auth.cargando
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.login_rounded),
                            label: Text(
                              _modoRegistro
                                  ? 'Registrarme e Ingresar'
                                  : 'Ingresar al Sistema',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _modoRegistro = !_modoRegistro;
                              });
                            },
                            child: Text(
                              _modoRegistro
                                  ? '¿Ya tienes código registrado? Inicia sesión'
                                  : '¿Primera vez? Registra tu código aquí',
                            ),
                          ),
                        ],
                      ),
                    ),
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