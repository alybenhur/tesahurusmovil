// lib/main.dart - Configuración completa con rutas de password reset

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // ✅ NUEVO: Agregar flutter_bloc
import 'features/admin/presentation/providers/game_sponsor_provider.dart';
import 'features/admin/presentation/providers/sponsor_provider.dart'; // Admin SponsorProvider
import 'features/sponsor/presentation/providers/sponsor_provider.dart' as sponsor_dashboard; // ← AGREGAR ESTA LÍNEA
import 'features/game/presentation/providers/game_provider.dart';
import 'features/auth/presentation/providers/user_provider.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/game/presentation/providers/qr_validation_provider.dart';
import 'features/game/presentation/pages/home_page.dart';
import 'core/constants/app_constants.dart';
import 'features/player/presentation/providers/player_stats_provider.dart';
// ✅ NUEVOS: Imports para password reset
import 'features/auth/presentation/cubits/password_reset_cubit.dart';
import 'features/auth/presentation/pages/forgot_password_page.dart';
import 'features/auth/presentation/pages/verify_reset_code_page.dart';
import 'features/auth/presentation/pages/new_password_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>(
          create: (_) => UserProvider(),
        ),

        ChangeNotifierProvider(create: (_) => GameSponsorProvider()),

        // Admin SponsorProvider (existente)
        ChangeNotifierProxyProvider<UserProvider, SponsorProvider>(
          create: (_) => SponsorProvider(),
          update: (_, userProvider, sponsorProvider) {
            sponsorProvider!.initialize(userProvider);
            return sponsorProvider;
          },
        ),

        // ← AGREGAR ESTE PROVIDER PARA SPONSOR DASHBOARD
        ChangeNotifierProvider<sponsor_dashboard.SponsorProvider>(
          create: (_) => sponsor_dashboard.SponsorProvider(),
        ),

        ChangeNotifierProxyProvider<UserProvider, GamesProvider>(
          create: (context) => GamesProvider(
              Provider.of<UserProvider>(context, listen: false)
          ),
          update: (context, userProvider, previous) =>
              GamesProvider(userProvider),
        ),

        ChangeNotifierProxyProvider<UserProvider, GameProvider>(
          create: (context) => GameProvider(
              Provider.of<UserProvider>(context, listen: false)
          ),
          update: (context, userProvider, previous) =>
              GameProvider(userProvider),
        ),

        ChangeNotifierProxyProvider<UserProvider, ActiveGamesProvider>(
          create: (context) => ActiveGamesProvider(
              Provider.of<UserProvider>(context, listen: false)
          ),
          update: (context, userProvider, previous) =>
              ActiveGamesProvider(userProvider),
        ),

        ChangeNotifierProxyProvider<UserProvider, QrValidationProvider>(
          create: (context) => QrValidationProvider(
              Provider.of<UserProvider>(context, listen: false)
          ),
          update: (context, userProvider, previous) =>
              QrValidationProvider(userProvider),
        ),

        ChangeNotifierProxyProvider<UserProvider, PlayerStatsProvider>(
          create: (context) => PlayerStatsProvider(
              Provider.of<UserProvider>(context, listen: false)
          ),
          update: (context, userProvider, previous) =>
              PlayerStatsProvider(userProvider),
        ),

        // ✅ NUEVO: Agregar PasswordResetCubit
        BlocProvider<PasswordResetCubit>(
          create: (_) => PasswordResetCubit(),
        ),
      ],
      child: MaterialApp(
        title: 'Treasure Hunt Game',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          primaryColor: AppConstants.primaryColor,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        home: const AppInitializer(),
        debugShowCheckedModeBanner: false,

        // ✅ NUEVO: Configurar rutas nombradas
        routes: {
          '/login': (context) => const LoginPage(),
          '/forgot-password': (context) => BlocProvider.value(
            value: context.read<PasswordResetCubit>(),
            child: const ForgotPasswordPage(),
          ),
          '/verify-reset-code': (context) {
            final String email = ModalRoute.of(context)!.settings.arguments as String;
            return BlocProvider.value(
              value: context.read<PasswordResetCubit>(),
              child: VerifyResetCodePage(email: email),
            );
          },
          '/new-password': (context) {
            final Map<String, String> args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
            return BlocProvider.value(
              value: context.read<PasswordResetCubit>(),
              child: NewPasswordPage(
                email: args['email']!,
                token: args['token']!,
              ),
            );
          },
        },

        // ✅ NUEVO: Manejar rutas no encontradas
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => const LoginPage(),
          );
        },
      ),
    );
  }
}

// ... resto del código igual (AppInitializer, etc.)
class AppInitializer extends StatefulWidget {
  const AppInitializer({Key? key}) : super(key: key);

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    try {
      final userProvider = context.read<UserProvider>();
      await userProvider.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('Error initializing app: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: AppConstants.primaryColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.abc_sharp,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              const Text(
                'Treasure Hunt',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Montería',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 40),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                'Iniciando aplicación...',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_hasError) {
      return Scaffold(
        backgroundColor: Colors.red[50],
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[600],
                ),
                const SizedBox(height: 16),
                Text(
                  'Error al inicializar',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? 'Error desconocido',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red[600],
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isInitialized = false;
                      _hasError = false;
                      _errorMessage = null;
                    });
                    _initializeApp();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isInitialized = true;
                      _hasError = false;
                    });
                  },
                  child: const Text('Continuar de todos modos'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        if (!userProvider.isLoggedIn) {
          return const LoginPage();
        }
        // ✅ RESTAURADO: Mantener la navegación por roles en HomePage
        return const HomePage();
      },
    );
  }
}