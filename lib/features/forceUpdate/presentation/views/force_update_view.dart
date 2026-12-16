import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:by3ly/core/utils/new_toast/toast.dart';
import 'force_update_widgets/force_update_hero.dart';
import 'force_update_widgets/force_update_sheet.dart';

/// Full-screen blocker shown when the installed build does not match the
/// version the backend asks for. It cannot be dismissed: back is disabled and
/// the only action opens the store listing.
///
/// Layout: brand gradient [ForceUpdateHero] (logo + pulsing update badge) on
/// top, [ForceUpdateSheet] below with the messages and the store button.
class ForceUpdateView extends StatefulWidget {
  const ForceUpdateView({super.key, this.storeUrl, this.message});

  final String? storeUrl;

  /// Backend `update_message`, shown under the localized default text.
  final String? message;

  @override
  State<ForceUpdateView> createState() => _ForceUpdateViewState();
}

class _ForceUpdateViewState extends State<ForceUpdateView>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  bool _opening = false;

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _openStore() async {
    if (_opening) return;
    setState(() => _opening = true);
    final url = widget.storeUrl;
    final uri = url == null ? null : Uri.tryParse(url);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    setState(() => _opening = false);
    if (!opened) {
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
        backgroundColor: AppColors.darkMainColor,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.darkMainColor,
                AppColors.mainColor,
                AppColors.secondColor,
              ],
              stops: [0.0, 0.6, 1.0],
            ),
          ),
          child: Column(
            children: [
              ForceUpdateHero(intro: _intro, pulse: _pulse),
              Expanded(
                child: ForceUpdateSheet(
                  intro: _intro,
                  message: widget.message,
                  opening: _opening,
                  onUpdate: _openStore,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
