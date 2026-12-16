import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_validator/app_validator.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/login_cubit.dart';
import '../../view_model/login_states.dart';

/// Asks for the account email and sends a password reset link to it.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key});

  /// Opens the dialog with the screen's [LoginCubit].
  static Future<void> show(BuildContext context) {
    final cubit = context.read<LoginCubit>();
    return showDialog(
      context: context,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const ForgotPasswordDialog()),
    );
  }

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<LoginCubit>().resetPassword(email: _emailController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginStates>(
      listenWhen: (previous, current) =>
          current is ResetPasswordSuccessState ||
          current is ResetPasswordErrorState,
      listener: (context, state) {
        switch (state) {
          case ResetPasswordSuccessState(:final message):
            Navigator.of(context).pop();
            Toast.showSuccessToast(msg: message, context: context);
          case ResetPasswordErrorState(:final error):
            Toast.showErrorToast(msg: error, context: context);
          default:
            break;
        }
      },
      buildWhen: (previous, current) =>
          (previous is ResetPasswordSubmittingState) !=
          (current is ResetPasswordSubmittingState),
      builder: (context, state) {
        final busy = state is ResetPasswordSubmittingState;
        return AlertDialog(
          backgroundColor: context.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            context.tr(LocaleKeys.forgotPassword),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr(LocaleKeys.resetPasswordMsg),
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                IgnorePointer(
                  ignoring: busy,
                  child: CustomTextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: MyValidators.emailValidator,
                    hintText: context.tr(LocaleKeys.email),
                    fillColor: context.colors.surfaceVariant,
                    radius: 14,
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: context.colors.textSecondary,
                    ),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ),
              ],
            ),
          ),
          actions: busy
              ? const [Center(child: CustomLoading())]
              : [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      context.tr(LocaleKeys.cancel),
                      style: TextStyle(color: context.colors.textSecondary),
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.mainColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _submit,
                    child: Text(
                      context.tr(LocaleKeys.send),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
        );
      },
    );
  }
}
