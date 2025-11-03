import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/core/config/app_config.dart';
import 'package:simple_quiz_app/core/config/environment_loader.dart';
import 'package:simple_quiz_app/core/theme/app_theme.dart';
import 'package:simple_quiz_app/data/local/database_helper.dart';
import 'package:simple_quiz_app/data/network/network_api_services.dart';
import 'package:simple_quiz_app/data/services/supabase_service.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/routes/app_router.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/view_models/onboarding/onboarding_viewmodel.dart';
import 'package:simple_quiz_app/view_models/profile/profile_viewmodel.dart';
import 'package:simple_quiz_app/view_models/settings/settings_viewmodel.dart';
import 'package:simple_quiz_app/view_models/quiz_list_viewmodel.dart';
import 'package:simple_quiz_app/view_models/theme_viewmodel.dart';
import 'package:simple_quiz_app/test_database_init.dart';
import 'package:simple_quiz_app/data/services/quiz_seed_service.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/repository/hybrid_quiz_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize database only on non-web platforms
    if (!kIsWeb) {
      // Initialize database helper early to set up database factory
      DatabaseHelper();
      
      // Test database initialization in debug mode (desktop/mobile only)
      if (kDebugMode) {
        try {
          await DatabaseInitTest.testDatabaseInitialization();
        } catch (e) {
          print('⚠️ Database initialization test failed: $e');
        }
      }
    }
    
    // Load environment variables with secure fallback strategies
    // Use default environment first, then load the actual environment
    try {
      await EnvironmentLoader.loadEnvironment(
        environment: 'development', // Default environment for loading
        allowLocalOverrides: true,
      );
      print('✅ Environment loaded successfully');
    } catch (e) {
      print('⚠️ Environment loading warning: $e');
      // Try to load just the .env file directly
      try {
        await EnvironmentLoader.loadEnvironment(
          environment: null, // Don't specify environment, just load .env
          allowLocalOverrides: false,
        );
        print('✅ Fallback environment loading successful');
      } catch (e2) {
        print('❌ Fallback environment loading failed: $e2');
      }
    }
    
    // Try to validate configuration, but don't fail if environment is not set
  try {
      // Only validate config if Supabase is enabled
      if (AppConfig.enableSupabase) {
        AppConfig.validateConfig();
      } else {
        print('⚠️ Supabase is disabled - running in offline mode only');
      }
      
      // Log configuration summary (without sensitive data)
      if (AppConfig.debugMode) {
        print('✅ Configuration loaded successfully');
        print('📋 Config Summary: ${AppConfig.configSummary}');
        
        // Validate environment security in debug mode
        try {
          final securityCheck = await EnvironmentLoader.validateEnvironmentSecurity();
          if (!securityCheck['isSecure']) {
            print('⚠️ Environment Security Issues: ${securityCheck['issues']}');
            print('⚠️ Environment Security Warnings: ${securityCheck['warnings']}');
          }
        } catch (e) {
          print('⚠️ Security check warning: $e');
        }
      }
    } catch (e) {
      print('⚠️ Configuration warning: $e');
      print('⚠️ Running with limited functionality - Supabase features will be disabled');
    }
    
    // Initialize Supabase if enabled
    if (AppConfig.enableSupabase) {
      try {
        await SupabaseService.initialize();
        print('✅ Supabase initialized successfully');
      } catch (e) {
        print('⚠️ Supabase initialization failed: $e');
        print('⚠️ Supabase features will be disabled');
      }
    } else {
      print('⚠️ Supabase is disabled - running in offline mode only');
    }
    
    // Initialize seed quizzes only when Supabase is disabled (offline-only mode)
    if (!AppConfig.enableSupabase) {
      try {
        final quizRepository = QuizRepositoryImpl();
        final seedService = QuizSeedService(quizRepository);
        await seedService.initializeSeedData();
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Seed data initialization failed: $e');
        }
      }
    }
    
    runApp(const SimpleQuizApp());
  } catch (e) {
    // Handle configuration errors gracefully
    print('❌ Configuration Error: $e');
    
    // In production, you might want to show a user-friendly error screen
    // For now, we'll still run the app but with limited functionality
    if (AppConfig.isProduction) {
      print('🚨 Running in production with configuration errors - some features may be disabled');
    }
    
    runApp(const SimpleQuizApp());
  }
}

/// Main application widget
class SimpleQuizApp extends StatelessWidget {
  const SimpleQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Database helper
        Provider<DatabaseHelper>(
          create: (_) => DatabaseHelper(),
        ),
        // Network services
        Provider<NetworkApiServices>(
          create: (_) => NetworkApiServices(),
        ),
        // Supabase service
        Provider<SupabaseService>(
          create: (_) => SupabaseService.instance,
        ),
        // Auth service - now a ChangeNotifier to listen to auth state changes
        ChangeNotifierProvider<AuthService>(
          create: (_) => AuthService(),
        ),
        // Logout ViewModel
        ChangeNotifierProvider<LogoutViewModel>(
          create: (_) => LogoutViewModel(),
        ),
        // Onboarding ViewModel
        ChangeNotifierProvider<OnboardingViewModel>(
          create: (_) => OnboardingViewModel(),
        ),
        // Profile ViewModel
        ChangeNotifierProvider<ProfileViewModel>(
          create: (_) => ProfileViewModel(),
        ),
        // Settings ViewModel
        ChangeNotifierProvider<SettingsViewModel>(
          create: (_) => SettingsViewModel()..initializeSettings(),
        ),
        // Quiz List ViewModel
        ChangeNotifierProvider<QuizListViewModel>(
          create: (_) => QuizListViewModel(
            quizRepository: HybridQuizRepository(),
          ),
        ),
        // Theme ViewModel
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel()..initialize(),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeViewModel, _) {
          return MaterialApp(
            title: 'QuizzApp - Master Your Knowledge',
            debugShowCheckedModeBanner: false,
            
            // Material Design 3 Theme
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeViewModel.themeMode, // User preference
            
            // Locale configuration - English only
            locale: const Locale('en', 'US'),
            supportedLocales: const [
              Locale('en', 'US'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            
            // Routing
            initialRoute: AppRouter.splash,
            onGenerateRoute: AppRouter.generateRoute,
            
            // System UI
            builder: (context, child) {
              // Set system UI overlay style
              SystemChrome.setSystemUIOverlayStyle(
                Theme.of(context).brightness == Brightness.light
                    ? AppTheme.lightSystemUiOverlay
                    : AppTheme.darkSystemUiOverlay,
              );
              return child ?? const SizedBox();
            },
          );
        },
      ),
    );
  }
}
