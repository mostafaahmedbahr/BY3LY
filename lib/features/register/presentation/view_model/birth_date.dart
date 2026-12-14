/// Youngest age allowed to register.
const int minRegisterAge = 18;

/// Age in full years of someone born on [birthDate], as of [today].
int ageOn(DateTime birthDate, DateTime today) {
  var years = today.year - birthDate.year;
  final hadBirthday =
      today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  if (!hadBirthday) years--;
  return years;
}

/// Latest birth date that is still [minRegisterAge] years old on [today].
DateTime latestAllowedBirthDate(DateTime today) =>
    DateTime(today.year - minRegisterAge, today.month, today.day);

/// `dd/mm/yyyy`.
String formatBirthDate(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}
