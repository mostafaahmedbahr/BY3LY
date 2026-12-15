import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

/// Local search over the saved favourites, with a clear button once typed.
class FavSearchField extends StatelessWidget {
  const FavSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;

  /// Called with the new text on typing, and with '' when cleared.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      keyboardType: TextInputType.text,
      hintText: context.tr(LocaleKeys.searchWithBy3ly),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SvgPicture.asset(AppImages.search),
      ),
      suffixIcon: controller.text.trim().isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.clear, size: 20),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            )
          : null,
      onChanged: onChanged,
    );
  }
}
