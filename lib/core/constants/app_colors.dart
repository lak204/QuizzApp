import 'package:flutter/material.dart';

/// Application color constants following Material Design 3
class AppColors {
  AppColors._(); // Private constructor to prevent instantiation

  // ============================================================================
  // Primary Colors - Blue for trust, knowledge, learning
  // ============================================================================
  
  static const Color primary = Color(0xFF1976D2); // Blue 700
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFBBDEFB); // Blue 100
  static const Color onPrimaryContainer = Color(0xFF0D47A1); // Blue 900

  // ============================================================================
  // Secondary Colors - Teal for success, completion
  // ============================================================================
  
  static const Color secondary = Color(0xFF00897B); // Teal 600
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFB2DFDB); // Teal 100
  static const Color onSecondaryContainer = Color(0xFF004D40); // Teal 900

  // ============================================================================
  // Tertiary Colors - Purple for creativity, quiz modes
  // ============================================================================
  
  static const Color tertiary = Color(0xFF7B1FA2); // Purple 700
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFE1BEE7); // Purple 100
  static const Color onTertiaryContainer = Color(0xFF4A148C); // Purple 900

  // ============================================================================
  // Semantic Colors
  // ============================================================================
  
  // Success (for correct answers)
  static const Color success = Color(0xFF2E7D32); // Green 800
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFC8E6C9); // Green 100
  static const Color onSuccessContainer = Color(0xFF1B5E20); // Green 900

  // Error (for incorrect answers)
  static const Color error = Color(0xFFD32F2F); // Red 700
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFCDD2); // Red 100
  static const Color onErrorContainer = Color(0xFFB71C1C); // Red 900

  // Warning (for time running out)
  static const Color warning = Color(0xFFF57C00); // Orange 800
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFFE0B2); // Orange 100
  static const Color onWarningContainer = Color(0xFFE65100); // Orange 900

  // Info (for hints, tips)
  static const Color info = Color(0xFF0288D1); // Light Blue 700
  static const Color onInfo = Color(0xFFFFFFFF);
  static const Color infoContainer = Color(0xFFB3E5FC); // Light Blue 100
  static const Color onInfoContainer = Color(0xFF01579B); // Light Blue 900

  // ============================================================================
  // Surface & Background (Light Theme)
  // ============================================================================
  
  static const Color background = Color(0xFFFAFAFA); // Grey 50
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5); // Grey 100
  static const Color onBackground = Color(0xFF212121); // Grey 900
  static const Color onSurface = Color(0xFF212121);
  static const Color onSurfaceVariant = Color(0xFF616161); // Grey 700

  // ============================================================================
  // Surface & Background (Dark Theme)
  // ============================================================================
  
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color surfaceVariantDark = Color(0xFF2C2C2C);
  static const Color onBackgroundDark = Color(0xFFFFFFFF);
  static const Color onSurfaceDark = Color(0xFFFFFFFF);
  static const Color onSurfaceVariantDark = Color(0xFFB0B0B0);

  // ============================================================================
  // Quiz-Specific Colors
  // ============================================================================
  
  // Quiz States
  static const Color quizNotStarted = Color(0xFF9E9E9E); // Grey 500
  static const Color quizInProgress = Color(0xFF2196F3); // Blue 500
  static const Color quizCompleted = Color(0xFF4CAF50); // Green 500
  static const Color quizFailed = Color(0xFFF44336); // Red 500

  // Score Ranges
  static const Color scoreExcellent = Color(0xFF4CAF50); // >= 90%
  static const Color scoreGood = Color(0xFF8BC34A); // >= 75%
  static const Color scoreAverage = Color(0xFFFFC107); // >= 60%
  static const Color scoreNeedsImprovement = Color(0xFFFF9800); // >= 40%
  static const Color scorePoor = Color(0xFFF44336); // < 40%

  // ============================================================================
  // Utility Colors
  // ============================================================================
  
  static const Color divider = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF424242);
  
  static const Color shadow = Color(0x1F000000);
  static const Color shadowDark = Color(0x3F000000);

  // ============================================================================
  // Helper Methods
  // ============================================================================
  
  /// Get color based on quiz status
  static Color getQuizStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'not_started':
      case 'notstarted':
        return quizNotStarted;
      case 'in_progress':
      case 'inprogress':
        return quizInProgress;
      case 'completed':
        return quizCompleted;
      case 'failed':
        return quizFailed;
      default:
        return quizNotStarted;
    }
  }

  /// Get color based on score percentage
  static Color getScoreColor(double percentage) {
    if (percentage >= 90) return scoreExcellent;
    if (percentage >= 75) return scoreGood;
    if (percentage >= 60) return scoreAverage;
    if (percentage >= 40) return scoreNeedsImprovement;
    return scorePoor;
  }

  /// Get semantic color with opacity
  static Color withCustomOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }
}

