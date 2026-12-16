import 'package:flutter_test/flutter_test.dart';
import 'package:assesment/core/utils/age_category.dart';
import 'package:assesment/core/utils/validators.dart';

void main() {
  group('AgeCategory', () {
    test('younger matches ages below 60 and older matches 60+', () {
      expect(AgeCategory.younger.matches(59), isTrue);
      expect(AgeCategory.younger.matches(60), isFalse);
      expect(AgeCategory.older.matches(60), isTrue);
      expect(AgeCategory.older.matches(59), isFalse);
      expect(AgeCategory.all.matches(25), isTrue);
    });
  });

  group('Validators', () {
    test('validates name, age, and phone number', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('Sam'), isNull);
      expect(Validators.validateAge('abc'), isNotNull);
      expect(Validators.validateAge('34'), isNull);
      expect(Validators.validatePhone('123'), isNotNull);
      expect(Validators.validatePhone('9876543210'), isNull);
    });
  });
}
