import 'package:flutter_test/flutter_test.dart';
import 'package:simple_quiz_app/core/validators/profile_validators.dart';

void main() {
  group('ProfileValidators', () {
    group('validateDisplayName', () {
      test('returns null for valid display name', () {
        expect(ProfileValidators.validateDisplayName('John Doe'), isNull);
        expect(ProfileValidators.validateDisplayName('Alice'), isNull);
        expect(ProfileValidators.validateDisplayName('Bob Smith Jr'), isNull);
        expect(ProfileValidators.validateDisplayName('A' * 50), isNull); // Max length
      });

      test('returns error for null or empty display name', () {
        expect(
          ProfileValidators.validateDisplayName(null),
          equals('Display name is required'),
        );
        expect(
          ProfileValidators.validateDisplayName(''),
          equals('Display name is required'),
        );
        expect(
          ProfileValidators.validateDisplayName('   '),
          equals('Display name is required'),
        );
      });

      test('returns error for display name less than 2 characters', () {
        expect(
          ProfileValidators.validateDisplayName('A'),
          equals('Display name must be at least 2 characters'),
        );
        expect(
          ProfileValidators.validateDisplayName(' B '),
          equals('Display name must be at least 2 characters'),
        );
      });

      test('returns error for display name more than 50 characters', () {
        expect(
          ProfileValidators.validateDisplayName('A' * 51),
          equals('Display name must not exceed 50 characters'),
        );
        expect(
          ProfileValidators.validateDisplayName('A' * 100),
          equals('Display name must not exceed 50 characters'),
        );
      });

      test('trims whitespace before validation', () {
        expect(ProfileValidators.validateDisplayName('  John Doe  '), isNull);
        expect(ProfileValidators.validateDisplayName('  AB  '), isNull);
      });
    });

    group('validateAvatarUrl', () {
      test('returns null for valid URLs', () {
        expect(
          ProfileValidators.validateAvatarUrl('https://example.com/avatar.jpg'),
          isNull,
        );
        expect(
          ProfileValidators.validateAvatarUrl('http://example.com/image.png'),
          isNull,
        );
        expect(
          ProfileValidators.validateAvatarUrl('https://cdn.example.com/users/123/avatar.jpg'),
          isNull,
        );
        expect(
          ProfileValidators.validateAvatarUrl('https://www.example.com/avatar'),
          isNull,
        );
      });

      test('returns null for empty or null URL (optional field)', () {
        expect(ProfileValidators.validateAvatarUrl(null), isNull);
        expect(ProfileValidators.validateAvatarUrl(''), isNull);
        expect(ProfileValidators.validateAvatarUrl('   '), isNull);
      });

      test('returns error for invalid URL format', () {
        expect(
          ProfileValidators.validateAvatarUrl('not a url'),
          equals('Please enter a valid URL'),
        );
        expect(
          ProfileValidators.validateAvatarUrl('example.com'),
          equals('Please enter a valid URL'),
        );
        expect(
          ProfileValidators.validateAvatarUrl('ftp://example.com/file.jpg'),
          equals('Please enter a valid URL'),
        );
        expect(
          ProfileValidators.validateAvatarUrl('just text'),
          equals('Please enter a valid URL'),
        );
      });

      test('accepts URLs with various extensions', () {
        expect(
          ProfileValidators.validateAvatarUrl('https://example.com/avatar.jpg'),
          isNull,
        );
        expect(
          ProfileValidators.validateAvatarUrl('https://example.com/avatar.png'),
          isNull,
        );
        expect(
          ProfileValidators.validateAvatarUrl('https://example.com/avatar.gif'),
          isNull,
        );
        expect(
          ProfileValidators.validateAvatarUrl('https://example.com/avatar.webp'),
          isNull,
        );
      });
    });

    group('validateBio', () {
      test('returns null for valid bio', () {
        expect(ProfileValidators.validateBio('Hello, I am a developer'), isNull);
        expect(ProfileValidators.validateBio('A' * 500), isNull); // Max length
        expect(
          ProfileValidators.validateBio('Short bio'),
          isNull,
        );
      });

      test('returns null for empty or null bio (optional field)', () {
        expect(ProfileValidators.validateBio(null), isNull);
        expect(ProfileValidators.validateBio(''), isNull);
        expect(ProfileValidators.validateBio('   '), isNull);
      });

      test('returns error for bio exceeding 500 characters', () {
        expect(
          ProfileValidators.validateBio('A' * 501),
          equals('Bio must not exceed 500 characters'),
        );
        expect(
          ProfileValidators.validateBio('A' * 1000),
          equals('Bio must not exceed 500 characters'),
        );
      });

      test('accepts multiline bio', () {
        const multilineBio = '''
Line 1: Hello
Line 2: I am a developer
Line 3: I love coding
''';
        expect(ProfileValidators.validateBio(multilineBio), isNull);
      });

      test('accepts bio with special characters', () {
        expect(
          ProfileValidators.validateBio('Hello! 👋 I am a developer @ Company.'),
          isNull,
        );
        expect(
          ProfileValidators.validateBio('Bio with symbols: @#\$%^&*()'),
          isNull,
        );
      });
    });
  });
}

