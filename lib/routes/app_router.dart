import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/views/screens/splash_screen.dart';
import 'package:simple_quiz_app/views/screens/onboarding/onboarding_screen.dart';
import 'package:simple_quiz_app/views/screens/home_screen.dart';
import 'package:simple_quiz_app/views/screens/quiz_list_screen.dart';
import 'package:simple_quiz_app/views/screens/import_screen.dart';
import 'package:simple_quiz_app/views/screens/quiz_session_screen.dart';
import 'package:simple_quiz_app/views/screens/quiz/create_quiz_screen.dart';
import 'package:simple_quiz_app/views/screens/quiz/edit_quiz_screen.dart';
import 'package:simple_quiz_app/views/screens/quiz/quiz_results_screen.dart';
import 'package:simple_quiz_app/views/screens/quiz/review_wrong_answers_screen.dart';
import 'package:simple_quiz_app/views/screens/auth/login_screen.dart';
import 'package:simple_quiz_app/views/screens/auth/registration_screen.dart';
import 'package:simple_quiz_app/views/screens/auth/forgot_password_screen.dart';
import 'package:simple_quiz_app/views/screens/profile/profile_screen.dart';
import 'package:simple_quiz_app/views/screens/profile/edit_profile_screen.dart';
import 'package:simple_quiz_app/views/screens/profile/change_password_screen.dart';
import 'package:simple_quiz_app/views/screens/settings/settings_screen.dart';
import 'package:simple_quiz_app/views/screens/search_detail_screen.dart';
import 'package:simple_quiz_app/view_models/import_viewmodel.dart';
import 'package:simple_quiz_app/view_models/quiz_session_viewmodel.dart';
import 'package:simple_quiz_app/view_models/quiz/create_quiz_viewmodel.dart';
import 'package:simple_quiz_app/view_models/quiz/edit_quiz_viewmodel.dart';
import 'package:simple_quiz_app/repository/quiz_repository_impl.dart';
import 'package:simple_quiz_app/view_models/auth/login_viewmodel.dart';
import 'package:simple_quiz_app/view_models/auth/registration_viewmodel.dart';
import 'package:simple_quiz_app/view_models/auth/forgot_password_viewmodel.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';
import 'package:simple_quiz_app/core/auth/auth_guard.dart';

/// Application routing configuration
class AppRouter {
  /// Route names
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String quizList = '/quiz-list';
  static const String import = '/import';
  static const String quizSession = '/quiz-session';
  static const String createQuiz = '/create-quiz';
  static const String editQuiz = '/edit-quiz';
  static const String quizResults = '/quiz-results';
  static const String reviewWrongAnswers = '/review-wrong-answers';
  static const String login = '/login';
  static const String registration = '/registration';
  static const String forgotPassword = '/forgot-password';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String changePassword = '/change-password';
  static const String settings = '/settings';
  static const String searchDetail = '/search-detail';

  /// Route generation
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: routeSettings,
        );
      case onboarding:
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
          settings: routeSettings,
        );
      case home:
        return MaterialPageRoute(
          builder: (_) => const AuthGuard(
            child: HomeScreen(),
          ),
          settings: routeSettings,
        );
      case quizList:
        return MaterialPageRoute(
          builder: (_) => const AuthGuard(
            child: QuizListScreen(),
          ),
          settings: routeSettings,
        );
      case import:
        return MaterialPageRoute(
          builder: (context) => AuthGuard(
            child: ChangeNotifierProvider(
              create: (context) => ImportViewModel(
                authService: Provider.of<AuthService>(context, listen: false),
              ),
              child: const ImportScreen(),
            ),
          ),
          settings: routeSettings,
        );
      case quizSession:
        int? quizIdInt;
        String? quizIdUuid;

        if (routeSettings.arguments is int) {
          quizIdInt = routeSettings.arguments as int;
        } else if (routeSettings.arguments is Map) {
          final args = routeSettings.arguments as Map;
          final q = args['quizId'];
          if (q is int) {
            quizIdInt = q;
          } else if (q is String) {
            quizIdUuid = q;
          }
        }

        if (quizIdInt == null && quizIdUuid == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Invalid quiz ID'),),
            ),
            settings: routeSettings,
          );
        }

        return MaterialPageRoute(
          builder: (context) => AuthGuard(
            child: ChangeNotifierProvider(
              create: (context) {
                final authService = Provider.of<AuthService>(context, listen: false);
                final userId = authService.currentUser?.id;
                return QuizSessionViewModel(userId: userId);
              },
              child: const QuizSessionScreen(),
            ),
          ),
          settings: routeSettings,
        );
      case createQuiz:
        return MaterialPageRoute(
          builder: (context) => AuthGuard(
            child: ChangeNotifierProvider(
              create: (context) => CreateQuizViewModel(
                authService: Provider.of<AuthService>(context, listen: false),
              ),
              child: const CreateQuizScreen(),
            ),
          ),
          settings: routeSettings,
        );
      case editQuiz:
        int? quizIdInt;
        if (routeSettings.arguments is int) {
          quizIdInt = routeSettings.arguments as int;
        }
        if (quizIdInt == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Invalid quiz ID')),
            ),
            settings: routeSettings,
          );
        }
        return MaterialPageRoute(
          builder: (context) => AuthGuard(
            child: ChangeNotifierProvider(
              create: (context) => EditQuizViewModel(
                repository: QuizRepositoryImpl(),
                quizId: quizIdInt!,
              ),
              child: EditQuizScreen(quizId: quizIdInt!),
            ),
          ),
          settings: routeSettings,
        );
      case quizResults:
        final arg = routeSettings.arguments;
        if (arg == null || (arg is! int && arg is! String)) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid session ID'),
              ),
            ),
            settings: routeSettings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => AuthGuard(
            child: QuizResultsScreen(sessionId: arg),
          ),
          settings: routeSettings,
        );
      case reviewWrongAnswers:
        final args = routeSettings.arguments as Map?;
        if (args == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Invalid arguments'),
              ),
            ),
            settings: routeSettings,
          );
        }
        final wrongAnswers = args['wrongAnswers'] as List<Map<String, dynamic>>?;
        final quizId = args['quizId'] as int?;
        
        if (wrongAnswers == null || quizId == null) {
          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Center(
                child: Text('Missing required data'),
              ),
            ),
            settings: routeSettings,
          );
        }
        
        return MaterialPageRoute(
          builder: (_) => AuthGuard(
            child: ReviewWrongAnswersScreen(
              wrongAnswers: wrongAnswers,
              quizId: quizId,
            ),
          ),
          settings: routeSettings,
        );
      case login:
        return MaterialPageRoute(
          builder: (context) => ChangeNotifierProvider(
            create: (_) => LoginViewModel(
              authService: Provider.of<AuthService>(context, listen: false),
            ),
            child: const LoginScreen(),
          ),
          settings: routeSettings,
        );
      case registration:
        return MaterialPageRoute(
          builder: (context) => ChangeNotifierProvider(
            create: (_) => RegistrationViewModel(
              authService: Provider.of<AuthService>(context, listen: false),
            ),
            child: const RegistrationScreen(),
          ),
          settings: routeSettings,
        );
      case forgotPassword:
        return MaterialPageRoute(
          builder: (context) => ChangeNotifierProvider(
            create: (_) => ForgotPasswordViewModel(
              authService: Provider.of<AuthService>(context, listen: false),
            ),
            child: const ForgotPasswordScreen(),
          ),
          settings: routeSettings,
        );
      case profile:
        return MaterialPageRoute(
          builder: (_) => const AuthGuard(
            child: ProfileScreen(),
          ),
          settings: routeSettings,
        );
      case editProfile:
        return MaterialPageRoute(
          builder: (_) => const AuthGuard(
            child: EditProfileScreen(),
          ),
          settings: routeSettings,
        );
      case changePassword:
        return MaterialPageRoute(
          builder: (_) => const AuthGuard(
            child: ChangePasswordScreen(),
          ),
          settings: routeSettings,
        );
      case settings:
        return MaterialPageRoute(
          builder: (_) => const AuthGuard(
            child: SettingsScreen(),
          ),
          settings: routeSettings,
        );
      case searchDetail:
        return MaterialPageRoute(
          builder: (context) => const AuthGuard(child: SearchDetailScreen()),
          settings: routeSettings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page not found'),
            ),
          ),
          settings: routeSettings,
        );
    }
  }
}
