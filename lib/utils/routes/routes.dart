import 'package:flutter/material.dart';
import '../../views/splash_screen.dart';
import '../../views/loginscreen.dart';
import '../../views/auth/register_screen.dart';
import '../../views/home/home_screen.dart';
import 'routes_name.dart';

class Routes {
  static Route<dynamic> generateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case RoutesName.splash:
        return MaterialPageRoute(
          builder: (BuildContext context) => const SplashScreen(),
        );
      
      case RoutesName.login:
        return MaterialPageRoute(
          builder: (BuildContext context) => const LoginScreen(),
        );
      
      case RoutesName.register:
        return MaterialPageRoute(
          builder: (BuildContext context) => const RegisterScreen(),
        );
      
      case RoutesName.home:
        return MaterialPageRoute(
          builder: (BuildContext context) => const HomeScreen(),
        );
      
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text("No route is configured"),
            ),
          ),
        );
    }
  }
}
