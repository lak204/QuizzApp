import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';

/// Singleton class for managing SQLite database connection
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  /// Private constructor for singleton pattern
  DatabaseHelper._internal() {
    _initializeDatabaseFactory();
  }

  /// Initialize database factory for different platforms
  void _initializeDatabaseFactory() {
    // Skip initialization on web platform
    if (kIsWeb) {
      return;
    }
    
    // Only initialize FFI for desktop platforms (Windows, Linux, macOS)
    if (!kIsWeb) {
      try {
        if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          // Initialize FFI for desktop platforms
          sqfliteFfiInit();
          databaseFactory = databaseFactoryFfi;
        }
      } catch (e) {
        // Platform detection may fail on web, ignore the error
        print('⚠️ Could not initialize database factory: $e');
      }
    }
    // For mobile platforms (Android/iOS), use the default sqflite factory
  }

  /// Factory constructor to return the singleton instance
  factory DatabaseHelper() => _instance;

  /// Database name
  static const String _databaseName = 'simple_quiz_app.db';

  /// Database version
  static const int _databaseVersion = 6;

  /// Get database instance
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Initialize database
  Future<Database> _initDatabase() async {
    // Get the documents directory
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);

    // Open the database
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    // Create quizzes table
    await db.execute('''
      CREATE TABLE quizzes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT,
        difficulty TEXT,
        importedAt TEXT NOT NULL,
        creatorId TEXT,
        isPublic INTEGER DEFAULT 0,
        tags TEXT DEFAULT ''
      )
    ''');

    // Create questions table
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quizId INTEGER NOT NULL,
        questionText TEXT NOT NULL,
        optionA TEXT NOT NULL,
        optionB TEXT NOT NULL,
        optionC TEXT NOT NULL,
        optionD TEXT NOT NULL,
        correctAnswer TEXT NOT NULL,
        explanation TEXT,
        FOREIGN KEY (quizId) REFERENCES quizzes (id) ON DELETE CASCADE
      )
    ''');

    // Create quiz_sessions table for tracking recent activity
    await db.execute('''
      CREATE TABLE quiz_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        quizId INTEGER NOT NULL,
        userId TEXT,
        startedAt TEXT NOT NULL,
        completedAt TEXT,
        score INTEGER,
        totalQuestions INTEGER,
        FOREIGN KEY (quizId) REFERENCES quizzes (id) ON DELETE CASCADE
      )
    ''');

    // Create index for questions table
    await db.execute('''
      CREATE INDEX idx_questions_quizId ON questions (quizId)
    ''');

    // Create index for quiz_sessions table
    await db.execute('''
      CREATE INDEX idx_quiz_sessions_userId ON quiz_sessions (userId)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_quiz_sessions_startedAt ON quiz_sessions (startedAt)
    ''');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database schema upgrades here
    if (oldVersion < 2) {
      // Add new columns to quizzes table for version 2
      await db.execute('ALTER TABLE quizzes ADD COLUMN description TEXT');
      await db.execute('ALTER TABLE quizzes ADD COLUMN category TEXT');
      await db.execute('ALTER TABLE quizzes ADD COLUMN difficulty TEXT');
    }
    
    if (oldVersion < 3) {
      // Add new columns to quizzes table for version 3
      await db.execute('ALTER TABLE quizzes ADD COLUMN creatorId TEXT');
      await db.execute('ALTER TABLE quizzes ADD COLUMN isPublic INTEGER DEFAULT 0');
      
      // Create quiz_sessions table for tracking recent activity
      await db.execute('''
        CREATE TABLE IF NOT EXISTS quiz_sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          quizId INTEGER NOT NULL,
          userId TEXT,
          startedAt TEXT NOT NULL,
          completedAt TEXT,
          score INTEGER,
          totalQuestions INTEGER,
          FOREIGN KEY (quizId) REFERENCES quizzes (id) ON DELETE CASCADE
        )
      ''');
      
      // Create indexes
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_quiz_sessions_userId ON quiz_sessions (userId)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_quiz_sessions_startedAt ON quiz_sessions (startedAt)
      ''');
    }
    
    if (oldVersion < 4) {
      // Add tags column to quizzes table for version 4
      await db.execute('ALTER TABLE quizzes ADD COLUMN tags TEXT DEFAULT \'\'');
    }
    
    if (oldVersion < 5) {
      // Add progress tracking columns to quiz_sessions table for version 5
      await _migrateToVersion5(db);
    }
    
    if (oldVersion < 6) {
      // Add explanation column to questions table for version 6
      await _migrateToVersion6(db);
    }
  }
  
  /// Migrate database to version 5 (Quiz Progress Tracking)
  Future<void> _migrateToVersion5(Database db) async {
    try {
      // Add new columns to quiz_sessions table
      await db.execute('''
        ALTER TABLE quiz_sessions 
        ADD COLUMN currentQuestionIndex INTEGER DEFAULT 0
      ''');
      
      await db.execute('''
        ALTER TABLE quiz_sessions 
        ADD COLUMN userAnswers TEXT DEFAULT '{}'
      ''');
      
      await db.execute('''
        ALTER TABLE quiz_sessions 
        ADD COLUMN lastUpdatedAt TEXT
      ''');
      
      // Create indexes for better performance
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_quiz_sessions_active 
        ON quiz_sessions (userId, quizId, completedAt)
      ''');
      
      await db.execute('''
        CREATE INDEX IF NOT EXISTS idx_quiz_sessions_lastUpdated 
        ON quiz_sessions (lastUpdatedAt)
      ''');
      
      // Migrate existing data
      await db.execute('''
        UPDATE quiz_sessions 
        SET lastUpdatedAt = COALESCE(completedAt, startedAt)
        WHERE lastUpdatedAt IS NULL
      ''');
      
      print('✅ Successfully migrated to database version 5');
    } catch (e) {
      print('❌ Migration to version 5 failed: $e');
      rethrow;
    }
  }
  
  /// Migrate database to version 6 (Add explanation column to questions)
  Future<void> _migrateToVersion6(Database db) async {
    try {
      // Add explanation column to questions table
      await db.execute('''
        ALTER TABLE questions 
        ADD COLUMN explanation TEXT
      ''');
      
      print('✅ Successfully migrated to database version 6');
    } catch (e) {
      print('❌ Migration to version 6 failed: $e');
      rethrow;
    }
  }

  /// Close database connection
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  /// Delete database (for testing purposes)
  Future<void> deleteDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  /// Check if database is initialized
  bool get isInitialized => _database != null;
}
