import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/app_validator/app_validator.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';

import '../../view_model/login_cubit.dart';
import '../../view_model/login_states.dart';

/// Phone and password inputs.
class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LoginCubit>();
    return Column(
      children: [
        CustomTextFormField(
          maxLength: 11,
          controller: cubit.phoneController,
          keyboardType: TextInputType.number,
          validator: MyValidators.phoneValidator,
          hintText: context.tr(LocaleKeys.writeYourPhoneNumberHere),
          fillColor: context.colors.surfaceVariant,
          radius: 14,
          prefixIcon: Padding(
            padding: EdgeInsets.all(10.r),
            child: SvgPicture.asset(AppImages.egyptLogo),
          ),
        ),
        Gap(14.h),
        const _PasswordField(),
      ],
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginStates>(
      buildWhen: (previous, current) =>
          current is LoginPasswordVisibilityChangedState,
      builder: (context, state) {
        final cubit = context.read<LoginCubit>();
        return CustomTextFormField(
          controller: cubit.passwordController,
          keyboardType: TextInputType.visiblePassword,
          fillColor: context.colors.surfaceVariant,
          radius: 14,
          hintText: context.tr(LocaleKeys.password),
          obscureText: cubit.obscurePassword,
          onFieldSubmitted: (_) => cubit.submit(),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12),
            child: SvgPicture.asset(AppImages.lock),
          ),
          suffixIcon: IconButton(
            color: context.colors.textSecondary,
            onPressed: cubit.togglePasswordVisibility,
            icon: Icon(
              cubit.obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
            ),
          ),
        );
      },
    );
  }
}
