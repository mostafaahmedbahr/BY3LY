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

import '../../view_model/register_cubit.dart';
import '../../view_model/register_states.dart';
import 'register_birth_date_field.dart';
import 'register_password_field.dart';

/// The sign-up fields, in order: phone, name, email, birth date, passwords.
class RegisterForm extends StatelessWidget {
  const RegisterForm({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RegisterCubit>();
    return Column(
      children: [
        CustomTextFormField(
          maxLength: 11,
          controller: cubit.phoneController,
          keyboardType: TextInputType.number,
          validator: MyValidators.phoneValidator,
          hintText: context.tr(LocaleKeys.writeYourPhoneNumberHere),
          prefixIcon: SvgPicture.asset(AppImages.egyptLogo),
        ),
        Gap(6.h),
        CustomTextFormField(
          controller: cubit.nameController,
          keyboardType: TextInputType.name,
          validator: MyValidators.displayNameValidator,
          hintText: context.tr(LocaleKeys.name),
          prefixIcon: SvgPicture.asset(AppImages.person),
        ),
        Gap(20.h),
        CustomTextFormField(
          controller: cubit.emailController,
          keyboardType: TextInputType.emailAddress,
          validator: MyValidators.emailValidator,
          hintText: context.tr(LocaleKeys.email),
          prefixIcon: SvgPicture.asset(AppImages.email),
        ),
        Gap(20.h),
        const RegisterBirthDateField(),
        Gap(20.h),
        const _PasswordFields(),
      ],
    );
  }
}

class _PasswordFields extends StatelessWidget {
  const _PasswordFields();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterStates>(
      buildWhen: (previous, current) =>
          current is RegisterPasswordVisibilityChangedState,
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();
        return Column(
          children: [
            RegisterPasswordField(
              controller: cubit.passwordController,
              hintText: context.tr(LocaleKeys.password),
              obscure: cubit.obscurePassword,
              onToggle: cubit.togglePasswordVisibility,
              validator: MyValidators.passwordValidator,
            ),
            Gap(20.h),
            RegisterPasswordField(
              controller: cubit.confirmPasswordController,
              hintText: context.tr(LocaleKeys.confirmPassword),
              obscure: cubit.obscureConfirmPassword,
              onToggle: cubit.toggleConfirmPasswordVisibility,
              validator: (value) => MyValidators.repeatPasswordValidator(
                value: value,
                password: cubit.passwordController.text,
              ),
            ),
          ],
        );
      },
    );
  }
}
