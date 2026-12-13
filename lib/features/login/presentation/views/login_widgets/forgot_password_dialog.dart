import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/core/shared_widgets/custom_text_form_filed.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_validator/app_validator.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/features/login/presentation/view_model/login_cubit.dart';
import 'package:by3ly/features/login/presentation/view_model/login_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Forgot password?" link shown under the password field on login.
class ForgotPasswordButton extends StatelessWidget {
  const ForgotPasswordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => ForgotPasswordDialog.show(context),
        child: Text(
          context.tr(LocaleKeys.forgotPassword),
          style: const TextStyle(
            color: AppColors.mainColor,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Asks for the account email and calls `resetPassword`.
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key});

  static Future<void> show(BuildContext context) {
    final cubit = context.read<LoginCubit>();
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const ForgotPasswordDialog(),
      ),
    );
  }

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailCon = TextEditingController();

  @override
  void dispose() {
    _emailCon.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<LoginCubit>().resetPassword(email: _emailCon.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginStates>(
      listenWhen: (_, current) =>
          current is ResetPasswordSuccessState ||
          current is ResetPasswordErrorState,
      listener: (context, state) {
        if (state is ResetPasswordSuccessState) {
          Navigator.of(context).pop();
          Toast.showSuccessToast(msg: state.message, context: context);
        } else if (state is ResetPasswordErrorState) {
          Toast.showErrorToast(msg: state.error, context: context);
        }
      },
      builder: (context, state) {
        final busy = state is ResetPasswordLoadingState;
        return AlertDialog(
          backgroundColor: AppColors.surface,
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
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                IgnorePointer(
                  ignoring: busy,
                  child: CustomTextFormField(
                    controller: _emailCon,
                    keyboardType: TextInputType.emailAddress,
                    validator: MyValidators.emailValidator,
                    hintText: context.tr(LocaleKeys.email),
                    fillColor: AppColors.surfaceVariant,
                    radius: 14,
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: AppColors.textSecondary,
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
                      style: TextStyle(color: AppColors.textSecondary),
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
