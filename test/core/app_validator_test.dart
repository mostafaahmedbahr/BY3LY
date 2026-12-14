import 'package:by3ly/core/utils/app_validator/app_validator.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:flutter_test/flutter_test.dart';

// Without a loaded EasyLocalization, `tr()` returns the key itself.

void main() {
  group('emailValidator', () {
    test('accepts a valid address', () {
      expect(MyValidators.emailValidator('ahmed.ali@mail.example.com'), isNull);
    });

    test('requires a value', () {
      expect(MyValidators.emailValidator(null), LocaleKeys.emailValidate);
      expect(MyValidators.emailValidator(''), LocaleKeys.emailValidate);
    });

    test('names the specific problem instead of a generic error', () {
      expect(
        MyValidators.emailValidator('ahmed @mail.com'),
        LocaleKeys.emailNoSpaces,
      );
      expect(
        MyValidators.emailValidator('a@b@mail.com'),
        LocaleKeys.emailMultipleAt,
      );
      expect(
        MyValidators.emailValidator('.ahmed@mail.com'),
        LocaleKeys.emailInvalidDots,
      );
      expect(
        MyValidators.emailValidator('ahmed@mail.com.'),
        LocaleKeys.emailInvalidDots,
      );
    });

    test('falls back to the format error', () {
      expect(MyValidators.emailValidator('ahmed'), LocaleKeys.emailValidate2);
      expect(MyValidators.emailValidator('ahmed@'), LocaleKeys.emailValidate2);
    });
  });

  group('passwordValidator', () {
    test('accepts a strong password', () {
      expect(MyValidators.passwordValidator('Aa1!abcd'), isNull);
    });

    test('requires a value', () {
      expect(MyValidators.passwordValidator(''), LocaleKeys.passwordValidate);
    });

    test('lists every missing requirement', () {
      final result = MyValidators.passwordValidator('abc')!;
      expect(result, startsWith(LocaleKeys.passwordRequirements));
      expect(result, contains(LocaleKeys.passwordMinLength));
      expect(result, contains(LocaleKeys.passwordRequireUppercase));
      expect(result, contains(LocaleKeys.passwordRequireNumber));
      expect(result, contains(LocaleKeys.passwordRequireSpecial));
      expect(result, isNot(contains(LocaleKeys.passwordRequireLowercase)));
    });

    test('rejects passwords over 30 characters', () {
      expect(
        MyValidators.passwordValidator('Aa1!${'a' * 30}'),
        contains(LocaleKeys.passwordMaxLength),
      );
    });
  });

  group('repeatPasswordValidator', () {
    test('requires both values and a match', () {
      expect(
        MyValidators.repeatPasswordValidator(value: '', password: 'x'),
        LocaleKeys.repeatPasswordRequired,
      );
      expect(
        MyValidators.repeatPasswordValidator(value: 'x', password: ''),
        LocaleKeys.enterPasswordFirst,
      );
      expect(
        MyValidators.repeatPasswordValidator(value: 'x', password: 'y'),
        LocaleKeys.passwordsDontMatch,
      );
      expect(
        MyValidators.repeatPasswordValidator(value: 'x', password: 'x'),
        isNull,
      );
    });
  });

  group('phoneValidator', () {
    test('accepts Egyptian mobile numbers, ignoring separators', () {
      expect(MyValidators.phoneValidator('01012345678'), isNull);
      expect(MyValidators.phoneValidator('010 1234 5678'), isNull);
    });

    test('rejects missing and malformed numbers', () {
      expect(MyValidators.phoneValidator(null), LocaleKeys.phoneRequired);
      expect(
        MyValidators.phoneValidator('0101234567'),
        LocaleKeys.phoneEgyptInvalid,
      );
      expect(
        MyValidators.phoneValidator('02012345678'),
        LocaleKeys.phoneEgyptInvalid,
      );
    });
  });

  group('displayNameValidator', () {
    test('validates length, digits and special characters', () {
      expect(MyValidators.displayNameValidator(' '), LocaleKeys.nameValidate);
      expect(MyValidators.displayNameValidator('a'), LocaleKeys.nameTooShort);
      expect(
        MyValidators.displayNameValidator('a' * 51),
        LocaleKeys.nameTooLong,
      );
      expect(
        MyValidators.displayNameValidator('Ahmed 2'),
        LocaleKeys.nameNoNumbers,
      );
      expect(
        MyValidators.displayNameValidator('Ahmed!'),
        LocaleKeys.nameNoSpecialChars,
      );
      expect(MyValidators.displayNameValidator('أحمد محمود'), isNull);
    });
  });

  group('ageValidator', () {
    test('accepts 18 to 100', () {
      expect(MyValidators.ageValidator(''), LocaleKeys.ageValidate);
      expect(MyValidators.ageValidator('x'), LocaleKeys.ageInvalid);
      expect(MyValidators.ageValidator('17'), LocaleKeys.ageTooYoung);
      expect(MyValidators.ageValidator('101'), LocaleKeys.ageTooOld);
      expect(MyValidators.ageValidator(' 18 '), isNull);
    });
  });

  group('urlValidator', () {
    test('is optional unless required', () {
      expect(MyValidators.urlValidator(null), isNull);
      expect(
        MyValidators.urlValidator('', isRequired: true),
        LocaleKeys.urlRequired,
      );
    });

    test('requires a valid http(s) URL', () {
      expect(MyValidators.urlValidator('https://by3li.com/a?b=1'), isNull);
      expect(MyValidators.urlValidator('not a url'), LocaleKeys.urlInvalid);
      expect(
        MyValidators.urlValidator('by3li.com'),
        LocaleKeys.urlMissingProtocol,
      );
    });
  });

  group('displayMessageValidator', () {
    test('bounds the message length', () {
      expect(
        MyValidators.displayMessageValidator(''),
        LocaleKeys.messageValidate,
      );
      expect(
        MyValidators.displayMessageValidator('short'),
        LocaleKeys.messageTooShort,
      );
      expect(
        MyValidators.displayMessageValidator('x' * 501),
        LocaleKeys.messageTooLong,
      );
      expect(MyValidators.displayMessageValidator('x' * 10), isNull);
    });
  });
}
