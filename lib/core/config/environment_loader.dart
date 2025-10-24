import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Secure environment variable loader with multiple fallback strategies
class EnvironmentLoader {
  static const String _defaultEnvFile = '.env';
  static const String _localEnvFile = '.env.local';
  
  /// Load environment variables with secure fallback strategies
  static Future<void> loadEnvironment({
    String? environment,
    bool allowLocalOverrides = true,
  }) async {
    try {
      // Strategy 1: Try environment-specific file first
      if (environment != null) {
        final envFile = '.env.$environment';
        if (await fileExists(envFile)) {
          await dotenv.load(fileName: envFile);
          if (kDebugMode) {
            print('✅ Loaded environment file: $envFile');
          }
          return;
        }
      }
      
      // Strategy 2: Try local override file (for development)
      if (allowLocalOverrides && await fileExists(_localEnvFile)) {
        await dotenv.load(fileName: _localEnvFile);
        if (kDebugMode) {
          print('✅ Loaded local environment file: $_localEnvFile');
        }
        return;
      }
      
      // Strategy 3: Load default .env file
      if (await fileExists(_defaultEnvFile)) {
        await dotenv.load(fileName: _defaultEnvFile);
        if (kDebugMode) {
          print('✅ Loaded default environment file: $_defaultEnvFile');
        }
        return;
      }
      
      // Strategy 4: Load from system environment variables (for production)
      await _loadFromSystemEnvironment();
      if (kDebugMode) {
        print('✅ Loaded from system environment variables');
      }
      
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ Environment loading warning: $e');
      }
      // Don't throw - let the app continue with defaults
    }
  }
  
  /// Check if file exists
  static Future<bool> fileExists(String fileName) async {
    try {
      final file = File(fileName);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
  
  
  /// Load from system environment variables as fallback
  static Future<void> _loadFromSystemEnvironment() async {
    final requiredVars = [
      'SUPABASE_URL',
      'SUPABASE_ANON_KEY',
      'API_BASE_URL',
    ];
    
    // Initialize dotenv if not already initialized
    if (!dotenv.isInitialized) {
      await dotenv.load();
    }
    
    for (final varName in requiredVars) {
      final value = Platform.environment[varName];
      if (value != null && value.isNotEmpty) {
        dotenv.env[varName] = value;
      }
    }
  }
  
  /// Get environment file priority for debugging
  static List<String> getEnvironmentFilePriority(String? environment) {
    final priority = <String>[];
    
    if (environment != null) {
      priority.add('.env.$environment');
    }
    priority.add(_localEnvFile);
    priority.add(_defaultEnvFile);
    priority.add('System Environment Variables');
    
    return priority;
  }
  
  /// Validate environment file security
  static Future<Map<String, dynamic>> validateEnvironmentSecurity() async {
    final issues = <String>[];
    final warnings = <String>[];
    
    // Check for common security issues
    final envFiles = ['.env', '.env.local', '.env.development', '.env.staging', '.env.production'];
    
    for (final file in envFiles) {
      if (await fileExists(file)) {
        try {
          final content = await File(file).readAsString();
          
          // Check for hardcoded secrets
          if (content.contains('your_') || content.contains('example_')) {
            warnings.add('$file contains placeholder values');
          }
          
          // Check for commented secrets
          if (content.contains('# SUPABASE_ANON_KEY=') && !content.contains('SUPABASE_ANON_KEY=')) {
            warnings.add('$file has commented out required variables');
          }
          
          // Check file permissions (Unix-like systems)
          if (Platform.isLinux || Platform.isMacOS) {
            final stat = await File(file).stat();
            final permissions = stat.mode & 0x1FF;
            if (permissions & 0x004 != 0 || permissions & 0x002 != 0) {
              issues.add('$file has overly permissive permissions (${permissions.toRadixString(8)})');
            }
          }
        } catch (e) {
          warnings.add('$file could not be read: $e');
        }
      }
    }
    
    return {
      'issues': issues,
      'warnings': warnings,
      'isSecure': issues.isEmpty,
    };
  }
}
