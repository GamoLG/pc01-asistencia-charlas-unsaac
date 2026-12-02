import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/usuario.dart';
import '../../providers/asistencia_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/charla_provider.dart';
import '../auth/login_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final asisProv = context.watch<AsistenciaProvider>();
    final charlaProv = context.watch<CharlaProvider>();
    final user = authProv.usuarioActual;
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No hay sesión activa.')),
      );
    }

    final esDocente = user.rol == RolUsuario.docente;
    final iniciales = user.nombre
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isNotEmpty ? p[0].toUpperCase() : '')
        .join();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Cabecera de Perfil
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primarySlate, Color(0xFF233567)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.accentGold,
                  backgroundImage: firebaseUser?.photoURL != null
                      ? NetworkImage(firebaseUser!.photoURL!)
                      : null,
                  child: firebaseUser?.photoURL == null
                      ? Text(
                    iniciales.isEmpty ? 'U' : iniciales,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primarySlate,
                    ),
                  )
                      : null,
                ),
                const SizedBox(height: 14),
                Text(
                  user.nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    esDocente ? 'DOCENTE / PONENTE' : 'ESTUDIANTE',
                    style: const TextStyle(
                      color: AppTheme.accentGold,
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Tarjeta de Datos Institucionales
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Información Institucional',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppTheme.primarySlate,
                    ),
                  ),
                  const Divider(height: 20),
                  _DatoFila(
                    icono: Icons.badge_outlined,
                    etiqueta: esDocente
                        ? 'Código Docente'
                        : 'Código Universitario',
                    valor: user.codigo,
                  ),
                  const SizedBox(height: 12),
                  const _DatoFila(
                    icono: Icons.account_balance_outlined,
                    etiqueta: 'Escuela Profesional',
                    valor: 'Ingeniería Informática y de Sistemas — UNSAAC',
                  ),
                  const SizedBox(height: 12),
                  _DatoFila(
                    icono: Icons.verified_user_outlined,
                    etiqueta: 'Método de Acceso',
                    valor: firebaseUser?.email != null
                        ? 'Google Sign-In (${firebaseUser!.email})'
                        : 'Credencial Institucional Local / Supabase',
                  ),
                  const SizedBox(height: 12),
                  _DatoFila(
                    icono: asisProv.estaOnline
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                    etiqueta: 'Estado de Sincronización',
                    valor: asisProv.estaOnline
                        ? 'Conectado en línea'
                        : 'Modo Offline-First activo',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Resumen de Actividad según Rol
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    esDocente ? 'Resumen de Gestión' : 'Resumen Académico',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppTheme.primarySlate,
                    ),
                  ),
                  const Divider(height: 20),
                  if (esDocente) ...[
                    _DatoFila(
                      icono: Icons.event_available_rounded,
                      etiqueta: 'Charlas Programadas',
                      valor: '${charlaProv.todas.length} conferencias',
                    ),
                    const SizedBox(height: 12),
                    _DatoFila(
                      icono: Icons.fact_check_rounded,
                      etiqueta: 'Total Asistencias Registradas',
                      valor: '${asisProv.todasAsistencias.length} registros',
                    ),
                  ] else ...[
                    _DatoFila(
                      icono: Icons.workspace_premium_rounded,
                      etiqueta: 'Horas Académicas Validadas',
                      valor: '${asisProv.horasValidadas} horas',
                    ),
                    const SizedBox(height: 12),
                    _DatoFila(
                      icono: Icons.history_edu_rounded,
                      etiqueta: 'Charlas Asistidas',
                      valor: '${asisProv.totalCharlasRegistradas} conferencias',
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentCrimson,
              side: const BorderSide(color: AppTheme.accentCrimson),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () async {
              await authProv.cerrarSesion();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
              );
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }
}

class _DatoFila extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;

  const _DatoFila({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 20, color: AppTheme.primarySlate),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}