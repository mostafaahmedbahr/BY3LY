import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../view_model/privacy_cubit.dart';
import '../../view_model/privacy_states.dart';
import 'privacy_contact_methods.dart';
import 'privacy_loading.dart';
import 'privacy_notify_toggle.dart';
import 'privacy_phone_field.dart';
import 'privacy_save_button.dart';
import 'privacy_section_label.dart';
import 'privacy_store_card.dart';

class PrivacyViewBody extends StatefulWidget {
  const PrivacyViewBody({super.key});

  @override
  State<PrivacyViewBody> createState() => _PrivacyViewBodyState();
}

class _PrivacyViewBodyState extends State<PrivacyViewBody> {
  @override
  void initState() {
    super.initState();
    // Reload on every open so the page always reflects the saved settings.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || GuestGuard.isGuest) return;
      context.read<PrivacyCubit>().getSettings();
    });
  }

  void _onStateChanged(BuildContext context, PrivacyStates state) {
    final cubit = context.read<PrivacyCubit>();
    if (state is UpdateSettingsSuccessState) {
      final message = state.message?.trim() ?? '';
      Toast.showSuccessToast(
        msg: message.isNotEmpty
            ? message
            : context.tr(LocaleKeys.settingsUpdated),
        context: context,
      );
      Navigator.pop(context);
    } else if (state is UpdateSettingsErrorState) {
      Toast.showErrorToast(msg: state.error, context: context);
    } else if (state is GetSettingsErrorState && cubit.settings != null) {
      // Keep the already-loaded form visible when a background refresh
      // fails; the full error screen is only used before the first load.
      Toast.showErrorToast(msg: state.error, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PrivacyCubit, PrivacyStates>(
      listener: _onStateChanged,
      builder: (context, state) {
        final cubit = context.read<PrivacyCubit>();

        if (cubit.settings == null) {
          if (state is GetSettingsLoadingState) return const PrivacyLoading();
          if (state is GetSettingsErrorState) {
            return CustomErrorWidget(
              error: state.error.isNotEmpty
                  ? state.error
                  : LocaleKeys.settingsLoadFailed.tr(),
              onTap: cubit.getSettings,
            );
          }
        }

        return SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              PrivacyStoreCard(settings: cubit.settings),
              PrivacySectionLabel(text: context.tr(LocaleKeys.connectionWy)),
              const SizedBox(height: 10),
              PrivacyContactMethods(cubit: cubit),
              const SizedBox(height: 22),
              PrivacySectionLabel(
                text: context.tr(LocaleKeys.changePhoneNumber),
              ),
              const SizedBox(height: 10),
              PrivacyPhoneField(controller: cubit.phoneController),
              const SizedBox(height: 18),
              PrivacyNotifyToggle(
                value: cubit.notifyNewProducts,
                onChanged: cubit.changeNotifyNewProducts,
              ),
              const SizedBox(height: 36),
              PrivacySaveButton(
                isSaving: cubit.isSaving,
                onPressed: cubit.saveSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}
