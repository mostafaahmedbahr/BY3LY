import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../main_importants.dart';

/// Full-screen blocker shown when the installed build is below the minimum
/// version set in Remote Config. It cannot be dismissed: back is disabled and
/// the only action opens the store listing.
class ForceUpdateView extends StatelessWidget {
  const ForceUpdateView({super.key, this.storeUrl});

  final String? storeUrl;

  Future<void> _openStore(BuildContext context) async {
    final uri = storeUrl == null ? null : Uri.tryParse(storeUrl!);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      Toast.showErrorToast(
        msg: LocaleKeys.theLinkCannotBeOpened.tr(),
        context: context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: context.appBackground,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 28.w),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 110.r,
                  height: 110.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    Icons.system_update_rounded,
                    size: 56.r,
                    color: AppColors.accent,
                  ),
                ),
                Gap(28.h),
                Text(
                  LocaleKeys.forceUpdateTitle.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: context.appText,
                  ),
                ),
                Gap(12.h),
                Text(
                  LocaleKeys.forceUpdateMessage.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.sp,
                    height: 1.6,
                    color: context.appTextSecondary,
                  ),
                ),
                const Spacer(),
                CustomButton(
                  height: 52.h,
                  radius: 14,
                  btnText: Text(
                    LocaleKeys.updateNow.tr(),
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () => _openStore(context),
                ),
                Gap(24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
