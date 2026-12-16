import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../view_model/advertisements_cubit.dart';

/// Search box filtering the loaded ads by name or description.
class MyAdsSearchField extends StatefulWidget {
  const MyAdsSearchField({super.key});

  @override
  State<MyAdsSearchField> createState() => _MyAdsSearchFieldState();
}

class _MyAdsSearchFieldState extends State<MyAdsSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String query) {
    context.read<AdvertisementsCubit>().search(query);
    setState(() {}); // Toggle the clear button.
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: _controller,
      keyboardType: TextInputType.text,
      hintText: context.tr(LocaleKeys.searchAdName),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SvgPicture.asset(AppImages.search),
      ),
      suffixIcon: _controller.text.trim().isNotEmpty
          ? IconButton(
              icon: const Icon(Icons.clear, size: 20),
              onPressed: _clear,
            )
          : null,
      onChanged: _onChanged,
    );
  }
}
