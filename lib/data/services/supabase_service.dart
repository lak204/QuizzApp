import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:simple_quiz_app/core/config/app_config.dart';

/// Simple service class for managing Supabase operations
class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();
  
  SupabaseService._();
  
  bool _isInitialized = false;
  
  bool get isInitialized => _isInitialized;
  
  SupabaseClient get client {
    if (!_isInitialized) {
      throw Exception('Supabase is not initialized. Please call SupabaseService.initialize() first.');
    }
    try {
      return Supabase.instance.client;
    } catch (e) {
      throw Exception('Supabase instance is not available: $e');
    }
  }
  
  /// Initialize Supabase
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
        debug: AppConfig.debugMode,
      );
      // Ensure instance exists and mark as initialized
      final instance = _instance ??= SupabaseService._();
      instance._isInitialized = true;
    } catch (e) {
      print('Supabase initialization failed: $e');
      // Ensure instance exists and mark as not initialized
      final instance = _instance ??= SupabaseService._();
      instance._isInitialized = false;
      rethrow;
    }
  }
  
  /// Get current user
  User? get currentUser => client.auth.currentUser;
  
  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;
  
  /// Sign in with email and password
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: metadata,
    );
  }
  
  /// Send password reset email
  Future<void> resetPasswordForEmail({required String email}) async {
    await client.auth.resetPasswordForEmail(email);
  }
  
  /// Sign out
  Future<void> signOut() async {
    await client.auth.signOut();
  }
  
  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
  
  /// Update user metadata
  Future<void> updateUserMetadata(Map<String, dynamic> metadata) async {
    await client.auth.updateUser(
      UserAttributes(data: metadata),
    );
  }
  
  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    await client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }
}
