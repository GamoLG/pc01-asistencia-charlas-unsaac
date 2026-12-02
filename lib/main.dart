import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/network/network_info.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/csv_charlas_datasource.dart';
import 'data/datasources/local_database_datasource.dart';
import 'data/datasources/remote_api_datasource.dart';
import 'data/repositories/asistencia_repository_impl.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/charla_repository_impl.dart';
import 'presentation/providers/asistencia_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/charla_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  final networkInfo = NetworkInfo();
  final localDataSource = LocalDatabaseDataSource();
  final csvDataSource = CsvCharlasDataSource();
  final remoteDataSource = RemoteApiDataSource();

  final authRepository = AuthRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
    networkInfo: networkInfo,
  );
  final charlaRepository = CharlaRepositoryImpl(
    localDataSource: localDataSource,
    csvDataSource: csvDataSource,
    remoteDataSource: remoteDataSource,
    networkInfo: networkInfo,
  );
  final asistenciaRepository = AsistenciaRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
    networkInfo: networkInfo,
  );

  // Precarga en segundo plano (sin bloquear el arranque) para uso 100% offline
  unawaited(Future.wait([
    authRepository.precargarUsuariosOffline(),
    charlaRepository.sincronizarDesdeApiRemota(),
    asistenciaRepository.sincronizarPendientesOffline(),
  ]).catchError((_) => <int>[]));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CharlaProvider(charlaRepository: charlaRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => AsistenciaProvider(
            asistenciaRepository: asistenciaRepository,
            networkInfo: networkInfo,
          ),
        ),
      ],
      child: const UnsaacCharlasApp(),
    ),
  );
}

class UnsaacCharlasApp extends StatelessWidget {
  const UnsaacCharlasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}