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

  Future<void> _redirigirSegunRol() async {
    final auth = context.read<AuthProvider>();
    final charlas = context.read<CharlaProvider>();
    final asistencias = context.read<AsistenciaProvider>();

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

  Future<void> _procesarAcceso() async {
    final auth = context.read<AuthProvider>();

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
    await _redirigirSegunRol();
  }

  Future<void> _procesarAccesoGoogle() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.iniciarSesionConGoogle(_rolSeleccionado);
    if (!ok || !mounted) return;
    await _redirigirSegunRol();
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentGold
                                          .withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'UNSAAC • ING. INFORMÁTICA',
                                      style: TextStyle(
                                        color: AppTheme.accentGold,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11.5,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Asistencia a Charlas',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 25,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppTheme.accentGold
                                      .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Image.asset(
                                'assets/images/logo_carrera.png',
                                width: 68,
                                height: 68,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Control académico offline-first con validación QR y sincronización en la nube.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13.5,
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
                        icon: Icon(Icons.school_outlined),
                      ),
                      ButtonSegment(
                        value: RolUsuario.docente,
                        label: Text('Docente'),
                        icon: Icon(Icons.co_present_outlined),
                      ),
                    ],
                    selected: {_rolSeleccionado},
                    onSelectionChanged: (set) => _cambiarRol(set.first),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _codigoCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: _rolSeleccionado == RolUsuario.estudiante
                          ? 'Código Universitario'
                          : 'Código Docente',
                      prefixIcon: const Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  if (_modoRegistro) ...[
                    const SizedBox(height: 14),
                    TextField(
                      controller: _nombreCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Apellidos y Nombres',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        auth.error!,
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontSize: 13,
                        ),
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
                        : Icon(
                      _modoRegistro
                          ? Icons.person_add_alt_1
                          : Icons.login_rounded,
                    ),
                    label: Text(
                      _modoRegistro ? 'Registrar e Ingresar' : 'Ingresar',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: auth.cargando ? null : _procesarAccesoGoogle,
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: const Text('Continuar con Google'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: auth.cargando
                        ? null
                        : () => setState(() => _modoRegistro = !_modoRegistro),
                    child: Text(
                      _modoRegistro
                          ? '¿Ya tienes cuenta? Inicia sesión aquí'
                          : '¿Primera vez? Registra tu código aquí',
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