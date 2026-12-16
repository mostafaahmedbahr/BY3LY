import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/app_services/remote_services/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../view_model/delete_account_cubit.dart';
import 'delete_account_widgets/delete_account_app_bar.dart';
import 'delete_account_widgets/delete_account_view_body.dart';
import 'package:by3ly/features/deleteAccount/data/repos/delete_account_repos.dart';

/// The cubit lives with this screen only: a deletion is a one-shot action,
/// so a fresh visit always starts from the initial state.
class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeleteAccountCubit(getIt.get<DeleteAccountRepos>()),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: const DeleteAccountAppBar(),
        body: const DeleteAccountViewBody(),
      ),
    );
  }
}
