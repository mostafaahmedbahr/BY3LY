import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/how_to_make_purchase_cubit.dart';
import 'how_to_make_purchase_widgets/how_to_make_purchase_app_bar.dart';
import 'how_to_make_purchase_widgets/how_to_make_purchase_view_body.dart';
import 'package:by3ly/features/howToMakePurchase/data/repos/how_to_make_purchase_repo.dart';

class HowToMakePurchaseView extends StatelessWidget {
  const HowToMakePurchaseView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          HowToMakePurchaseCubit(getIt.get<HowToMakePurchaseRepo>())
            ..getInstructions(),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: const HowToMakePurchaseAppBar(),
        body: const HowToMakePurchaseViewBody(),
      ),
    );
  }
}
