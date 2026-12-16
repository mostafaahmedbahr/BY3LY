import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/shared_widgets/profile_info_shimmer.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:by3ly/core/utils/app_images/app_images.dart';
import 'package:by3ly/core/utils/guest_guard.dart';
import 'package:by3ly/features/chooseLocation/data/repos/choose_location_repos.dart';
import 'package:by3ly/features/chooseLocation/presentation/view_model/choose_location_cubit.dart';
import 'package:by3ly/features/chooseLocation/presentation/views/choose_location_view.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_cubit.dart';
import 'package:by3ly/features/profile/presentation/view_model/profile_states.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:page_transition/page_transition.dart';

/// "Delivery to `city`" pill; opens the location picker.
class HomeLocationChip extends StatelessWidget {
  const HomeLocationChip({super.key});

  Future<void> _openLocationPicker(BuildContext context) async {
    if (!await GuestGuard.requireLogin(context)) return;
    if (!context.mounted) return;
    await Navigator.push(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        // Fresh cubit per visit: loads the governorates and starts with no
        // stale selection.
        child: BlocProvider(
          create: (_) =>
              ChooseLocationCubit(getIt.get<ChooseLocationRepos>())
                ..loadCities(),
          child: const ChooseLocationView(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 14.w),
      child: BlocBuilder<ProfileCubit, ProfileStates>(
        builder: (context, state) {
          if (state is ProfileLoadingState) return const ProfileInfoShimmer();
          if (state is ProfileErrorState) {
            return const Icon(
              Icons.location_off_outlined,
              color: AppColors.redColor,
            );
          }
          final cityName = context.read<ProfileCubit>().user?.cityName ?? '';
          return Material(
            color: context.colors.surfaceVariant,
            borderRadius: BorderRadius.circular(18.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(18.r),
              onTap: () => _openLocationPicker(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 150.w, minHeight: 42.h),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _PinBadge(),
                      Gap(8.w),
                      Flexible(child: _CityLabel(cityName: cityName)),
                      Gap(2.w),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16.sp,
                        color: context.colors.accent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PinBadge extends StatelessWidget {
  const _PinBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30.w,
      height: 30.h,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: context.colors.border.withValues(alpha: 0.25),
        ),
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        AppImages.location,
        width: 16.w,
        height: 16.h,
        colorFilter: const ColorFilter.mode(
          AppColors.yellowColor,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

class _CityLabel extends StatelessWidget {
  const _CityLabel({required this.cityName});

  final String cityName;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr(LocaleKeys.deliveryTo),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.colors.textSecondary,
            fontSize: 9.sp,
            fontWeight: FontWeight.w600,
            height: 1.0,
          ),
        ),
        Text(
          cityName.isNotEmpty ? cityName : "No City",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: context.colors.accent,
            fontSize: 11.5.sp,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}
