import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/choose_location_cubit.dart';
import '../../view_model/choose_location_states.dart';

/// Confirm button. Greyed out until a governorate and a center are chosen;
/// tapping it then says which one is missing.
class ChooseLocationButton extends StatelessWidget {
  const ChooseLocationButton({super.key});

  static const _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChooseLocationCubit, ChooseLocationStates>(
      builder: (context, state) {
        final cubit = context.read<ChooseLocationCubit>();
        final enabled = cubit.canSubmit;
        final saving = cubit.isSaving;

        return SizedBox(
          height: 54,
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: _radius,
              gradient: enabled
                  ? const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [AppColors.mainColor, AppColors.secondColor],
                    )
                  : null,
              color: enabled ? null : const Color(0xffB6B6B6),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: AppColors.mainColor.withValues(alpha: 0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: _radius,
                onTap: saving
                    ? null
                    : enabled
                    ? cubit.saveLocation
                    : () => _showMissingHint(context, cubit),
                child: saving ? const _Spinner() : const _Label(),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showMissingHint(BuildContext context, ChooseLocationCubit cubit) {
    Toast.showInfoToast(
      context: context,
      msg: context.tr(
        cubit.selectedCity == null
            ? LocaleKeys.selectGovernorate
            : LocaleKeys.chooseCenter,
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.tr(LocaleKeys.choose),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(width: 10),
        const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
      ],
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
      ),
    );
  }
}
