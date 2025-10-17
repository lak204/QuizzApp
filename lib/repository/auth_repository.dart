import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FlutterSecureStorage _storage;

  AuthRepository() : _storage = const FlutterSecureStorage();

  // Login demo
  Future<UserModel> signInWithEmail(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final user = UserModel(
      id: '123',
      email: email,
      name: email.split('@')[0],
      score: 0,
      createdAt: DateTime.now(),
    );
    
    await _storage.write(key: 'token', value: 'demo_token');
    return user;
  }

  // Signup demo
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final user = UserModel(
      id: '123',
      email: email,
      name: name,
      score: 0,
      createdAt: DateTime.now(),
    );
    
    await _storage.write(key: 'token', value: 'demo_token');
    return user;
  }

  // Logout
  Future<void> signOut() async {
    await _storage.delete(key: 'token');
  }

  // Check login
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'token');
    return token != null;
  }
}
