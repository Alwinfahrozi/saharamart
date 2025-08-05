import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/constants/app_themes.dart';
import 'core/services/auth_service.dart';
import 'core/services/database_service.dart';
import 'core/services/storage_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
// Only import BLoCs that are actually working
// import 'features/catalog/presentation/bloc/catalog_bloc.dart';
// import 'features/home/presentation/bloc/home_bloc.dart';
// import 'features/orders/presentation/bloc/orders_bloc.dart';
import 'app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    print('🔵 Initializing Firebase...');
    await Firebase.initializeApp();
    print('🟢 Firebase initialized successfully');

    print('🔵 Initializing Hive...');
    await Hive.initFlutter();
    print('🟢 Hive initialized successfully');

    print('🔵 Initializing services...');

    // Initialize StorageService first
    final storageService = StorageService();
    await storageService.init();
    print('🟢 StorageService initialized');

    // Initialize other services
    final authService = AuthService();
    final databaseService = DatabaseService();
    print('🟢 All services initialized');

    print('🔵 Starting SaharamartApp...');
    runApp(SaharamartApp(
      authService: authService,
      databaseService: databaseService,
      storageService: storageService,
    ));
  } catch (e, stackTrace) {
    print('🔴 Error during initialization: $e');
    print('🔴 Stack trace: $stackTrace');

    // Show error app
    runApp(MaterialApp(
      title: 'Saharamart Delivery - Error',
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'Initialization Error',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Error: $e',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Restart app
                  main();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

class SaharamartApp extends StatelessWidget {
  final AuthService authService;
  final DatabaseService databaseService;
  final StorageService storageService;

  const SaharamartApp({
    Key? key,
    required this.authService,
    required this.databaseService,
    required this.storageService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    print('🔵 Building SaharamartApp widget tree...');

    // Simplified version - only essential providers
    return MultiProvider(
      providers: [
        Provider.value(value: authService),
        Provider.value(value: databaseService),
        Provider.value(value: storageService),
      ],
      child: MultiBlocProvider(
        providers: [
          // Only AuthBloc for now - others are using pure UI
          BlocProvider(
            create: (context) {
              print('🟡 Creating AuthBloc...');
              return AuthBloc(authService);
            },
          ),
          // All other BLoCs temporarily disabled - using pure UI pages instead
          // CartBloc removed - using pure UI cart
          // CatalogBloc removed - using pure UI catalog
          // HomeBloc removed - using pure UI home
          // OrdersBloc removed - using pure UI orders
          // ProfileBloc removed - using pure UI profile
        ],
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            print('🟡 AuthBloc state changed: ${state.runtimeType}');
            if (state is AuthAuthenticated) {
              print('🟢 User authenticated: ${state.user.name}');
            } else if (state is AuthUnauthenticated) {
              print('🟡 User unauthenticated');
            } else if (state is AuthError) {
              print('🔴 Auth error: ${state.message}');
            }
          },
          child: MaterialApp.router(
            title: 'Saharamart Delivery',
            theme: AppThemes.lightTheme,
            routerConfig: AppRouter.router,
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              print('🟡 Building MaterialApp with router...');
              return child ?? Container();
            },
          ),
        ),
      ),
    );
  }
}