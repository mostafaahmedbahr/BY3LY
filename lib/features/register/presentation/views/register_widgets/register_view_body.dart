import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../view_model/register_cubit.dart';
import 'register_form.dart';
import 'register_header.dart';
import 'register_submit_button.dart';

class RegisterViewBody extends StatelessWidget {
  const RegisterViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const RegisterHeader(),
        Expanded(
          child: Form(
            key: RegisterCubit.get(context).formKey,
            child: ListView(
              padding: EdgeInsets.all(20.r),
              children: [
                Gap(20.h),
                const RegisterForm(),
                Gap(20.h),
                const RegisterSubmitButton(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
