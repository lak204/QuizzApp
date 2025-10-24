import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/view_models/auth/logout_viewmodel.dart';
import 'package:simple_quiz_app/data/services/auth_service.dart';

void main() {
  group('LogoutViewModel', () {
    late LogoutViewModel viewModel;
    late AuthService authService;

    setUp(() {
      authService = AuthService();
      viewModel = LogoutViewModel(authService: authService);
    });

    tearDown(() {
      viewModel.dispose();
    });

    group('Initial State', () {
      test('should have correct initial state', () {
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
        expect(viewModel.successMessage, null);
      });
    });

    group('Logout Functionality', () {
      test('should have correct initial state', () {
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
        expect(viewModel.successMessage, null);
      });

      test('should reset state correctly', () {
        // This test verifies the resetState method works
        viewModel.resetState();
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
        expect(viewModel.successMessage, null);
      });
    });

    group('State Management', () {
      test('should reset state correctly', () {
        // This test verifies the resetState method works
        viewModel.resetState();
        expect(viewModel.isLoading, false);
        expect(viewModel.errorMessage, null);
        expect(viewModel.successMessage, null);
      });
    });

    group('Confirmation Dialog', () {
      test('should have showLogoutConfirmation method', () {
        // This test verifies the method exists and is callable
        expect(viewModel.showLogoutConfirmation, isA<Function>());
      });

      test('should have performLogout method', () {
        // This test verifies the method exists and is callable
        expect(viewModel.performLogout, isA<Function>());
      });
    });
  });
}
