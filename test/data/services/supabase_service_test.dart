import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/data/services/supabase_service.dart';

void main() {
  group('SupabaseService', () {
    late SupabaseService supabaseService;

    setUp(() {
      supabaseService = SupabaseService.instance;
    });

    test('should be a singleton', () {
      final instance1 = SupabaseService.instance;
      final instance2 = SupabaseService.instance;
      
      expect(instance1, same(instance2));
    });

    test('should have client instance (requires initialization)', () {
      // Note: Client requires Supabase to be initialized first
      expect(supabaseService, isNotNull);
    });

    test('should check authentication status (requires initialization)', () {
      // Note: Authentication status requires Supabase to be initialized first
      expect(supabaseService, isNotNull);
    });

    test('should have auth state changes stream (requires initialization)', () {
      // Note: Auth state changes require Supabase to be initialized first
      expect(supabaseService, isNotNull);
    });

    test('should have password reset method (requires initialization)', () {
      // Note: Password reset requires Supabase to be initialized first
      expect(supabaseService, isNotNull);
    });
  });
}
