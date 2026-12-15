import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:by3ly/core/utils/app_colors/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/delete_account_repos_imple.dart';
import '../view_model/delete_account_cubit.dart';
import 'delete_account_widgets/delete_account_app_bar.dart';
import 'delete_account_widgets/delete_account_view_body.dart';

/// The cubit lives with this screen only: a deletion is a one-shot action,
/// so a fresh visit always starts from the initial state.
class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeleteAccountCubit(getIt.get<DeleteAccountReposImpl>()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const DeleteAccountAppBar(),
        body: const DeleteAccountViewBody(),
      ),
    );
  }
}
