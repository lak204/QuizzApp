import 'package:flutter/foundation.dart';
import 'package:simple_quiz_app/data/services/supabase_service.dart';
import 'package:simple_quiz_app/data/local/database_helper.dart';
import 'package:simple_quiz_app/models/user.dart';
import 'package:sqflite/sqflite.dart';

/// Service class for handling user profile operations
class UserService {
  final SupabaseService _supabaseService;
  final DatabaseHelper? _databaseHelper;
  
  UserService({
    SupabaseService? supabaseService,
    DatabaseHelper? databaseHelper,
  }) : _supabaseService = supabaseService ?? SupabaseService.instance,
       _databaseHelper = kIsWeb ? null : (databaseHelper ?? DatabaseHelper());
  
  /// Get current user profile information
  Future<User?> getCurrentUserProfile() async {
    try {
      final supabaseUser = _supabaseService.currentUser;
      if (supabaseUser == null) {
        return null;
      }
      
      return User.fromSupabaseUser(supabaseUser);
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user profile: $e');
      }
      return null;
    }
  }
  
  /// Get user statistics from local database
  Future<UserStatistics> getUserStatistics() async {
    try {
      // On web platform, database helper is not available
      if (_databaseHelper == null || kIsWeb) {
        return const UserStatistics(
          totalQuizzesCreated: 0,
          totalQuizzesTaken: 0,
          averageScore: 0.0,
          totalQuestionsAnswered: 0,
          correctAnswers: 0,
        );
      }
      
      final db = await _databaseHelper!.database;
      
      // Get total quizzes created (count of quizzes in database)
      final quizzesResult = await db.rawQuery('SELECT COUNT(*) as count FROM quizzes');
      final totalQuizzesCreated = Sqflite.firstIntValue(quizzesResult) ?? 0;
      
      // For now, we'll use placeholder values for quiz sessions
      // In a real app, you'd have a quiz_sessions table to track this
      const totalQuizzesTaken = 0; // Placeholder
      const averageScore = 0.0; // Placeholder
      const totalQuestionsAnswered = 0; // Placeholder
      const correctAnswers = 0; // Placeholder
      
      return UserStatistics(
        totalQuizzesCreated: totalQuizzesCreated,
        totalQuizzesTaken: totalQuizzesTaken,
        averageScore: averageScore,
        totalQuestionsAnswered: totalQuestionsAnswered,
        correctAnswers: correctAnswers,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user statistics: $e');
      }
      return const UserStatistics(
        totalQuizzesCreated: 0,
        totalQuizzesTaken: 0,
        averageScore: 0.0,
        totalQuestionsAnswered: 0,
        correctAnswers: 0,
      );
    }
  }
  
  /// Update user profile information
  Future<bool> updateUserProfile({
    String? displayName,
    String? avatarUrl,
    String? bio,
  }) async {
    try {
      final supabaseUser = _supabaseService.currentUser;
      if (supabaseUser == null) {
        return false;
      }
      
      // Update user metadata in Supabase
      final metadata = <String, dynamic>{};
      if (displayName != null) {
        metadata['display_name'] = displayName;
      }
      if (avatarUrl != null) {
        metadata['avatar_url'] = avatarUrl;
      }
      if (bio != null) {
        metadata['bio'] = bio;
      }
      
      if (metadata.isNotEmpty) {
        await _supabaseService.updateUserMetadata(metadata);
      }
      
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Error updating user profile: $e');
      }
      return false;
    }
  }
  
  /// Check if user is authenticated
  bool get isAuthenticated => _supabaseService.isAuthenticated;
  
  /// Get current user ID
  String? get currentUserId => _supabaseService.currentUser?.id;
  
  /// Get current user email
  String? get currentUserEmail => _supabaseService.currentUser?.email;
}
