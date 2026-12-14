import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'profile_quick_actions.dart';
import 'profile_settings_section.dart';
import 'profile_summary_card.dart';

/// Profile summary card, quick actions, settings.
class ProfileViewBody extends StatelessWidget {
  const ProfileViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
      children: const [
        ProfileSummaryCard(),
        SizedBox(height: 12),
        ProfileQuickActions(),
        SizedBox(height: 16),
        ProfileSettingsSection(),
      ],
    );
  }
}
