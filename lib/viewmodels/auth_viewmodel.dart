import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/auth_repository.dart';
import '../models/user_model.dart';

// Provider for AuthRepository
final authRepositoryProvider = Provider((ref) => AuthRepository());

// Provider for current user state
final authViewModelProvider =
    NotifierProvider<AuthViewModel, AsyncValue<UserModel?>>(() {
  return AuthViewModel();
});

class AuthViewModel extends Notifier<AsyncValue<UserModel?>> {
  late final AuthRepository _authRepository;

  @override
  AsyncValue<UserModel?> build() {
    _authRepository = ref.read(authRepositoryProvider);
    _checkLoginStatus();
    return const AsyncValue.data(null);
  }

  // Check if user is already logged in
  Future<void> _checkLoginStatus() async {
    try {
      final isLoggedIn = await _authRepository.isLoggedIn();
      if (isLoggedIn) {
        // For demo purposes, we don't restore user data
        // In production, you'd fetch user data from backend
        state = const AsyncValue.data(null);
      }
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }

  // Login with email and password
  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authRepository.signInWithEmail(email, password);
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }

  // Sign up with email, password and name
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authRepository.signUpWithEmail(
        email: email,
        password: password,
        name: name,
      );
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e.toString(), StackTrace.current);
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _authRepository.signOut();
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error('Failed to logout', StackTrace.current);
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await _authRepository.isLoggedIn();
  }
}
