import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'utils/routes/routes.dart';
import 'utils/routes/routes_name.dart';
import 'utils/env_config.dart';

Future<void> main() async {
  // Ensure Flutter binding is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables from .env file
  await dotenv.load(fileName: ".env");
  
  // Check if config is loaded properly (debug only)
  if (EnvConfig.isDebugMode) {
    debugPrint('🔧 Environment loaded: ${EnvConfig.isConfigured ? "✅" : "❌"}');
    debugPrint('📦 App: ${EnvConfig.appName} v${EnvConfig.appVersion}');
    debugPrint('🔗 Supabase URL: ${EnvConfig.supabaseUrl}');
  }
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuizzApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      initialRoute: RoutesName.splash,
      onGenerateRoute: Routes.generateRoutes,
    );
  }
}


