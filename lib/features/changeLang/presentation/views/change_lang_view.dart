import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/app_language.dart';
import '../view_model/change_lang_cubit.dart';
import '../view_model/language_data_refresher.dart';
import 'change_lang_widgets/change_lang_hero.dart';
import 'change_lang_widgets/change_lang_hint.dart';
import 'change_lang_widgets/language_option_card.dart';

/// Opens the language picker as a bottom sheet.
Future<void> showChangeLangSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const ChangeLangSheet(),
  );
}

/// Language picker: a branded hero, one card per [AppLanguage] and a hint.
///
/// Picking another language saves it, applies it and refreshes the app's
/// localized data, then closes the sheet. Picking the current one just closes.
class ChangeLangSheet extends StatefulWidget {
  const ChangeLangSheet({super.key});

  @override
  State<ChangeLangSheet> createState() => _ChangeLangSheetState();
}

class _ChangeLangSheetState extends State<ChangeLangSheet> {
  static const double _radius = 28;
  static const EdgeInsets _cardPadding = EdgeInsets.symmetric(horizontal: 18);

  /// The language being switched to, while the switch runs.
  AppLanguage? _pending;

  Future<void> _pick(AppLanguage language) async {
    if (_pending != null) return;
    final navigator = Navigator.of(context);
    if (language.code == context.locale.languageCode) {
      navigator.pop();
      return;
    }

    setState(() => _pending = language);
    final changed = await context.read<LanguageCubit>().changeLanguage(
      language.locale,
      applyLocale: context.setLocale,
    );
    if (!mounted) return;
    if (!changed) {
      setState(() => _pending = null);
      return;
    }
    refreshLanguageScopedData(context);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentCode = context.locale.languageCode;
    final isBusy = _pending != null;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(_radius),
          ),
          child: ColoredBox(
            color: context.colors.surface,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChangeLangHero(
                    title: context.tr(LocaleKeys.changeLang),
                    subtitle: context.tr(LocaleKeys.changeLangYouWant),
                    onClose: isBusy ? null : () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 18),
                  for (final language in AppLanguage.values) ...[
                    Padding(
                      padding: _cardPadding,
                      child: LanguageOptionCard(
                        language: language,
                        // Its name in the current UI language; skipped on the
                        // current one, where it would repeat the title.
                        subtitle: language.code == currentCode
                            ? null
                            : context.tr(language.nameKey),
                        selected: language.code == currentCode,
                        loading: _pending == language,
                        onTap: isBusy ? null : () => _pick(language),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  ChangeLangHint(text: context.tr(LocaleKeys.changeLangHint)),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
