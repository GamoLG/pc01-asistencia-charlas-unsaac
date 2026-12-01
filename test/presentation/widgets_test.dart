import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:pc01_asistencia_charlas/core/network/network_info.dart';
import 'package:pc01_asistencia_charlas/domain/entities/charla.dart';
import 'package:pc01_asistencia_charlas/domain/entities/usuario.dart';
import 'package:pc01_asistencia_charlas/domain/repositories/asistencia_repository.dart';
import 'package:pc01_asistencia_charlas/domain/repositories/auth_repository.dart';
import 'package:pc01_asistencia_charlas/domain/repositories/charla_repository.dart';
import 'package:pc01_asistencia_charlas/main.dart';
import 'package:pc01_asistencia_charlas/presentation/providers/asistencia_provider.dart';
import 'package:pc01_asistencia_charlas/presentation/providers/auth_provider.dart';
import 'package:pc01_asistencia_charlas/presentation/providers/charla_provider.dart';

class MockAuthRepo extends Mock implements AuthRepository {}
class MockCharlaRepo extends Mock implements CharlaRepository {}
class MockAsistenciaRepo extends Mock implements AsistenciaRepository {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  setUpAll(() {
    registerFallbackValue(RolUsuario.estudiante);
  });

  testWidgets(
      'LoginScreen renderiza formulario, cambia rol y permite iniciar sesión',
          (tester) async {
        final authRepo = MockAuthRepo();
        final charlaRepo = MockCharlaRepo();
        final asisRepo = MockAsistenciaRepo();
        final netInfo = MockNetworkInfo();

        when(() => netInfo.isConnected).thenAnswer((_) async => false);
        when(() => netInfo.isSimulatedOffline).thenReturn(true);
        when(() => netInfo.onConnectivityChanged)
            .thenAnswer((_) => const Stream<bool>.empty());
        when(() => authRepo.login(any(), any())).thenAnswer(
              (_) async => const Usuario(
            id: 'USR-191222',
            codigo: '191222',
            nombre: 'Sebastián Ninancuro',
            rol: RolUsuario.estudiante,
          ),
        );
        when(() => charlaRepo.obtenerCharlas()).thenAnswer(
              (_) async => const [
            Charla(
              id: 'CH-01',
              titulo: 'Transfer Learning en Diagnóstico Médico',
              ponente: 'Dr. Carlos Mendoza',
              area: 'Inteligencia Artificial',
              fecha: '2026-12-01',
              horaInicio: '09:00',
              duracionHoras: 2,
              aula: 'Paraninfo',
              descripcion: 'Grad-CAM aplicado a melanoma',
            ),
          ],
        );
        when(() => asisRepo.obtenerPorEstudiante(any()))
            .thenAnswer((_) async => []);
        when(() => asisRepo.obtenerTodas()).thenAnswer((_) async => []);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) => AuthProvider(authRepository: authRepo),
              ),
              ChangeNotifierProvider(
                create: (_) => CharlaProvider(charlaRepository: charlaRepo),
              ),
              ChangeNotifierProvider(
                create: (_) => AsistenciaProvider(
                  asistenciaRepository: asisRepo,
                  networkInfo: netInfo,
                ),
              ),
            ],
            child: const UnsaacCharlasApp(),
          ),
        );

        await tester.pump(const Duration(milliseconds: 300));

        expect(find.byType(EditableText), findsWidgets);
        expect(find.textContaining('Estudiante'), findsWidgets);
        expect(find.textContaining('Docente'), findsWidgets);

        // Cambiar rol a Docente y volver a Estudiante
        await tester.tap(find.textContaining('Docente').first);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.textContaining('Estudiante').first);
        await tester.pump(const Duration(milliseconds: 200));

        // Ingresar código y enviar formulario
        await tester.enterText(find.byType(EditableText).first, '191222');
        final btnIngresar = find.textContaining('Ingresar');
        if (btnIngresar.evaluate().isNotEmpty) {
          await tester.tap(btnIngresar.first);
        } else {
          await tester.tap(find.bySubtype<ButtonStyleButton>().last);
        }

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.textContaining('Transfer Learning'), findsWidgets);
      });
}