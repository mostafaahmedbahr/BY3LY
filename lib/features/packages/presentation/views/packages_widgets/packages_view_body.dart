import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/shared_widgets/custom_error_widget.dart';
import '../../../../../core/shared_widgets/custom_loading.dart';
import '../../../../profile/presentation/view_model/profile_cubit.dart';
import '../../view_model/packages_cubit.dart';
import '../../view_model/packages_states.dart';
import 'duration_tabs.dart';
import 'package_card.dart';
import 'packages_empty_view.dart';

class PackagesViewBody extends StatelessWidget {
  const PackagesViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    // No package list at all while payments are disabled.
    if (!context.watch<ProfileCubit>().paymentsEnabled) {
      return const SizedBox.shrink();
    }
    return BlocBuilder<PackagesCubit, PackagesStates>(
      builder: (context, state) {
        final cubit = context.read<PackagesCubit>();
        if (state is GetPackagesLoadingState) {
          return const CustomLoading();
        }
        if (state is GetPackagesErrorState) {
          return CustomErrorWidget(
            error: state.error,
            onTap: cubit.getPackages,
          );
        }
        final packages = cubit.filteredPackages;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DurationTabs(),
              const SizedBox(height: 16),
              Expanded(
                child: packages.isEmpty
                    ? const PackagesEmptyView()
                    : ListView.separated(
                        itemCount: packages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            PackageCard(package: packages[index]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
