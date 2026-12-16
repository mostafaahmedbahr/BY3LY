import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/app_confirm_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../view_model/compare_cubit.dart';
import 'compare_view_body.dart';
import 'compare_widgets/compare_app_bar.dart';

class CompareView extends StatelessWidget {
  const CompareView({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: context.tr(LocaleKeys.comparison),
      message: context.tr(LocaleKeys.clearCompareConfirm),
    );
    if (confirmed && context.mounted) {
      context.read<CompareCubit>().clearBasket();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: CompareAppBar(onClear: () => _confirmClear(context)),
      body: const CompareViewBody(),
    );
  }
}
