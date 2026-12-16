import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../view_model/register_cubit.dart';
import '../../view_model/register_states.dart';

/// Round profile picture with a camera badge that opens the gallery.
class RegisterAvatarPicker extends StatelessWidget {
  const RegisterAvatarPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          height: 120.h,
          width: 120.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.background, width: 3),
          ),
          child: ClipOval(
            child: BlocBuilder<RegisterCubit, RegisterStates>(
              buildWhen: (previous, current) =>
                  current is RegisterImageChangedState ||
                  current is RegisterSuccessState,
              builder: (context, state) {
                final image = context.read<RegisterCubit>().profileImage;
                if (image == null) return const _AvatarPlaceholder();
                return Image.file(
                  image,
                  fit: BoxFit.cover,
                  height: 120.h,
                  width: 120.w,
                );
              },
            ),
          ),
        ),
        Material(
          color: AppColors.yellowColor,
          shape: CircleBorder(
            // Ring in the page color, so the button looks cut into the avatar.
            side: BorderSide(color: context.colors.background, width: 2.4),
          ),
          elevation: 3,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: context.read<RegisterCubit>().pickProfileImage,
            child: Padding(
              padding: EdgeInsets.all(8.r),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 18,
                color: Color(0xff1A1205),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      color: context.colors.surfaceVariant,
      child: Icon(
        Icons.person_rounded,
        size: 50.sp,
        color: context.colors.accent,
      ),
    );
  }
}
