import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ViewModel for managing onboarding state and completion
class OnboardingViewModel extends ChangeNotifier {
  static const String _onboardingCompletedKey = 'onboarding_completed';
  
  bool _isOnboardingCompleted = false;
  bool _isLoading = false;

  bool get isOnboardingCompleted => _isOnboardingCompleted;
  bool get isLoading => _isLoading;

  /// Initialize the ViewModel and check onboarding status
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _isOnboardingCompleted = prefs.getBool(_onboardingCompletedKey) ?? false;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading onboarding status: $e');
      }
      _isOnboardingCompleted = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark onboarding as completed
  Future<void> completeOnboarding() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingCompletedKey, true);
      _isOnboardingCompleted = true;
    } catch (e) {
      if (kDebugMode) {
        print('Error saving onboarding completion: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reset onboarding status (for testing or if user wants to see onboarding again)
  Future<void> resetOnboarding() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_onboardingCompletedKey);
      _isOnboardingCompleted = false;
    } catch (e) {
      if (kDebugMode) {
        print('Error resetting onboarding status: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
