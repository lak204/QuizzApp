/// Validators for profile form fields
class ProfileValidators {
  /// Validates display name field
  /// - Required field
  /// - Minimum 2 characters
  /// - Maximum 50 characters
  static String? validateDisplayName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Display name is required';
    }
    
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return 'Display name must be at least 2 characters';
    }
    
    if (trimmed.length > 50) {
      return 'Display name must not exceed 50 characters';
    }
    
    return null;
  }
  
  /// Validates avatar URL field
  /// - Optional field
  /// - Must be valid URL format if provided
  static String? validateAvatarUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    
    final trimmed = value.trim();
    
    // Check if it's a valid URL
    final urlPattern = RegExp(
      r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&\/\/=]*)',
      caseSensitive: false,
    );
    
    if (!urlPattern.hasMatch(trimmed)) {
      return 'Please enter a valid URL';
    }
    
    return null;
  }
  
  /// Validates bio field
  /// - Optional field
  /// - Maximum 500 characters
  static String? validateBio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }
    
    if (value.length > 500) {
      return 'Bio must not exceed 500 characters';
    }
    
    return null;
  }
}

