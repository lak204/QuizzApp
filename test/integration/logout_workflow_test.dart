import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

void main() {
  group('Logout Workflow Integration', () {
    late AuthService authService;
    late LogoutViewModel logoutViewModel;

    setUp(() {
      authService = AuthService();
      logoutViewModel = LogoutViewModel(authService: authService);
    });

    tearDown(() {
      logoutViewModel.dispose();
    });

    test('should have LogoutViewModel instance', () {
      // This test verifies the LogoutViewModel instance is created
      expect(logoutViewModel, isA<LogoutViewModel>());
    });

    test('should have AuthService instance', () {
      // This test verifies the AuthService instance is created
      expect(authService, isA<AuthService>());
    });
  });
}
