import 'package:easy_localization/easy_localization.dart';

import '../../../lang/locale_keys.dart';

/// Form validators. Every message is localized.
class MyValidators {
  const MyValidators._();

  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$',
  );
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _specialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]');
  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _url = RegExp(
    r'^(https?://)?' // scheme
    r'([\w-]+\.)+[\w-]+' // domain
    r'(:\d+)?' // port
    r'(/[\w-./?%&=]*)?$', // path and query
  );
  static final RegExp _nonDigit = RegExp(r'[^0-9]');
  static final RegExp _egyptianMobile = RegExp(r'^01[0-9]{9}$');

  static String? displayNameValidator(String? displayName) {
    if (displayName == null || displayName.trim().isEmpty) {
      return LocaleKeys.nameValidate.tr();
    }

    final trimmed = displayName.trim();

    if (trimmed.length < 2) {
      return LocaleKeys.nameTooShort.tr();
    }

    if (trimmed.length > 50) {
      return LocaleKeys.nameTooLong.tr();
    }

    if (_digit.hasMatch(trimmed)) {
      return LocaleKeys.nameNoNumbers.tr();
    }

    if (_specialChar.hasMatch(trimmed)) {
      return LocaleKeys.nameNoSpecialChars.tr();
    }

    return null;
  }

  static String? displayMessageValidator(String? message) {
    if (message == null || message.isEmpty) {
      return LocaleKeys.messageValidate.tr();
    }

    if (message.length < 10) {
      return LocaleKeys.messageTooShort.tr();
    }

    if (message.length > 500) {
      return LocaleKeys.messageTooLong.tr();
    }

    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.emailValidate.tr();
    }

    // Specific problems first, so the user is told what to fix. The format
    // regex below would reject all of these with a generic message.
    if (value.contains(' ')) {
      return LocaleKeys.emailNoSpaces.tr();
    }
    if ('@'.allMatches(value).length > 1) {
      return LocaleKeys.emailMultipleAt.tr();
    }
    if (value.startsWith('.') || value.endsWith('.')) {
      return LocaleKeys.emailInvalidDots.tr();
    }
    if (!_emailPattern.hasMatch(value)) {
      return LocaleKeys.emailValidate2.tr();
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.passwordValidate.tr();
    }

    final requirements = <String>[];

    if (value.length < 8) {
      requirements.add(LocaleKeys.passwordMinLength.tr());
    }

    if (value.length > 30) {
      requirements.add(LocaleKeys.passwordMaxLength.tr());
    }

    if (!_upper.hasMatch(value)) {
      requirements.add(LocaleKeys.passwordRequireUppercase.tr());
    }

    if (!_lower.hasMatch(value)) {
      requirements.add(LocaleKeys.passwordRequireLowercase.tr());
    }

    if (!_digit.hasMatch(value)) {
      requirements.add(LocaleKeys.passwordRequireNumber.tr());
    }

    if (!_specialChar.hasMatch(value)) {
      requirements.add(LocaleKeys.passwordRequireSpecial.tr());
    }

    if (requirements.isNotEmpty) {
      return '${LocaleKeys.passwordRequirements.tr()}:\n${requirements.join('\n')}';
    }

    return null;
  }

  static String? urlValidator(String? value, {bool isRequired = false}) {
    if (isRequired && (value == null || value.isEmpty)) {
      return LocaleKeys.urlRequired.tr();
    }

    if (value == null || value.isEmpty) {
      return null;
    }

    if (!_url.hasMatch(value)) {
      return LocaleKeys.urlInvalid.tr();
    }

    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      return LocaleKeys.urlMissingProtocol.tr();
    }

    return null;
  }

  static String? repeatPasswordValidator({String? value, String? password}) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.repeatPasswordRequired.tr();
    }

    if (password == null || password.isEmpty) {
      return LocaleKeys.enterPasswordFirst.tr();
    }

    if (value != password) {
      return LocaleKeys.passwordsDontMatch.tr();
    }

    return null;
  }

  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return LocaleKeys.phoneRequired.tr();
    }

    final numericValue = value.replaceAll(_nonDigit, '');

    // Egyptian mobile numbers only: 11 digits starting with 01.
    if (!_egyptianMobile.hasMatch(numericValue)) {
      return LocaleKeys.phoneEgyptInvalid.tr();
    }

    return null;
  }

  static String? ageValidator(String? age) {
    if (age == null || age.trim().isEmpty) {
      return LocaleKeys.ageValidate.tr();
    }

    final ageValue = int.tryParse(age.trim());

    if (ageValue == null) {
      return LocaleKeys.ageInvalid.tr();
    }

    if (ageValue < 18) {
      return LocaleKeys.ageTooYoung.tr();
    }

    if (ageValue > 100) {
      return LocaleKeys.ageTooOld.tr();
    }

    return null;
  }
}
