/// Validation rules for wallet top-up amounts.
///
/// This is **client-side UX validation only**. The backend must independently
/// enforce every rule in this file before crediting a wallet — see
/// `docs/wallet_top_up_server_contract.md`.
///
/// Keeping the limits here (instead of hard-coded in the UI) means the text
/// field, the cubit and the repository all apply exactly the same rules.
enum TopUpAmountError {
  empty,
  invalid,
  notPositive,
  belowMinimum,
  aboveMaximum,
}

class TopUpAmount {
  TopUpAmount._();

  /// Minimum accepted top-up, in EGP.
  static const double minAmount = 1.0;

  /// Maximum accepted top-up per request, in EGP.
  static const double maxAmount = 100000.0;

  /// Money is sent as a decimal string with at most two fraction digits.
  static const int maxFractionDigits = 2;

  // No sign, no exponent notation, no grouping separators, at most 2 decimals.
  static final RegExp _format = RegExp(
    r'^\d+(?:\.\d{1,2})?$',
  );

  /// Returns `null` when [raw] is a valid top-up amount.
  static TopUpAmountError? validate(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return TopUpAmountError.empty;

    // Reject "1e3", "NaN", "Infinity" and anything else that is not a plain
    // decimal amount (double.tryParse alone accepts exponent notation).
    final parsed = double.tryParse(text);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      return TopUpAmountError.invalid;
    }
    if (!_format.hasMatch(text)) return TopUpAmountError.invalid;

    // Only "0" / "0.0" reach this branch: negative values fail the regex.
    if (parsed <= 0) return TopUpAmountError.notPositive;
    if (parsed < minAmount) return TopUpAmountError.belowMinimum;
    if (parsed > maxAmount) return TopUpAmountError.aboveMaximum;
    return null;
  }

  /// Canonical wire value, e.g. "250" -> "250.00" and "0.5" -> "0.50".
  static String normalize(String raw) =>
      double.parse(raw.trim()).toStringAsFixed(maxFractionDigits);

  /// Non-localized message used as a last-resort guard in the repository.
  /// The UI/cubit always shows the localized equivalent instead.
  static String serverMessage(TopUpAmountError error) => switch (error) {
    TopUpAmountError.empty => 'Amount is required.',
    TopUpAmountError.invalid =>
      'Amount must be a number with at most 2 decimal places.',
    TopUpAmountError.notPositive => 'Amount must be greater than zero.',
    TopUpAmountError.belowMinimum =>
      'Amount must be at least ${minAmount.toStringAsFixed(maxFractionDigits)}.',
    TopUpAmountError.aboveMaximum =>
      'Amount must not exceed ${maxAmount.toStringAsFixed(maxFractionDigits)}.',
  };
}
