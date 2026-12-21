import 'package:flutter_test/flutter_test.dart';
import 'package:sampatti_bazar/core/utils/user_role.dart';

void main() {
  group('UserRole.normalize', () {
    test('keeps stable keys, ignoring case', () {
      for (final key in UserRole.all) {
        expect(UserRole.normalize(key), key);
        expect(UserRole.normalize(key.toUpperCase()), key);
      }
    });

    test('falls back to buyer for missing or unknown roles', () {
      expect(UserRole.normalize(null), UserRole.consumerBuyer);
      expect(UserRole.normalize('  '), UserRole.consumerBuyer);
      expect(UserRole.normalize('astronaut'), UserRole.consumerBuyer);
    });
  });

  test('isProvider is false only for buyers', () {
    expect(UserRole.isProvider(UserRole.consumerBuyer), isFalse);
    expect(UserRole.isProvider(null), isFalse);
    expect(UserRole.isProvider(UserRole.legalAdvisor), isTrue);
  });
}
