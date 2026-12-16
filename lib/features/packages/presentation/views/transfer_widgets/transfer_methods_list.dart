import 'package:by3ly/core/utils/app_theme/app_palette.dart';
import 'package:by3ly/core/shared_widgets/custom_error_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:by3ly/core/shared_widgets/custom_loading.dart';
import 'package:by3ly/lang/locale_keys.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../view_model/packages_cubit.dart';
import '../../view_model/packages_states.dart';
import '../packages_widgets/transfer_method_card.dart';

/// The selectable transfer methods, with their loading / error / empty
/// states. Rebuilt by the page's builder on every [PackagesStates].
class TransferMethodsList extends StatelessWidget {
  const TransferMethodsList({super.key, required this.state});

  final PackagesStates state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PackagesCubit>();
    final state = this.state;
    if (state is GetPaymentMethodsLoadingState) {
      return const CustomLoading();
    }
    if (state is GetPaymentMethodsErrorState) {
      return CustomErrorWidget(
        error: state.error,
        onTap: () => cubit.getPaymentMethods(forceRefresh: true),
      );
    }
    final methods = cubit.paymentMethods;
    if (methods.isEmpty) {
      return Center(
        child: Text(
          context.tr(LocaleKeys.noPaymentMethodsAvailable),
          style: TextStyle(color: context.colors.textSecondary),
        ),
      );
    }
    return ListView.separated(
      itemCount: methods.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final method = methods[index];
        return TransferMethodCard(
          method: method,
          selected: cubit.selectedMethod == method,
          onTap: () => cubit.selectMethod(method),
        );
      },
    );
  }
}
