import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../packages/presentation/views/packages_widgets/packages_app_bar.dart';
import '../view_model/privacy_cubit.dart';
import 'privacy_widgets/privacy_view_body.dart';
import 'package:by3ly/features/privacy/data/repos/privacy_repo.dart';

/// The privacy settings screen. Owns its [PrivacyCubit]: the settings are
/// loaded on every open and dropped when the screen closes, so nothing of
/// one account is left for the next.
class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrivacyCubit(getIt.get<PrivacyRepo>()),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: PackagesAppBar(
          title: context.tr(LocaleKeys.privacySettings),
          icon: Icons.shield_rounded,
          framedIcon: true,
        ),
        body: const PrivacyViewBody(),
      ),
    );
  }
}
