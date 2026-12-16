import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:by3ly/core/shared_widgets/shimmer_loading.dart';
import 'package:by3ly/core/utils/app_styles/app_styles.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/profile_data_model.dart';
import '../../view_model/profile_cubit.dart';
import '../../view_model/profile_states.dart';
import 'profile_avatar.dart';
import 'profile_edit_button.dart';
import 'profile_section_card.dart';

/// The user's picture, name, phone and join date, with an edit link.
/// A loaded profile stays on screen while it is refetched or if that fails.
class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileStates>(
      builder: (context, state) {
        final cubit = context.read<ProfileCubit>();
        final user = cubit.user;
        if (user != null) return _ProfileSummary(user: user);
        if (state is ProfileErrorState) {
          return CustomErrorWidget(error: state.error, onTap: cubit.getProfile);
        }
        return const SimmerLoading(height: 80);
      },
    );
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ProfileAvatar(imageUrl: user.image),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  user.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.textStyle16W600Black(
                    context,
                  ).copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 12,
                      color: context.colors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        user.phone ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.textStyle14W500Gray(
                          context,
                        ).copyWith(fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${context.tr(LocaleKeys.memberFrom)} ${user.createdAt ?? ''}',
                  style: AppStyles.textStyle10W400Gray(
                    context,
                  ).copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
          const ProfileEditButton(),
        ],
      ),
    );
  }
}
