/// Application spacing constants following 4px base unit
class AppSpacing {
  AppSpacing._(); // Private constructor

  // ============================================================================
  // Base Spacing Scale (4px base unit)
  // ============================================================================
  
  static const double xxs = 2.0;    // 0.5x
  static const double xs = 4.0;     // 1x - Base unit
  static const double sm = 8.0;     // 2x
  static const double md = 12.0;    // 3x
  static const double lg = 16.0;    // 4x - Default padding
  static const double xl = 24.0;    // 6x
  static const double xxl = 32.0;   // 8x
  static const double xxxl = 48.0;  // 12x

  // ============================================================================
  // Common Usage Aliases
  // ============================================================================
  
  // Component padding
  static const double componentPadding = lg; // 16px
  static const double componentPaddingSmall = md; // 12px
  static const double componentPaddingLarge = xl; // 24px

  // Section spacing
  static const double sectionSpacing = xl; // 24px
  static const double sectionSpacingLarge = xxl; // 32px

  // Screen padding
  static const double screenPadding = lg; // 16px
  static const double screenPaddingHorizontal = xl; // 24px
  static const double screenPaddingVertical = lg; // 16px

  // Card margins
  static const double cardMargin = sm; // 8px
  static const double cardMarginMedium = md; // 12px
  static const double cardMarginLarge = lg; // 16px

  // List item spacing
  static const double listItemSpacing = sm; // 8px
  static const double listItemPadding = lg; // 16px

  // Icon spacing
  static const double iconSpacing = sm; // 8px
  static const double iconPadding = md; // 12px

  // Text spacing
  static const double textSpacing = xs; // 4px
  static const double textSpacingMedium = sm; // 8px
  static const double textSpacingLarge = md; // 12px

  // Button spacing
  static const double buttonPaddingHorizontal = xl; // 24px
  static const double buttonPaddingVertical = md; // 12px
  static const double buttonSpacing = sm; // 8px

  // Form field spacing
  static const double formFieldSpacing = lg; // 16px
  static const double formFieldPadding = lg; // 16px

  // Dialog padding
  static const double dialogPadding = xl; // 24px
  static const double dialogContentPadding = lg; // 16px

  // Bottom navigation
  static const double bottomNavHeight = 80.0;
  static const double bottomNavPadding = sm; // 8px

  // App bar
  static const double appBarHeight = 56.0;
  static const double appBarPadding = lg; // 16px

  // ============================================================================
  // Border Radius
  // ============================================================================
  
  static const double radiusXs = 4.0;
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusXxl = 24.0;
  static const double radiusXxxl = 28.0;
  static const double radiusFull = 9999.0; // Fully rounded

  // Component-specific radius
  static const double buttonRadius = radiusXxl; // 24px (fully rounded)
  static const double cardRadius = radiusMd; // 12px
  static const double cardRadiusLarge = radiusLg; // 16px
  static const double inputRadius = radiusMd; // 12px
  static const double dialogRadius = radiusXxxl; // 28px
  static const double bottomSheetRadius = radiusXxxl; // 28px

  // ============================================================================
  // Elevation
  // ============================================================================
  
  static const double elevation0 = 0.0;
  static const double elevation1 = 1.0;
  static const double elevation2 = 2.0;
  static const double elevation3 = 3.0;
  static const double elevation4 = 4.0;
  static const double elevation6 = 6.0;
  static const double elevation8 = 8.0;
  static const double elevation12 = 12.0;
  static const double elevation16 = 16.0;
  static const double elevation24 = 24.0;

  // ============================================================================
  // Icon Sizes
  // ============================================================================
  
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  static const double iconSizeXLarge = 48.0;

  // ============================================================================
  // Touch Targets (Accessibility)
  // ============================================================================
  
  static const double minTouchTarget = 48.0; // WCAG minimum
  static const double touchTargetSpacing = sm; // 8px between targets

  // ============================================================================
  // Avatar Sizes
  // ============================================================================
  
  static const double avatarSizeSmall = 32.0;
  static const double avatarSizeMedium = 48.0;
  static const double avatarSizeLarge = 64.0;
  static const double avatarSizeXLarge = 80.0;

  // ============================================================================
  // Logo Sizes
  // ============================================================================
  
  static const double logoSizeSmall = 60.0;
  static const double logoSizeMedium = 80.0;
  static const double logoSizeLarge = 120.0;

  // ============================================================================
  // Progress Indicator Sizes
  // ============================================================================
  
  static const double progressIndicatorSmall = 20.0;
  static const double progressIndicatorMedium = 40.0;
  static const double progressIndicatorLarge = 60.0;

  // ============================================================================
  // Container Constraints
  // ============================================================================
  
  static const double maxContentWidth = 600.0; // For forms, login screens
  static const double maxCardWidth = 400.0;
  static const double maxDialogWidth = 560.0;

  // ============================================================================
  // Responsive Breakpoints
  // ============================================================================
  
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 840.0;
  static const double desktopBreakpoint = 1200.0;
}

