import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

/// Auth guard widget that protects routes requiring authentication
class AuthGuard extends StatelessWidget {
  final Widget child;
  final String? redirectRoute;

  const AuthGuard({
    super.key,
    required this.child,
    this.redirectRoute,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        // Check if user is authenticated
        if (!authService.isAuthenticated) {
          // Redirect to login if not authenticated
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(
              context,
              redirectRoute ?? '/login',
            );
          });
          
          // Show simple loading while redirecting (no Scaffold to avoid localization issues)
          return const Material(
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is authenticated, show the protected content
        return child;
      },
    );
  }
}

/// Route guard that can be used in routing logic
class RouteGuard {
  /// Check if user can access a route
  static bool canAccessRoute(
    BuildContext context,
    String routeName, {
    bool requiresAuth = true,
  }) {
    if (!requiresAuth) return true;

    final authService = Provider.of<AuthService>(context, listen: false);
    return authService.isAuthenticated;
  }

  /// Get the appropriate route based on authentication status
  static String getInitialRoute(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    if (authService.isAuthenticated) {
      return '/home';
    } else {
      return '/login';
    }
  }
}
